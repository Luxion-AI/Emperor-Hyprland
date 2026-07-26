# Emperor-Hyprland v1.0.0

[![Hyprland](https://img.shields.io/badge/Hyprland-%3E%3D0.55.0-blue?logo=hyprland)](https://hyprland.org/)
[![Version](https://img.shields.io/badge/version-1.0.0-green)](https://github.com/Luxion-AI/Emperor-Hyprland)
[![Arch](https://img.shields.io/badge/Arch%20Linux-supported-1793D1?logo=archlinux)](https://archlinux.org/)
[![Fedora](https://img.shields.io/badge/Fedora-supported-51A2DA?logo=fedora)](https://fedoraproject.org/)

**Hyprland dotfiles dengan konfigurasi adaptif untuk multi-device.**

Konfigurasi Hyprland yang lengkap dengan installer interaktif yang secara otomatis menyesuaikan ke hardware device target. Dibangun di atas [ML4W (My Linux for Work)](https://github.com/mylinuxforwork/dotfiles) oleh **Stephan Raabe** dan dimodifikasi secara ekstensif.

---

## Preview

| Fitur | Deskripsi |
|-------|-----------|
| **WM** | Hyprland (Wayland compositor) |
| **Bar** | Waybar dengan 9 tema (glass, modern, transparent, dll) |
| **Launcher** | Rofi + Walker |
| **Terminal** | Kitty |
| **Notifikasi** | SwayNC (Sway Notification Center) |
| **Lockscreen** | Hyprlock |
| **Idle Daemon** | Hypridle |
| **Wallpaper** | awww + matugen (auto color generation) |
| **Dock** | nwg-dock-hyprland |
| **Theming** | 5 tema: Glass, Glass-Walker, Modern, Modern-Walker, Transparent |

---

## Requirements

- **Arch Linux** (atau turunannya: EndeavourOS, Manjaro, Garuda, CachyOS)
- **Fedora** (atau turunannya: Nobara)
- **Hyprland >= 0.55.0**
- Koneksi internet untuk instalasi dependensi

---

## Quick Install

Instalasi satu perintah via curl:

```bash
bash <(curl -s https://raw.githubusercontent.com/Luxion-AI/Emperor-Hyprland/main/install.sh)
```

## Manual Install

```bash
git clone https://github.com/Luxion-AI/Emperor-Hyprland.git
cd Emperor-Hyprland
chmod +x install.sh
./install.sh
```

---

## Fitur Installer

Installer akan memandu Anda melalui **8 langkah interaktif**:

| Step | Deskripsi | Auto-Detect |
|------|-----------|-------------|
| **1** | Deteksi distro & cek versi Hyprland | Distro, versi Hyprland |
| **2** | Instalasi dependensi paket | Pacman / DNF otomatis |
| **3** | Deteksi GPU | NVIDIA, AMD, Intel |
| **4** | Konfigurasi monitor | Resolusi, refresh rate, scale |
| **5** | Konfigurasi keyboard | Layout otomatis via `localectl` |
| **6** | Pilih tema | 5 tema tersedia |
| **7** | Aplikasi default | Terminal, browser, file manager |
| **8** | Deploy & generate config | Konfigurasi disesuaikan ke hardware |

### Adaptasi Device Lain

Installer secara otomatis:

- **Mendeteksi GPU** — memilih environment variant (NVIDIA/Intel/AMD/KVM)
- **Mendeteksi monitor** — konfigurasi resolusi, refresh rate, dan scaling yang tepat
- **Mendeteksi keyboard layout** — menyesuaikan layout keyboard lokal
- **Menyesuaikan paket** — otomatis install via pacman/yay (Arch) atau dnf (Fedora)
- **Backup konfigurasi lama** — menyimpan ke `~/.config/backups/emperor-hyprland-*`

---

## Keybindings

| Kombinasi | Aksi |
|-----------|------|
| `SUPER + Return` | Buka terminal |
| `SUPER + B` | Buka browser |
| `SUPER + E` | Buka file manager |
| `SUPER + Space` | App launcher (Rofi/Walker) |
| `SUPER + T` | Toggle floating window |
| `SUPER + Q` | Tutup window |
| `SUPER + F` | Fullscreen |
| `SUPER + M` | Maximize |
| `SUPER + V` | Clipboard history |
| `SUPER + S` | Toggle scratchpad |
| `SUPER + Ctrl + P` | Power menu |
| `SUPER + Ctrl + L` | Lock screen |
| `SUPER + Shift + A` | Toggle animations |
| `SUPER + Ctrl + R` | Reload Hyprland |
| `SUPER + Tab` | Overview (quickshell) |
| `SUPER + Alt + G` | Game mode |
| `SUPER + Shift + H` | Toggle night light (hyprsunset) |

---

## Struktur Konfigurasi

```
~/.config/
├── hypr/                  # Hyprland core config (Lua-based)
│   ├── hyprland.lua       # Main entry point
│   ├── monitors.lua       # Monitor setup (auto-generated)
│   ├── input.lua          # Keyboard & input (auto-generated)
│   ├── conf/              # Modular config variants
│   │   ├── animations/    # 11 animation variants
│   │   ├── decorations/   # 10 decoration variants
│   │   ├── environments/  # GPU-specific env vars
│   │   ├── keybindings/   # Keybinding configs
│   │   ├── monitors/      # 13 monitor presets
│   │   └── windows/       # 14 window style variants
│   └── scripts/           # Helper scripts (18 scripts)
├── waybar/                # Status bar (9 themes)
├── kitty/                 # Terminal emulator
├── rofi/                  # App launcher
├── swaync/                # Notification center
├── wlogout/               # Power/logout menu
├── hyprlock.conf          # Lockscreen
├── hypridle.conf          # Idle management
├── matugen/               # Color scheme generator
├── ml4w/                  # ML4W framework core
│   ├── settings/          # Runtime settings (57 files)
│   ├── scripts/           # Utility scripts (36 scripts)
│   ├── themes/            # Theme definitions (5 themes)
│   └── wallpapers/        # Default wallpapers
└── nwg-dock-hyprland/     # Dock bar
```

---

## Themes

| Theme | Style | Launcher | Waybar Theme |
|-------|-------|----------|--------------|
| **Glass** | Glassmorphism, blur, transparency | Rofi | glass-center |
| **Glass-Walker** | Glassmorphism + Walker | Walker | glass |
| **Modern** | Modern solid + borders | Rofi | modern |
| **Modern-Walker** | Modern + Walker | Walker | modern |
| **Transparent** | Full transparent, minimal | Rofi | transparent-centered |

---

## Credits

Konfigurasi ini merupakan modifikasi dari:

**[ML4W (My Linux for Work) Dotfiles](https://github.com/mylinuxforwork/dotfiles)**  
by **Stephan Raabe** ([@mylinuxforwork](https://github.com/mylinuxforwork))

- Framework dotfiles management (installer, settings, themes)
- Emperor mod: custom theming, Quickshell integration, Walker support, additional animations & variants

---

## License

Konfigurasi ini mengikuti lisensi yang sama dengan ML4W Dotfiles upstream.

---

## Troubleshooting

**Wallpaper tidak muncul?**
```bash
~/.config/ml4w/scripts/emperor-wallpaper --random
```

**Waybar tidak muncul?**
```bash
~/.config/waybar/launch.sh
```

**Warna tidak sesuai?**
```bash
matugen image ~/.config/ml4w/wallpapers/default.jpg
```

**Hyprland crash?**
Periksa log:
```bash
cat /tmp/hypr/$(ls -t /tmp/hypr/ | head -1)/hyprland.log
```

**Reset ke default:**
```bash
# Backup akan otomatis dibuat saat install ulang
# Atau hapus dan install ulang:
rm -rf ~/.config/hypr ~/.config/ml4w
./install.sh
```

---

<div align="center">
  <sub>Made with ❤️ for the Hyprland community</sub>
</div>
