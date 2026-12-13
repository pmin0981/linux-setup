#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOTFILES_DIR="${REPO_DIR}/dotfiles"
BACKUP_DIR="${HOME}/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
SHARED_DIRS=(
    ".config"
    ".config/quickshell"
    ".config/sunshine"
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
command -v stow >/dev/null 2>&1 || MISSING_TOOLS+=("stow")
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
for rel in "${SHARED_DIRS[@]}"; do
    mkdir -p "${HOME}/${rel}"
done

# Back up any existing non-symlink target that would conflict with Stow.
python3 - "$DOTFILES_DIR" "$HOME" "$BACKUP_DIR" <<'PYEOF'
import os
import shutil
import sys

dotfiles_dir, home_dir, backup_dir = sys.argv[1], sys.argv[2], sys.argv[3]
shared_set = {
    ".config",
    ".config/quickshell",
    ".config/sunshine",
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

echo ">>> Stowing packages: ${PACKAGES[*]}"
stow -R -v -d "$DOTFILES_DIR" -t "$HOME" "${PACKAGES[@]}"

echo ">>> Done! All dotfiles are now symlinked from ${DOTFILES_DIR}."
