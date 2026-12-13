# linux-setup

Kho lưu trữ cá nhân đa distro để quản lý **dotfiles (GNU Stow)**, danh sách gói và script khôi phục môi trường Linux (hỗ trợ **Arch / CachyOS**, **Fedora**, **Debian / Ubuntu**, **openSUSE**).

## Cấu trúc thư mục

- `dotfiles/` — Các gói cấu hình cho **GNU Stow**, dùng chung mọi distro (`hypr`, `fish`, `nvim`, `fcitx5`, `kitty`, `btop`, `micro`, `cava`, `matugen`, `waybar`, `zed`, `skwd-wall-v2`, `sunshine`, `themes`, `fastfetch`, `illogical-impulse`, `quickshell-ii`, `shell`).
- `packages/`
  - `pkglist-arch-repo.txt` & `pkglist-aur.txt` — Bộ gói đầy đủ khi cài trên **Arch Linux** (`pacman` + `yay`).
  - `common-apps.tsv` — Bảng ánh xạ gói đa distro (`arch`, `fedora`, `debian`, `opensuse`) cho `bootstrap.sh`.
  - `flatpak.txt` — Ứng dụng Flatpak (chạy mọi distro).
  - `pkglist-cachyos-only-ref.txt` — Danh sách gói đặc thù CachyOS để tham khảo.
- `patches/` — Commit tham chiếu và `end4-pC.patch` cho Quickshell `pctrade/end4-pC`.
- `etc/` — Tham chiếu `/etc/environment` (Fcitx5) và `/etc/sddm.conf.d/10-wayland.conf`.
- `scripts/`
  - `lib-distro.sh` — Tự nhận diện distro qua `/etc/os-release` (`pacman` / `dnf` / `apt` / `zypper`).
  - `link-dotfiles.sh` — Cài `stow` (đa distro), backup file xung đột vào `~/.dotfiles-backup/` và tạo symlink toàn bộ `dotfiles/`.
  - `restore-end4-pc.sh` — Clone `pctrade/end4-pC` và apply `patches/end4-pC.patch`.
  - `setup-desktop.sh` — Script KDE cũ trên CachyOS (giữ để tham khảo).
- `bootstrap.sh` — Script khôi phục tự động đa distro (`./bootstrap.sh` hoặc `./bootstrap.sh --dotfiles-only`).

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

## 3. Khôi phục trên distro mới (Arch, Fedora, Ubuntu/Debian, openSUSE)

```bash
git clone git@github.com:<username>/linux-setup.git ~/linux-setup
cd ~/linux-setup
./bootstrap.sh
```

- Trên **Arch**: tự cài `yay`, toàn bộ `pkglist-arch-repo.txt`, `pkglist-aur.txt`, Flatpak, Stow dotfiles, `end4-pC`, `/etc/environment`, SDDM và services.
- Trên **Fedora / Ubuntu / openSUSE**: tự cài gói cốt lõi theo `packages/common-apps.tsv`, Flatpak, Stow dotfiles, `end4-pC`, biến Fcitx5 và báo rõ các gói cần nguồn ngoài (như Hyprland/Quickshell trên Fedora COPR hoặc Ubuntu).
- Nếu chỉ muốn link lại dotfiles (bỏ qua cài gói hệ thống): `./bootstrap.sh --dotfiles-only`.
