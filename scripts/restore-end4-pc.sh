#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="${HOME}/.config/quickshell/end4-pC"
REPO_URL="https://github.com/pctrade/end4-pC.git"
PATCH_FILE="${REPO_DIR}/patches/end4-pC.patch"
COMMIT_FILE="${REPO_DIR}/patches/end4-pC.commit"

mkdir -p "$(dirname "$TARGET_DIR")"

if [[ -d "${TARGET_DIR}/.git" ]]; then
    echo ">>> ${TARGET_DIR} already exists as a Git repo; skipping clone."
    exit 0
fi

if [[ -e "$TARGET_DIR" ]]; then
    BACKUP="${HOME}/.dotfiles-backup/end4-pC-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$(dirname "$BACKUP")"
    mv "$TARGET_DIR" "$BACKUP"
    echo ">>> Moved existing ${TARGET_DIR} to ${BACKUP}"
fi

echo ">>> Cloning ${REPO_URL}..."
git clone "$REPO_URL" "$TARGET_DIR"

if [[ -f "$COMMIT_FILE" ]]; then
    PINNED_COMMIT="$(tr -d '[:space:]' < "$COMMIT_FILE")"
    if [[ -n "$PINNED_COMMIT" ]] && git -C "$TARGET_DIR" cat-file -e "${PINNED_COMMIT}^{commit}" 2>/dev/null; then
        git -C "$TARGET_DIR" checkout -b local-setup "$PINNED_COMMIT"
    fi
fi

if [[ -s "$PATCH_FILE" ]]; then
    echo ">>> Applying local patch ${PATCH_FILE}..."
    git -C "$TARGET_DIR" apply "$PATCH_FILE"
fi

echo ">>> end4-pC restored at ${TARGET_DIR}."
