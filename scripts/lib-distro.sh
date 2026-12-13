#!/usr/bin/env bash
# Shared distro detection and package-manager helpers for linux-setup.

detect_distro_family() {
    if [[ ! -r /etc/os-release ]]; then
        echo "unknown"
        return 0
    fi

    # shellcheck disable=SC1091
    source /etc/os-release
    local id_val="${ID:-}"
    local like_val="${ID_LIKE:-}"
    local combined=" ${id_val,,} ${like_val,,} "

    if [[ "$combined" == *" arch "* || "$combined" == *" cachyos "* || "$combined" == *" manjaro "* || "$combined" == *" endeavouros "* ]]; then
        echo "arch"
    elif [[ "$combined" == *" fedora "* || "$combined" == *" rhel "* || "$combined" == *" centos "* ]]; then
        echo "fedora"
    elif [[ "$combined" == *" debian "* || "$combined" == *" ubuntu "* ]]; then
        echo "debian"
    elif [[ "$combined" == *" suse "* || "$combined" == *" opensuse"* ]]; then
        echo "opensuse"
    else
        echo "unknown"
    fi
}

pkg_sync() {
    local family="$1"
    case "$family" in
        arch)
            sudo pacman -Syu --noconfirm
            ;;
        fedora)
            sudo dnf makecache
            ;;
        debian)
            sudo apt-get update
            ;;
        opensuse)
            sudo zypper refresh
            ;;
        *)
            echo "[ERROR] Unsupported distro family for automatic package sync." >&2
            return 1
            ;;
    esac
}

pkg_install() {
    local family="$1"
    shift
    [[ $# -eq 0 ]] && return 0

    case "$family" in
        arch)
            sudo pacman -S --needed --noconfirm "$@"
            ;;
        fedora)
            sudo dnf install -y "$@"
            ;;
        debian)
            sudo apt-get install -y "$@"
            ;;
        opensuse)
            sudo zypper install -y "$@"
            ;;
        *)
            echo "[ERROR] Cannot install packages automatically on unknown distro: $*" >&2
            return 1
            ;;
    esac
}
