#!/usr/bin/env bash
set -euo pipefail

DO_CONFIG=false
DO_PRESET=false

if [[ $# -eq 0 ]]; then
    DO_CONFIG=true
    DO_PRESET=true
else
    for arg in "$@"; do
        case "$arg" in
            --config) DO_CONFIG=true ;;
            --preset) DO_PRESET=true ;;
            -h|--help)
                echo "Usage: $0 [--config] [--preset]"
                echo "  --config   Symlink dotfiles packages from dotfiles/ with GNU Stow."
                echo "  --preset   Render personal/preset templates from templates/ using \$HOME."
                echo "  (no args)  Run both --config and --preset."
                exit 0
                ;;
            *)
                echo "[ERROR] Unknown option: $arg" >&2
                exit 1
                ;;
        esac
    done
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOTFILES_DIR="${REPO_DIR}/dotfiles"
TEMPLATES_DIR="${REPO_DIR}/templates"
BACKUP_DIR="${HOME}/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
SHARED_DIRS=(
    ".config"
    ".config/fastfetch"
    ".config/illogical-impulse"
    ".config/illogical-impulse/presets"
    ".config/quickshell"
    ".local"
    ".local/share"
    ".local/share/icons"
    ".local/share/icons/hicolor"
    ".local/share/themes"
    ".local/share/fonts"
    ".local/share/color-schemes"
)

# shellcheck source=scripts/lib-distro.sh
source "${REPO_DIR}/scripts/lib-distro.sh"

MISSING_TOOLS=()
if [[ "$DO_CONFIG" == true ]]; then
    command -v stow >/dev/null 2>&1 || MISSING_TOOLS+=("stow")
fi
command -v python3 >/dev/null 2>&1 || MISSING_TOOLS+=("python3")

if [[ ${#MISSING_TOOLS[@]} -gt 0 ]]; then
    DISTRO_FAMILY="$(detect_distro_family)"
    echo ">>> Installing missing prerequisites (${MISSING_TOOLS[*]}) for ${DISTRO_FAMILY}..."
    if [[ "$DISTRO_FAMILY" == "arch" ]]; then
        # Arch names the Python 3 package "python"
        ARCH_TOOLS=("${MISSING_TOOLS[@]/python3/python}")
        pkg_install "$DISTRO_FAMILY" "${ARCH_TOOLS[@]}"
    elif [[ "$DISTRO_FAMILY" != "unknown" ]]; then
        pkg_sync "$DISTRO_FAMILY"
        pkg_install "$DISTRO_FAMILY" "${MISSING_TOOLS[@]}"
    else
        echo "[ERROR] Please install (${MISSING_TOOLS[*]}) manually and re-run." >&2
        exit 1
    fi
fi

# Keep shared directories as real dirs so Stow symlinks inside them
# instead of folding the entire directory into the Git repo.
# If an older Stow run folded one into a symlink (possibly broken), unlink it first.
for rel in "${SHARED_DIRS[@]}"; do
    if [[ -L "${HOME}/${rel}" ]]; then
        unlink "${HOME}/${rel}"
        echo "  [unfold] Removed directory symlink ~/${rel}"
    fi
    mkdir -p "${HOME}/${rel}"
done

if [[ "$DO_CONFIG" == true ]]; then
    echo ">>> Backing up conflicting config targets..."
    python3 - "$DOTFILES_DIR" "$HOME" "$BACKUP_DIR" <<'PYEOF'
import os
import shutil
import sys

dotfiles_dir, home_dir, backup_dir = sys.argv[1], sys.argv[2], sys.argv[3]
shared_set = {
    ".config",
    ".config/fastfetch",
    ".config/illogical-impulse",
    ".config/illogical-impulse/presets",
    ".config/quickshell",
    ".local",
    ".local/share",
    ".local/share/icons",
    ".local/share/icons/hicolor",
    ".local/share/themes",
    ".local/share/fonts",
    ".local/share/color-schemes",
}

backed_up = 0

def handle_entry(pkg_root, rel_path):
    global backed_up
    src = os.path.join(pkg_root, rel_path)
    dst = os.path.join(home_dir, rel_path)

    if rel_path in shared_set:
        if os.path.isdir(src) and not os.path.islink(src):
            for child in sorted(os.listdir(src)):
                handle_entry(pkg_root, os.path.join(rel_path, child))
        return

    if not os.path.lexists(dst):
        return

    if os.path.islink(dst):
        if os.path.realpath(dst) == os.path.realpath(src):
            return
        os.unlink(dst)
        return

    bkp_dst = os.path.join(backup_dir, rel_path)
    os.makedirs(os.path.dirname(bkp_dst), exist_ok=True)
    shutil.move(dst, bkp_dst)
    backed_up += 1
    print(f"  [backup] ~/{rel_path} -> {bkp_dst}")

for pkg in sorted(os.listdir(dotfiles_dir)):
    pkg_root = os.path.join(dotfiles_dir, pkg)
    if not os.path.isdir(pkg_root):
        continue
    for top in sorted(os.listdir(pkg_root)):
        handle_entry(pkg_root, top)

if backed_up == 0:
    print("  No conflicting files needed backup.")
PYEOF

    mapfile -t PACKAGES < <(find "$DOTFILES_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
    echo ">>> Stowing config packages (${#PACKAGES[@]}): ${PACKAGES[*]}"
    stow -R -v -d "$DOTFILES_DIR" -t "$HOME" "${PACKAGES[@]}"
fi

if [[ "$DO_PRESET" == true && -d "$TEMPLATES_DIR" ]]; then
    echo ">>> Rendering personal/preset templates with HOME=${HOME}..."
    python3 - "$TEMPLATES_DIR" "$HOME" "$BACKUP_DIR" <<'PYEOF'
import os
import shutil
import sys

templates_dir, home_dir, backup_dir = sys.argv[1], sys.argv[2], sys.argv[3]

for root, _, files in os.walk(templates_dir):
    for name in sorted(files):
        if not name.endswith(".tmpl"):
            continue
        src = os.path.join(root, name)
        rel_tmpl = os.path.relpath(src, templates_dir)
        rel_dst = rel_tmpl[:-len(".tmpl")]
        dst = os.path.join(home_dir, rel_dst)

        with open(src, "r", encoding="utf-8") as f:
            rendered = f.read().replace("__HOME__", home_dir)

        os.makedirs(os.path.dirname(dst), exist_ok=True)

        if os.path.islink(dst):
            os.unlink(dst)
        elif os.path.isfile(dst):
            with open(dst, "r", encoding="utf-8") as f:
                existing = f.read()
            if existing == rendered:
                print(f"  [ok] ~/{rel_dst} (up to date)")
                continue
            bkp_dst = os.path.join(backup_dir, rel_dst)
            os.makedirs(os.path.dirname(bkp_dst), exist_ok=True)
            shutil.copy2(dst, bkp_dst)
            print(f"  [backup] ~/{rel_dst} -> {bkp_dst}")

        with open(dst, "w", encoding="utf-8") as f:
            f.write(rendered)
        print(f"  [render] ~/{rel_dst}")
PYEOF
fi

echo ">>> Done!"
