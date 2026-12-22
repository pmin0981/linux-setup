#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "[ERROR] Run this script as your normal user (not root). It will prompt for sudo when needed."
    exit 1
fi

DO_APP=false
DO_CONFIG=false
DO_PRESET=false
DO_SYS=false

show_help() {
    cat <<EOF
Usage: $0 [OPTIONS]

Options (combinable, e.g. $0 --config --app):
  --full            Sync everything (apps + config + preset/personal data + /etc env, SDDM, services).
  --config          Link dotfiles configs with GNU Stow and restore end4-pC (skips packages & personal presets).
  --preset          Render personal/preset templates with current \$HOME (fastfetch, illogical-impulse, presets).
  --app             Install native packages and Flatpak apps only (skips dotfiles & presets).
  --dotfiles-only   Alias for --config --preset.
  -h, --help        Show this help message.

Running without options opens an interactive selection menu.
EOF
}

if [[ $# -eq 0 ]]; then
    echo "Select sync mode:"
    echo "  1) Sync Full (apps + config + preset/personal data + /etc env, SDDM, services)"
    echo "  2) Sync Config (dotfiles + end4-pC, skip packages & personal presets)"
    echo "  3) Sync Preset / Personal Data (render templates with \$HOME)"
    echo "  4) Sync App (native packages + Flatpak only)"
    echo "  5) Cancel"
    read -r -p "Choice [1-5]: " choice
    case "$choice" in
        1) DO_APP=true; DO_CONFIG=true; DO_PRESET=true; DO_SYS=true ;;
        2) DO_CONFIG=true ;;
        3) DO_PRESET=true ;;
        4) DO_APP=true ;;
        5|*) echo "Cancelled."; exit 0 ;;
    esac
else
    for arg in "$@"; do
        case "$arg" in
            --full)
                DO_APP=true; DO_CONFIG=true; DO_PRESET=true; DO_SYS=true
                ;;
            --config)
                DO_CONFIG=true
                ;;
            --preset)
                DO_PRESET=true
                ;;
            --app)
                DO_APP=true
                ;;
            --dotfiles-only)
                DO_CONFIG=true; DO_PRESET=true
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                echo "[ERROR] Unknown option: $arg" >&2
                show_help
                exit 1
                ;;
        esac
    done
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib-distro.sh
source "${REPO_DIR}/scripts/lib-distro.sh"

DISTRO_FAMILY="$(detect_distro_family)"
echo ">>> Detected distro family: ${DISTRO_FAMILY}"
echo ">>> Mode: app=${DO_APP} config=${DO_CONFIG} preset=${DO_PRESET} sys=${DO_SYS}"

install_arch_packages() {
    echo "=== [Arch] Checking [multilib] and base tools ==="
    if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
        echo "[WARN] [multilib] is not enabled in /etc/pacman.conf."
        echo "       Enable [multilib] if you need 32-bit/multilib packages."
    fi
    sudo pacman -Syu --needed --noconfirm base-devel git stow

    if ! command -v yay >/dev/null 2>&1; then
        echo "=== [Arch] Building yay-bin from AUR ==="
        local tmp_yay
        tmp_yay="$(mktemp -d)"
        git clone https://aur.archlinux.org/yay-bin.git "$tmp_yay/yay-bin"
        (cd "$tmp_yay/yay-bin" && makepkg -si --noconfirm)
        rm -rf "$tmp_yay"
    fi

    echo "=== [Arch] Installing official repo packages ==="
    sudo pacman -S --needed - < "${REPO_DIR}/packages/pkglist-arch-repo.txt"

    echo "=== [Arch] Installing AUR packages ==="
    yay -S --needed - < "${REPO_DIR}/packages/pkglist-aur.txt"
}

install_cross_distro_packages() {
    local family="$1"
    local col
    case "$family" in
        fedora) col=3 ;;
        debian) col=4 ;;
        opensuse) col=5 ;;
        *)
            echo "[ERROR] Unsupported distro family: $family"
            return 1
            ;;
    esac

    echo "=== [${family}] Syncing package metadata ==="
    pkg_sync "$family"

    local pkgs_to_install=()
    local unavailable_logical=()
    while IFS=$'\t' read -r logical _arch fedora debian opensuse; do
        [[ -z "$logical" || "$logical" == \#* ]] && continue
        local pkg=""
        case "$col" in
            3) pkg="$fedora" ;;
            4) pkg="$debian" ;;
            5) pkg="$opensuse" ;;
        esac
        if [[ -z "$pkg" || "$pkg" == "-" ]]; then
            unavailable_logical+=("$logical")
        else
            pkgs_to_install+=("$pkg")
        fi
    done < "${REPO_DIR}/packages/common-apps.tsv"

    local failed_pkgs=()
    if [[ ${#pkgs_to_install[@]} -gt 0 ]]; then
        echo "=== [${family}] Installing mapped packages (${#pkgs_to_install[@]}) ==="
        if ! pkg_install "$family" "${pkgs_to_install[@]}"; then
            echo "[WARN] Batch install encountered missing packages; retrying individually..."
            for p in "${pkgs_to_install[@]}"; do
                pkg_install "$family" "$p" || failed_pkgs+=("$p")
            done
        fi
    fi

    if [[ ${#unavailable_logical[@]} -gt 0 ]]; then
        echo "[INFO] Not in default ${family} repos (install via COPR/PPA/Flatpak/source):"
        printf '  - %s\n' "${unavailable_logical[@]}"
    fi
    if [[ ${#failed_pkgs[@]} -gt 0 ]]; then
        echo "[WARN] Could not install these ${family} packages:"
        printf '  - %s\n' "${failed_pkgs[@]}"
    fi
}

ensure_fcitx_env() {
    local env_file="/etc/environment"
    local pairs=(
        "QT_IM_MODULE=fcitx"
        "XMODIFIERS=@im=fcitx"
    )
    # Wayland works better with GTK_IM_MODULE unset for fcitx5
    if grep -q "^GTK_IM_MODULE=fcitx" "$env_file" 2>/dev/null; then
        sudo sed -i 's/^GTK_IM_MODULE=fcitx/# GTK_IM_MODULE=fcitx/' "$env_file"
        echo "  [updated] Commented GTK_IM_MODULE=fcitx in ${env_file}"
    fi
    for pair in "${pairs[@]}"; do
        local key="${pair%%=*}"
        if grep -q "^${key}=" "$env_file" 2>/dev/null; then
            echo "  [ok] ${key} already set in ${env_file}"
        else
            echo "$pair" | sudo tee -a "$env_file" >/dev/null
            echo "  [added] ${pair} -> ${env_file}"
        fi
    done
}

if [[ "$DO_APP" == true ]]; then
    case "$DISTRO_FAMILY" in
        arch)
            install_arch_packages
            ;;
        fedora|debian|opensuse)
            install_cross_distro_packages "$DISTRO_FAMILY"
            ;;
        *)
            echo "[WARN] Unknown distro; skipping native package installation."
            ;;
    esac

    if command -v flatpak >/dev/null 2>&1 && [[ -s "${REPO_DIR}/packages/flatpak.txt" ]]; then
        echo "=== Installing Flatpak apps ==="
        flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
        mapfile -t FLATPAK_APPS < "${REPO_DIR}/packages/flatpak.txt"
        if [[ ${#FLATPAK_APPS[@]} -gt 0 ]]; then
            flatpak install -y flathub "${FLATPAK_APPS[@]}"
        fi
    fi
fi

LINK_ARGS=()
[[ "$DO_CONFIG" == true ]] && LINK_ARGS+=("--config")
[[ "$DO_PRESET" == true ]] && LINK_ARGS+=("--preset")

if [[ ${#LINK_ARGS[@]} -gt 0 ]]; then
    echo "=== Running link-dotfiles.sh (${LINK_ARGS[*]}) ==="
    bash "${REPO_DIR}/scripts/link-dotfiles.sh" "${LINK_ARGS[@]}"
fi

if [[ "$DO_CONFIG" == true ]]; then
    echo "=== Restoring Quickshell end4-pC ==="
    bash "${REPO_DIR}/scripts/restore-end4-pc.sh"
fi

if [[ "$DO_SYS" == true ]]; then
    echo "=== Applying /etc Fcitx5 environment & SDDM theme (if installed) ==="
    ensure_fcitx_env
    if [[ -d /usr/share/sddm/themes/silent ]]; then
        sudo mkdir -p /etc/sddm.conf.d
        sudo cp "${REPO_DIR}/etc/sddm.conf.d/10-wayland.conf" /etc/sddm.conf.d/10-wayland.conf
        echo "  [ok] Applied /etc/sddm.conf.d/10-wayland.conf"
        if [[ -f "${REPO_DIR}/etc/sddm/silent/default.conf" ]]; then
            sudo cp "${REPO_DIR}/etc/sddm/silent/default.conf" /usr/share/sddm/themes/silent/configs/default.conf
            echo "  [ok] Applied /usr/share/sddm/themes/silent/configs/default.conf"
        fi
    else
        echo "  [skip] /usr/share/sddm/themes/silent not found; skipped SDDM silent theme config."
    fi

    echo "=== Enabling services (best-effort) ==="
    for sys_svc in NetworkManager bluetooth cups; do
        if systemctl list-unit-files "${sys_svc}.service" &>/dev/null; then
            sudo systemctl enable "$sys_svc" >/dev/null 2>&1 || true
        fi
    done
    if systemctl list-unit-files sddm.service &>/dev/null && ! systemctl is-enabled display-manager.service &>/dev/null; then
        sudo systemctl enable sddm.service >/dev/null 2>&1 || true
    fi

    systemctl --user mask mako.service >/dev/null 2>&1 || true
    for usr_svc in ydotoold.service cliphist.service skwd-walld.service; do
        systemctl --user enable "$usr_svc" >/dev/null 2>&1 || true
    done
fi

echo ""
echo "=== DONE ==="
if [[ "$DO_SYS" == true ]]; then
    echo "Recommended final steps:"
    echo "  1. Set Fish as default shell: chsh -s \"\$(command -v fish)\""
    if [[ "$DISTRO_FAMILY" == "arch" ]]; then
        echo "  2. Enable GRUB_DISABLE_OS_PROBER=false in /etc/default/grub and run:"
        echo "     sudo grub-mkconfig -o /boot/grub/grub.cfg"
    else
        echo "  2. On ${DISTRO_FAMILY}, install Hyprland/Quickshell/AUR-only tools (matugen, cliphist, sddm-silent-theme) via COPR/PPA/source if needed."
    fi
    echo "  3. Verify Hyprland config (once Hyprland is installed): Hyprland --verify-config"
fi
