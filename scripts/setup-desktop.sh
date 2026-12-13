#!/usr/bin/env bash
# ==============================================================================
# Script: setup-desktop.sh
# Mục đích: Kiểm tra, hoàn thiện KDE Plasma Desktop và cài đặt các ứng dụng cần thiết
# Hệ điều hành: CachyOS / Arch Linux
# Chạy với quyền: root (sudo ./setup-desktop.sh)
# ==============================================================================

set -euo pipefail

# Màu hiển thị
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}====================================================${NC}"
echo -e "${CYAN}   SCRIPT THIẾT LẬP MÔI TRƯỜNG DESKTOP & ỨNG DỤNG   ${NC}"
echo -e "${CYAN}                  (CachyOS / KDE)                  ${NC}"
echo -e "${CYAN}====================================================${NC}"

# Kiểm tra quyền root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}[LỖI] Script này yêu cầu quyền root.${NC}"
   echo -e "Vui lòng chạy lại bằng: ${YELLOW}sudo $0${NC}"
   exit 1
fi

# Cập nhật cơ sở dữ liệu kho phần mềm
echo -e "\n${BLUE}[1/5] Đồng bộ danh sách gói (pacman -Sy)...${NC}"
pacman -Sy --noconfirm

# ------------------------------------------------------------------------------
# Danh sách các gói cần cài đặt
# ------------------------------------------------------------------------------

# 1. Bổ trợ gõ tiếng Việt và nén/giải nén thiết yếu
CORE_PKGS=(
    "fcitx5-gtk"           # Hỗ trợ gõ tiếng Việt trong app GTK (Firefox, Chrome,...)
    "7zip"                 # Hỗ trợ nén/giải nén 7z chuẩn cho Ark & Dolphin
    "zip"                  # Hỗ trợ nén zip
    "gst-plugins-good"     # Bộ codec GStreamer thiết yếu
)

# 2. Ứng dụng tài liệu & văn phòng
OFFICE_PKGS=(
    "okular"               # Trình đọc PDF / tài liệu tiêu chuẩn KDE
    "libreoffice-fresh"    # Bộ ứng dụng văn phòng (Word, Excel, PowerPoint)
    "hunspell"             # Kiểm tra chính tả
)

# 3. Lập trình & font chữ lập trình
DEV_PKGS=(
    "code"                 # Visual Studio Code (Open Source build trong repo)
    "ttf-jetbrains-mono"   # Font chữ JetBrains Mono
)

# 4. Đa phương tiện & tiện ích bổ sung
EXTRA_PKGS=(
    "vlc"                  # Trình phát video VLC
    "cups"                 # Hỗ trợ máy in
    "print-manager"        # Quản lý máy in trên KDE
)

# Hàm kiểm tra và cài đặt danh sách gói
install_packages() {
    local category_name="$1"
    shift
    local pkgs=("$@")
    local to_install=()

    echo -e "\n${BLUE}>>> Đang kiểm tra ${category_name}...${NC}"
    for pkg in "${pkgs[@]}"; do
        if pacman -Q "$pkg" &>/dev/null; then
            echo -e "  ${GREEN}✓${NC} Đã có: $pkg"
        else
            echo -e "  ${YELLOW}+${NC} Cần cài: $pkg"
            to_install+=("$pkg")
        fi
    done

    if [ ${#to_install[@]} -gt 0 ]; then
        echo -e "${CYAN}Đang cài đặt: ${to_install[*]}${NC}"
        pacman -S --noconfirm --needed "${to_install[@]}"
        echo -e "${GREEN}[OK] Đã hoàn thành nhóm ${category_name}!${NC}"
    else
        echo -e "${GREEN}[OK] Mọi gói trong nhóm ${category_name} đều đã đầy đủ.${NC}"
    fi
}

# ------------------------------------------------------------------------------
# Thực thi cài đặt các nhóm
# ------------------------------------------------------------------------------
echo -e "\n${BLUE}[2/5] Cài đặt các gói cốt lõi và bổ trợ hệ thống...${NC}"
install_packages "Cốt lõi & Tiếng Việt (Fcitx5 GTK, 7zip, Codecs)" "${CORE_PKGS[@]}"

echo -e "\n${BLUE}[3/5] Cài đặt Văn phòng & Đọc PDF...${NC}"
install_packages "Văn phòng (Okular, LibreOffice)" "${OFFICE_PKGS[@]}"

echo -e "\n${BLUE}[4/5] Cài đặt Công cụ Lập trình & Fonts...${NC}"
install_packages "Lập trình (VS Code, JetBrains Mono)" "${DEV_PKGS[@]}"

# Bật service CUPS nếu đã cài
if pacman -Q cups &>/dev/null; then
    systemctl enable --now cups.service &>/dev/null || true
fi

# ------------------------------------------------------------------------------
# Cấu hình biến môi trường Fcitx5 trong /etc/environment
# ------------------------------------------------------------------------------
echo -e "\n${BLUE}[5/5] Kiểm tra cấu hình bộ gõ tiếng Việt Fcitx5...${NC}"
ENV_FILE="/etc/environment"

add_env_var() {
    local var_name="$1"
    local var_value="$2"
    if grep -q "^${var_name}=" "$ENV_FILE" 2>/dev/null; then
        echo -e "  ${GREEN}✓${NC} Biến $var_name đã tồn tại."
    else
        echo "${var_name}=${var_value}" >> "$ENV_FILE"
        echo -e "  ${GREEN}+${NC} Đã thêm: ${var_name}=${var_value} vào $ENV_FILE"
    fi
}

add_env_var "GTK_IM_MODULE" "fcitx"
add_env_var "QT_IM_MODULE" "fcitx"
add_env_var "XMODIFIERS" "@im=fcitx"

echo -e "\n${GREEN}====================================================${NC}"
echo -e "${GREEN}             HOÀN TẤT THIẾT LẬP HỆ THỐNG!           ${NC}"
echo -e "${GREEN}====================================================${NC}"
echo -e "Các thành phần đã được hoàn thiện:"
echo -e "  • Bộ gõ Fcitx5 (GTK/Qt) & biến môi trường tiếng Việt"
echo -e "  • Trình nén/giải nén 7-Zip & Zip cho Dolphin/Ark"
echo -e "  • Trình đọc tài liệu PDF Okular & Bộ ứng dụng LibreOffice"
echo -e "  • Trình soạn thảo mã nguồn VS Code & Font JetBrains Mono"
echo -e "\n${YELLOW}Gợi ý:${NC} Hãy đăng xuất (Log out) rồi đăng nhập lại hoặc khởi động lại máy"
echo -e "để toàn bộ biến môi trường gõ tiếng Việt có hiệu lực đầy đủ trên mọi ứng dụng."
