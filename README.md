# linux-setup

Kho lưu trữ cá nhân đa distro để quản lý **dotfiles (GNU Stow)**, danh sách gói và script khôi phục môi trường Linux (hỗ trợ **Arch / CachyOS**, **Fedora**, **Debian / Ubuntu**, **openSUSE**).

## Cấu trúc thư mục

```text
linux-setup/
├── bootstrap.sh                  # Script cài đặt chính đa distro (menu 1-5 hoặc flag --full/--config/--preset/--app)
├── README.md                     # Hướng dẫn sử dụng
│
├── dotfiles/                     # 18 gói cấu hình symlink bằng GNU Stow (--config / --full)
│   ├── btop/                     # Cấu hình monitor hệ thống btop
│   ├── cava/                     # Cấu hình audio visualizer cava
│   ├── fastfetch/                # Ảnh logo cho fastfetch (config.jsonc nằm trong templates/)
│   ├── fcitx5/                   # Bộ gõ tiếng Việt Fcitx5
│   ├── fish/                     # Fish shell (config.fish, fish_variables)
│   ├── hypr/                     # Hyprland & hyprlock (dùng ~/, tương thích mọi user)
│   ├── kde/                      # Cấu hình KDE (dolphinrc, kcminputrc, kdeglobals)
│   ├── kitty/                    # Terminal Kitty
│   ├── matugen/                  # Tạo bảng màu tự động từ wallpaper
│   ├── micro/                    # Text editor micro
│   ├── nvim/                     # Neovim
│   ├── quickshell-ii/            # Cấu hình Quickshell ii
│   ├── shell/                    # Bash/Zsh (.bashrc, .bash_profile, .bash_logout, .zshrc, .clang-format, user-dirs.dirs)
│   ├── skwd-wall-v2/             # Cấu hình wallpaper daemon skwd-wall-v2
│   ├── starship/                 # Prompt Starship (starship.toml)
│   ├── themes/                   # GTK 3/4, Kvantum, Qt5ct, fonts, icons, color-schemes, .face, .gtkrc-2.0
│   ├── waybar/                   # Thanh trạng thái Waybar
│   └── zed/                      # Editor Zed
│
├── templates/                    # Template JSON dùng placeholder __HOME__, copy & render ra ~/.config/ (--preset / --full)
│   └── .config/
│       ├── fastfetch/
│       │   └── config.jsonc.tmpl             # Cấu hình fastfetch (đường dẫn ảnh theo $HOME)
│       └── illogical-impulse/
│           ├── config.json.tmpl              # Cấu hình chính illogical-impulse
│           └── presets/
│               ├── Elaina.json.tmpl          # Preset theme Elaina
│               └── Lappy_&_Tex.json.tmpl     # Preset theme Lappy & Tex
│
├── packages/                     # Danh sách phần mềm (--app / --full)
│   ├── pkglist-arch-repo.txt     # Gói chính thức trên Arch Linux (pacman)
│   ├── pkglist-aur.txt           # Gói AUR trên Arch Linux (yay)
│   ├── common-apps.tsv           # Bảng ánh xạ gói đa distro (Arch / Fedora / Debian / openSUSE)
│   ├── flatpak.txt               # Ứng dụng Flatpak (dùng chung mọi distro)
│   └── pkglist-cachyos-only-ref.txt  # Gói đặc thù CachyOS (chỉ để tham khảo)
│
├── patches/                      # Bản vá cho Quickshell pctrade/end4-pC
│   ├── end4-pC.commit            # Commit gốc tham chiếu
│   └── end4-pC.patch             # Diff các chỉnh sửa riêng áp vào end4-pC
│
├── etc/                          # Cấu hình hệ thống ngoài $HOME (--full)
│   ├── environment               # Tham chiếu biến môi trường Fcitx5 (/etc/environment)
│   ├── sddm/silent/
│   │   └── default.conf          # Cấu hình theme SDDM Silent
│   └── sddm.conf.d/
│       └── 10-wayland.conf       # Cấu hình SDDM
│
└── scripts/                      # Các script hỗ trợ được bootstrap.sh gọi
    ├── lib-distro.sh             # Nhận diện distro qua /etc/os-release (pacman / dnf / apt / zypper)
    ├── link-dotfiles.sh          # Backup, unfold dir cũ, Stow dotfiles/ và render templates/ (--config / --preset)
    ├── restore-end4-pc.sh        # Clone pctrade/end4-pC và apply patches/end4-pC.patch
    └── setup-desktop.sh          # Script KDE cũ trên CachyOS (giữ để tham khảo)
```

---

## 1. Kích hoạt GNU Stow ngay trên máy hiện tại

```fish
cd ~/linux-setup
./scripts/link-dotfiles.sh
```

Sau khi chạy, mọi chỉnh sửa trong `~/.config/hypr`, `~/.config/fish`, `~/.config/nvim`... sẽ cập nhật thẳng vào `~/linux-setup/dotfiles/` để bạn `git commit` và `git push`.

> **Riêng `end4-pC`**: `~/.config/quickshell/end4-pC` là repo Git riêng. Nếu sửa thêm bên trong, cập nhật lại patch bằng:
> ```fish
> git -C ~/.config/quickshell/end4-pC diff > ~/linux-setup/patches/end4-pC.patch
> ```

---

## 2. Đẩy lên GitHub (nên để Private Repo)

```fish
git config --global user.name "Ten Cua Ban"
git config --global user.email "email@example.com"
cd ~/linux-setup && git commit -m "Initial multi-distro setup"

ssh-keygen -t ed25519 -C "email@example.com"
cat ~/.ssh/id_ed25519.pub
# Thêm public key vào GitHub -> Settings -> SSH and GPG keys, tạo repo Private "linux-setup" rồi:
git remote add origin git@github.com:<username>/linux-setup.git
git push -u origin main
```

---

## 3. Khôi phục trên distro mới / mọi username (Arch, Fedora, Ubuntu/Debian, openSUSE)

```bash
git clone https://github.com/pmin0981/linux-setup.git ~/linux-setup
cd ~/linux-setup
./bootstrap.sh           # Mở menu tương tác (1-4)
```

Hoặc truyền flag trực tiếp (có thể ghép nhiều flag):

```bash
./bootstrap.sh --full              # Cài app + link config + render preset + /etc env, SDDM, services
./bootstrap.sh --config            # Chỉ link dotfiles config + end4-pC (không cài gói hệ thống)
./bootstrap.sh --preset            # Chỉ render preset/personal JSON theo $HOME hiện tại
./bootstrap.sh --app               # Chỉ cài gói hệ thống + Flatpak
./bootstrap.sh --config --app      # Ghép tùy ý (ví dụ: cài app + link config, bỏ qua preset)
./bootstrap.sh --app --preset      # Ví dụ: cài app + render preset
./bootstrap.sh --dotfiles-only     # Alias cho --config --preset
```

> **Lưu ý về `templates/`**: Các file JSON được render từ `templates/*.tmpl` là bản **copy thật** vào `~/.config/...` (thay `__HOME__` bằng `$HOME` thật) nên `git status` luôn sạch trên mọi username. Nếu bạn sửa preset/config trực tiếp trong GUI, nhớ cập nhật lại file `.tmpl` tương ứng (đổi `/home/<user>` về `__HOME__`) trước khi `git commit`.
