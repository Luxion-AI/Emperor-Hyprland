#!/usr/bin/env bash
set -euo pipefail

# ============================================================
#  Emperor-Hyprland v1.0.0 - Interactive Installer
#  Based on ML4W (My Linux for Work) by Stephan Raabe
# ============================================================

VERSION="1.0.0"
REPO_URL="https://github.com/Luxion-AI/Emperor-Hyprland"
HYPRLAND_MIN_VER="0.55.0"

INSTALL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$INSTALL_DIR/configs"
HOME_CONFIG="$HOME/.config"
CACHE_DIR="$HOME/.cache/emperor/hyprland-dotfiles"
ML4W_SETTINGS="$HOME_CONFIG/ml4w/settings"

DETECTED_DISTRO=""
DETECTED_GPU=""
GPU_VARIANT="default"
MONITOR_CONFIG=""
KEYBOARD_LAYOUT="us"
KEYBOARD_VARIANT=""
SELECTED_THEME="glass"
DEFAULT_TERMINAL="kitty"
DEFAULT_BROWSER="firefox"
DEFAULT_FILEMANAGER="nautilus"
BACKUP_DIR="$HOME/.config/backups/emperor-hyprland-$(date +%Y%m%d-%H%M%S)"

# ============================================================
#  COLOR OUTPUT
# ============================================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()    { echo -e "${GREEN}[OK]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()   { echo -e "${RED}[ERROR]${NC} $1"; }
header(){ echo -e "${CYAN}${BOLD}==>${NC} ${BOLD}$1${NC}"; }
step()  { echo -e "\n${CYAN}${BOLD}[$1/8]${NC} ${BOLD}$2${NC}"; }

# ============================================================
#  BANNER
# ============================================================
show_banner() {
    clear
    echo -e "${CYAN}${BOLD}"
    echo "  ╔══════════════════════════════════════════════╗"
    echo "  ║                                              ║"
    echo "  ║        EMPEROR-HYPRLAND v${VERSION}                ║"
    echo "  ║        Hyprland Dotfiles Installer           ║"
    echo "  ║                                              ║"
    echo "  ║  Based on ML4W (My Linux for Work)           ║"
    echo "  ║  by Stephan Raabe                            ║"
    echo "  ║                                              ║"
    echo "  ╚══════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# ============================================================
#  UTILITY FUNCTIONS
# ============================================================
confirm() {
    local prompt="$1"
    local default="${2:-y}"
    local yn="[Y/n]"

    if [ "$default" = "n" ]; then
        yn="[y/N]"
    fi

    read -r -p "$(echo -e "${CYAN}[?]${NC} $prompt $yn: ")" answer
    answer="${answer:-$default}"
    [[ "$answer" =~ ^[Yy]$ ]]
}

choose() {
    local prompt="$1"; shift
    local options=("$@")
    local choice=""

    echo -e "\n${CYAN}${BOLD}$prompt${NC}"
    for i in "${!options[@]}"; do
        echo -e "  ${BOLD}$((i+1))${NC}) ${options[$i]}"
    done

    while true; do
        read -r -p "$(echo -e "${CYAN}[?]${NC} Pilih [1-${#options[@]}]: ")" choice
        if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#options[@]}" ]; then
            echo "${options[$((choice-1))]}"
            return
        fi
    done
}

input_text() {
    local prompt="$1"
    local default="$2"
    local input=""

    read -r -p "$(echo -e "${CYAN}[?]${NC} $prompt [$default]: ")" input
    echo "${input:-$default}"
}

# ============================================================
#  STEP 0: PRE-FLIGHT DEPENDENCY CHECK
# ============================================================
check_system_deps() {
    header "Pre-flight: Memeriksa dependensi sistem..."

    local missing=()
    local essential_cmds=("sudo" "curl" "git" "bash" "grep" "sed" "awk")

    for cmd in "${essential_cmds[@]}"; do
        if ! command -v "$cmd" &>/dev/null; then
            missing+=("$cmd")
        fi
    done

    if [ ${#missing[@]} -gt 0 ]; then
        err "Dependensi sistem dasar tidak ditemukan: ${missing[*]}"
        err "Install manual terlebih dahulu:"
        echo ""
        case "$DETECTED_DISTRO" in
            arch)
                echo "  sudo pacman -S --needed ${missing[*]}"
                ;;
            fedora)
                echo "  sudo dnf install ${missing[*]}"
                ;;
        esac
        echo ""
        if ! confirm "Tetap lanjutkan? (mungkin gagal di step selanjutnya)" "n"; then
            exit 1
        fi
    else
        ok "Semua dependensi sistem dasar tersedia"
    fi
}

detect_aur_helper() {
    header "Memeriksa AUR helper..."

    local helpers=("yay" "paru" "trizen" "pamac")
    local found=""

    for h in "${helpers[@]}"; do
        if command -v "$h" &>/dev/null; then
            found="$h"
            break
        fi
    done

    if [ -n "$found" ]; then
        ok "AUR helper terdeteksi: ${BOLD}$found${NC}"
        echo "$found"
    else
        warn "Tidak ada AUR helper terdeteksi (yay/paru/trizen/pamac)"
        if confirm "Install yay (AUR helper) sekarang? (diperlukan untuk paket AUR)" "y"; then
            info "Menginstall yay..."
            sudo pacman -S --needed --noconfirm base-devel git 2>/dev/null || {
                warn "Gagal install base-devel/git"
            }
            local tmp_dir
            tmp_dir=$(mktemp -d)
            git clone https://aur.archlinux.org/yay-bin.git "$tmp_dir/yay-bin" 2>/dev/null || {
                git clone https://aur.archlinux.org/yay.git "$tmp_dir/yay" 2>/dev/null
                (cd "$tmp_dir/yay" && makepkg -si --noconfirm) || {
                    warn "Gagal install yay dari source. Paket AUR harus diinstall manual."
                    rm -rf "$tmp_dir"
                    echo "none"
                    return
                }
                ok "yay terinstall dari source"
                rm -rf "$tmp_dir"
                echo "yay"
                return
            }
            (cd "$tmp_dir/yay-bin" && makepkg -si --noconfirm) || {
                warn "Gagal install yay-bin. Coba yay dari source..."
                git clone https://aur.archlinux.org/yay.git "$tmp_dir/yay" 2>/dev/null
                (cd "$tmp_dir/yay" && makepkg -si --noconfirm) || {
                    warn "Gagal install yay. Paket AUR harus diinstall manual."
                    rm -rf "$tmp_dir"
                    echo "none"
                    return
                }
            }
            rm -rf "$tmp_dir"
            ok "yay terinstall"
            echo "yay"
        else
            warn "Melewati instalasi AUR helper. Paket AUR akan dilewati."
            echo "none"
        fi
    fi
}

# ============================================================
#  STEP 1: SYSTEM DETECTION
# ============================================================
detect_distro() {
    step "1" "Deteksi Distro & Hyprland"

    if [ -f /etc/os-release ]; then
        . /etc/os-release
        DETECTED_DISTRO="${ID}"
        info "Distro terdeteksi: ${BOLD}$NAME${NC}"

        case "$ID" in
            arch|endeavouros|manjaro|garuda|cachyos|arkane|artix|arcolinux)
                DETECTED_DISTRO="arch"
                ok "Arch-based distro terdeteksi"
                ;;
            fedora|nobara|ultramarine)
                DETECTED_DISTRO="fedora"
                ok "Fedora-based distro terdeteksi"
                ;;
            *)
                warn "Distro '$ID' tidak dikenali secara resmi"
                warn "Installer ini mendukung: Arch dan Fedora"
                if ! confirm "Lanjutkan dengan asumsi Arch-based?" "y"; then
                    err "Instalasi dibatalkan"
                    exit 1
                fi
                DETECTED_DISTRO="arch"
                ;;
        esac
    else
        err "Tidak dapat mendeteksi distro (/etc/os-release tidak ditemukan)"
        exit 1
    fi

    if ! command -v hyprctl &>/dev/null; then
        warn "Hyprland belum terinstall. Jalankan instalasi paket terlebih dahulu (Step 2)."
        return
    fi

    local hypr_ver
    hypr_ver=$(hyprctl version 2>/dev/null | head -1 | grep -oP 'Hyprland \K[\d.]+' || echo "0.0.0")
    info "Hyprland versi: $hypr_ver"

    if [ "$(printf '%s\n' "$HYPRLAND_MIN_VER" "$hypr_ver" | sort -V | head -1)" != "$HYPRLAND_MIN_VER" ]; then
        err "Hyprland versi $hypr_ver < $HYPRLAND_MIN_VER (minimum required)"
        err "Silakan upgrade Hyprland terlebih dahulu"
        exit 1
    fi
    ok "Hyprland versi $hypr_ver >= $HYPRLAND_MIN_VER"
}

# ============================================================
#  STEP 2: INSTALL PACKAGES
# ============================================================
parse_package_line() {
    local line="$1"
    local pkg

    # Strip leading whitespace
    pkg="${line#"${line%%[![:space:]]*}"}"
    # Remove leading dash/bullet if present
    pkg="${pkg#- }"
    pkg="${pkg#-}"
    # Strip trailing whitespace and comments
    pkg="${pkg%%[[:space:]]*}"
    # Remove any trailing comment delimiters
    pkg="${pkg%%#*}"

    echo "$pkg"
}

check_missing_packages() {
    local pkgs=("$@")
    local missing=()
    local found=()

    for pkg in "${pkgs[@]}"; do
        if pacman -Qi "$pkg" &>/dev/null; then
            found+=("$pkg")
        else
            missing+=("$pkg")
        fi
    done

    echo "${#found[@]} installed / ${#pkgs[@]} total"
    if [ ${#missing[@]} -gt 0 ]; then
        echo "  Missing: ${missing[*]}"
    fi

    # Return missing as array via global
    MISSING_PKGS=("${missing[@]}")
}

check_missing_packages_dnf() {
    local pkgs=("$@")
    local missing=()
    local found=()

    for pkg in "${pkgs[@]}"; do
        if rpm -q "$pkg" &>/dev/null; then
            found+=("$pkg")
        else
            missing+=("$pkg")
        fi
    done

    echo "${#found[@]} installed / ${#pkgs[@]} total"
    if [ ${#missing[@]} -gt 0 ]; then
        echo "  Missing: ${missing[*]}"
    fi

    MISSING_PKGS=("${missing[@]}")
}

install_packages_arch() {
    header "Menginstall paket untuk Arch Linux..."

    local aur_helper=""
    aur_helper=$(detect_aur_helper)

    local pacman_pkgs=()
    local aur_pkgs=()
    local in_pacman=true

    while IFS= read -r line; do
        [[ "$line" =~ ^[[:space:]]*#.*$ ]] && continue
        [[ -z "$(echo "$line" | tr -d '[:space:]')" ]] && continue
        if [[ "$line" =~ ^[[:space:]]*aur:[[:space:]]*$ ]]; then
            in_pacman=false
            continue
        fi
        if [[ "$line" =~ ^[[:space:]]*pacman:[[:space:]]*$ ]]; then
            in_pacman=true
            continue
        fi

        local pkg
        pkg=$(parse_package_line "$line")
        if $in_pacman; then
            pacman_pkgs+=("$pkg")
        else
            aur_pkgs+=("$pkg")
        fi
    done < "$INSTALL_DIR/packages/arch.txt"

    echo ""
    info "Official packages (${#pacman_pkgs[@]}):"
    check_missing_packages "${pacman_pkgs[@]}"
    echo ""
    info "AUR packages (${#aur_pkgs[@]}):"
    for p in "${aur_pkgs[@]}"; do echo "  - $p"; done

    if ! confirm "Install/lanjutkan instalasi paket?" "y"; then
        warn "Melewati instalasi paket"
        return
    fi

    if [ ${#MISSING_PKGS[@]} -gt 0 ]; then
        info "Installing ${#MISSING_PKGS[@]} missing official packages..."
        sudo pacman -S --needed --noconfirm "${MISSING_PKGS[@]}" || {
            warn "Batch install gagal, mencoba satu per satu..."
            for pkg in "${MISSING_PKGS[@]}"; do
                sudo pacman -S --needed --noconfirm "$pkg" 2>/dev/null || warn "Gagal: $pkg"
            done
        }
    else
        ok "Semua official packages sudah terinstall"
    fi

    if [ ${#aur_pkgs[@]} -gt 0 ] && [ "$aur_helper" != "none" ]; then
        info "Installing ${#aur_pkgs[@]} AUR packages via $aur_helper..."
        for pkg in "${aur_pkgs[@]}"; do
            if "$aur_helper" -Qi "$pkg" &>/dev/null; then
                info "  $pkg sudah terinstall, skip"
                continue
            fi
            info "  Installing $pkg..."
            "$aur_helper" -S --needed --noconfirm "$pkg" 2>/dev/null || warn "Gagal: $pkg"
        done
    elif [ ${#aur_pkgs[@]} -gt 0 ]; then
        warn "AUR helper tidak tersedia. Paket berikut harus diinstall manual:"
        for pkg in "${aur_pkgs[@]}"; do
            echo "  - $pkg"
        done
    fi
}

install_packages_fedora() {
    header "Menginstall paket untuk Fedora..."

    local dnf_pkgs=()

    while IFS= read -r line; do
        [[ "$line" =~ ^[[:space:]]*#.*$ ]] && continue
        [[ -z "$(echo "$line" | tr -d '[:space:]')" ]] && continue
        [[ "$line" =~ ^[[:space:]]*dnf:[[:space:]]*$ ]] && continue
        [[ "$line" =~ ^[[:space:]]*aur:[[:space:]]*$ ]] && continue
        [[ "$line" =~ ^[[:space:]]*pacman:[[:space:]]*$ ]] && continue

        local pkg
        pkg=$(parse_package_line "$line")
        dnf_pkgs+=("$pkg")
    done < "$INSTALL_DIR/packages/fedora.txt"

    info "Packages (${#dnf_pkgs[@]}):"
    check_missing_packages_dnf "${dnf_pkgs[@]}"

    if ! confirm "Install/lanjutkan instalasi paket?" "y"; then
        warn "Melewati instalasi paket"
        return
    fi

    if [ ${#MISSING_PKGS[@]} -gt 0 ]; then
        info "Installing ${#MISSING_PKGS[@]} missing packages..."
        sudo dnf install -y "${MISSING_PKGS[@]}" || {
            warn "Batch install gagal, mencoba satu per satu..."
            for pkg in "${MISSING_PKGS[@]}"; do
                sudo dnf install -y "$pkg" 2>/dev/null || warn "Gagal: $pkg"
            done
        }
    else
        ok "Semua packages sudah terinstall"
    fi
}

install_packages() {
    step "2" "Instalasi Dependensi Paket"

    # Check for gum (nice-to-have UI)
    if ! command -v gum &>/dev/null && [ "$DETECTED_DISTRO" = "arch" ]; then
        info "Menginstall gum (UI helper)..."
        sudo pacman -S --needed --noconfirm gum 2>/dev/null || true
    fi

    case "$DETECTED_DISTRO" in
        arch)    install_packages_arch ;;
        fedora)  install_packages_fedora ;;
    esac

    ok "Instalasi paket selesai"
}

# ============================================================
#  STEP 3: GPU DETECTION
# ============================================================
detect_gpu() {
    step "3" "Deteksi GPU & Environment"

    DETECTED_GPU="intel"

    if lspci 2>/dev/null | grep -iE "vga|3d" | grep -qi "nvidia"; then
        DETECTED_GPU="nvidia"
        info "GPU NVIDIA terdeteksi"
    elif lspci 2>/dev/null | grep -iE "vga|3d" | grep -qi "amd"; then
        DETECTED_GPU="amd"
        info "GPU AMD terdeteksi"
    elif lspci 2>/dev/null | grep -iE "vga|3d" | grep -qi "intel"; then
        DETECTED_GPU="intel"
        info "GPU Intel terdeteksi"
    else
        info "GPU: tidak teridentifikasi, menggunakan default"
    fi

    local gpu_choice
    gpu_choice=$(choose "Pilih environment variant:" \
        "default (Intel/AMD - no special env)" \
        "nvidia (NVIDIA proprietary drivers)" \
        "kvm (Virtual Machine - software rendering)")

    case "$gpu_choice" in
        *nvidia*)  GPU_VARIANT="nvidia" ;;
        *kvm*)     GPU_VARIANT="kvm" ;;
        *)         GPU_VARIANT="default" ;;
    esac

    ok "GPU variant: ${BOLD}$GPU_VARIANT${NC}"
}

# ============================================================
#  STEP 4: MONITOR DETECTION
# ============================================================
detect_monitors() {
    step "4" "Deteksi & Konfigurasi Monitor"

    echo -e "\n${CYAN}${BOLD}Pilih konfigurasi monitor:${NC}"
    echo "  1) Auto-detect (recommended)"
    echo "  2) 1920x1080 @ 60Hz (standard)"
    echo "  3) 1920x1080 @ 144Hz (gaming)"
    echo "  4) 2560x1440 @ 60Hz (QHD)"
    echo "  5) 2560x1440 @ 120Hz (QHD gaming)"
    echo "  6) 3440x1440 @ 60Hz (Ultrawide)"
    echo "  7) 1366x768 (laptop)"
    echo "  8) Custom input"

    local mon_choice
    while true; do
        read -r -p "$(echo -e "${CYAN}[?]${NC} Pilih [1-8]: ")" mon_choice
        case "$mon_choice" in
            1)
                MONITOR_CONFIG="preferred"
                info "Menggunakan resolusi preferred (auto-detect)"
                break
                ;;
            2)
                MONITOR_CONFIG="1920x1080"
                info "1920x1080 @ 60Hz"
                break
                ;;
            3)
                MONITOR_CONFIG="2560x1440"
                info "2560x1440 @ 144Hz (fallback to QHD 60Hz jika tidak tersedia)"
                break
                ;;
            4)
                MONITOR_CONFIG="2560x1440"
                info "2560x1440 @ 60Hz"
                break
                ;;
            5)
                MONITOR_CONFIG="2560x1440@120"
                info "2560x1440 @ 120Hz"
                break
                ;;
            6)
                MONITOR_CONFIG="3440x1440"
                info "3440x1440 Ultrawide"
                break
                ;;
            7)
                MONITOR_CONFIG="1366x768"
                info "1366x768 Laptop"
                break
                ;;
            8)
                MONITOR_CONFIG=$(input_text "Masukkan nama file variant monitor (contoh: 1920x1080)" "preferred")
                break
                ;;
        esac
    done

    local scale
    scale=$(input_text "Scale monitor (1, 1.25, 1.5, 2)" "1")
    export MONITOR_SCALE="$scale"
    ok "Monitor: ${BOLD}$MONITOR_CONFIG${NC}, Scale: ${BOLD}$scale${NC}"
}

# ============================================================
#  STEP 5: KEYBOARD
# ============================================================
detect_keyboard() {
    step "5" "Konfigurasi Keyboard"

    if command -v localectl &>/dev/null; then
        local current_layout
        current_layout=$(localectl status 2>/dev/null | grep "X11 Layout" | awk '{print $3}' || echo "us")
        info "Keyboard terdeteksi: $current_layout"
        KEYBOARD_LAYOUT=$(input_text "Keyboard layout" "$current_layout")
    else
        KEYBOARD_LAYOUT=$(input_text "Keyboard layout" "us")
    fi

    KEYBOARD_VARIANT=$(input_text "Keyboard variant (kosongkan jika tidak ada)" "")

    ok "Keyboard: ${BOLD}$KEYBOARD_LAYOUT${NC} ${KEYBOARD_VARIANT:+($KEYBOARD_VARIANT)}"
}

# ============================================================
#  STEP 6: THEME
# ============================================================
select_theme() {
    step "6" "Pilih Tema"

    SELECTED_THEME=$(choose "Pilih tema tampilan:" \
        "glass (Glassmorphism dengan Rofi)" \
        "glass-walker (Glassmorphism dengan Walker launcher)" \
        "modern (Modern dengan Rofi)" \
        "modern-walker (Modern dengan Walker launcher)" \
        "transparent (Full transparent)")

    case "$SELECTED_THEME" in
        glass)           SELECTED_THEME="glass" ;;
        glass-walker*)   SELECTED_THEME="glass-walker" ;;
        modern)          SELECTED_THEME="modern" ;;
        modern-walker*)  SELECTED_THEME="modern-walker" ;;
        transparent*)    SELECTED_THEME="transparent" ;;
    esac

    ok "Tema: ${BOLD}$SELECTED_THEME${NC}"
}

# ============================================================
#  STEP 7: DEFAULT APPS
# ============================================================
select_default_apps() {
    step "7" "Konfigurasi Aplikasi Default"

    DEFAULT_TERMINAL=$(input_text "Terminal default" "kitty")
    DEFAULT_BROWSER=$(input_text "Browser default" "firefox")
    DEFAULT_FILEMANAGER=$(input_text "File manager default" "nautilus")

    echo ""
    info "Terminal:     $DEFAULT_TERMINAL"
    info "Browser:      $DEFAULT_BROWSER"
    info "File Manager: $DEFAULT_FILEMANAGER"
}

# ============================================================
#  STEP 8: DEPLOY CONFIGS
# ============================================================
backup_existing() {
    if [ -d "$HOME_CONFIG/hypr" ] || [ -d "$HOME_CONFIG/waybar" ]; then
        if confirm "Backup konfigurasi lama ke ${GREEN}$BACKUP_DIR${NC}?" "y"; then
            mkdir -p "$BACKUP_DIR"

            for dir in hypr waybar kitty rofi swaync wlogout fastfetch matugen \
                       waypaper btop nwg-dock-hyprland gtk-3.0 gtk-4.0 qt6ct \
                       ml4w ml4w-dotfiles-settings emperor-dotfiles-installer \
                       emperor-dotfiles-settings emperor-statusbar walker \
                       quickshell ohmyposh bashrc fish vim zshrc; do
                if [ -e "$HOME_CONFIG/$dir" ]; then
                    cp -r "$HOME_CONFIG/$dir" "$BACKUP_DIR/" 2>/dev/null || true
                fi
            done

            ok "Backup tersimpan di $BACKUP_DIR"
        fi
    fi
}

deploy_configs() {
    step "8" "Deploy Konfigurasi"

    backup_existing

    header "Mengcopy file konfigurasi ke ~/.config/..."

    # Copy each config directory
    local config_dirs=(
        "hypr" "waybar" "kitty" "rofi" "swaync" "wlogout" "fastfetch"
        "matugen" "waypaper" "btop" "nwg-dock-hyprland" "gtk-3.0" "gtk-4.0"
        "qt6ct" "walker" "quickshell" "ohmyposh" "bashrc" "fish" "vim"
        "zshrc"
    )

    for dir in "${config_dirs[@]}"; do
        if [ -d "$CONFIG_DIR/$dir" ]; then
            mkdir -p "$HOME_CONFIG/$dir"
            cp -r "$CONFIG_DIR/$dir/"* "$HOME_CONFIG/$dir/" 2>/dev/null || true
        fi
    done

    # ML4W framework (symlink approach)
    mkdir -p "$HOME_CONFIG/ml4w"
    cp -r "$CONFIG_DIR/ml4w/"* "$HOME_CONFIG/ml4w/" 2>/dev/null || true

    # Emperor dotfiles installer
    mkdir -p "$HOME_CONFIG/emperor-dotfiles-installer"
    cp -r "$CONFIG_DIR/emperor-dotfiles-installer/"* "$HOME_CONFIG/emperor-dotfiles-installer/" 2>/dev/null || true

    # Emperor dotfiles settings
    mkdir -p "$HOME_CONFIG/emperor-dotfiles-settings"
    cp -r "$CONFIG_DIR/emperor-dotfiles-settings/"* "$HOME_CONFIG/emperor-dotfiles-settings/" 2>/dev/null || true

    # Emperor statusbar
    mkdir -p "$HOME_CONFIG/emperor-statusbar"
    cp -r "$CONFIG_DIR/emperor-statusbar/"* "$HOME_CONFIG/emperor-statusbar/" 2>/dev/null || true

    # ML4W Dotfiles Settings
    mkdir -p "$HOME_CONFIG/ml4w-dotfiles-settings"
    cp -r "$CONFIG_DIR/ml4w-dotfiles-settings/"* "$HOME_CONFIG/ml4w-dotfiles-settings/" 2>/dev/null || true

    ok "Konfigurasi dicopy ke ~/.config/"

    fix_hardcoded_paths
}

fix_hardcoded_paths() {
    header "Fixing absolute paths..."

    # Fix hyprpaper.conf if using hardcoded $HOME (which hyprpaper doesn't expand)
    local hp_conf="$HOME_CONFIG/hypr/hyprpaper.conf"
    if [ -f "$hp_conf" ]; then
        sed -i "s|\$HOME|$HOME|g" "$hp_conf"
        ok "Fixed hyprpaper.conf paths"
    fi
}

# ============================================================
#  GENERATE DEVICE-SPECIFIC CONFIGS
# ============================================================
generate_monitor_config() {
    local cfg_file="$HOME_CONFIG/hypr/monitors.lua"

    if [ "$MONITOR_CONFIG" = "preferred" ]; then
        cat > "$cfg_file" << 'LUA'
------------------------------------------------------
-- Monitor Setup (Auto-Detected)
------------------------------------------------------

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = MONITOR_SCALE_PLACEHOLDER
})
LUA
        sed -i "s/MONITOR_SCALE_PLACEHOLDER/${MONITOR_SCALE:-1}/g" "$cfg_file"
    else
        local variant_file="$HOME_CONFIG/hypr/conf/monitors/$MONITOR_CONFIG.lua"
        if [ -f "$variant_file" ]; then
            local scale="${MONITOR_SCALE:-1}"
            cat > "$cfg_file" << LUA
------------------------------------------------------
-- Monitor Setup ($MONITOR_CONFIG, Scale: $scale)
------------------------------------------------------

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = $scale
})
LUA
        else
            warn "Variant monitor '$MONITOR_CONFIG' tidak ditemukan, gunakan preferred"
            cat > "$cfg_file" << LUA
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = ${MONITOR_SCALE:-1}
})
LUA
        fi
    fi
    ok "Monitor config generated"
}

generate_environment_config() {
    local cfg_file="$HOME_CONFIG/hypr/conf/environment.lua"

    if [ "$GPU_VARIANT" = "nvidia" ] && [ -f "$HOME_CONFIG/hypr/conf/environments/nvidia.lua" ]; then
        cat > "$cfg_file" << 'LUA'
local name = "nvidia.lua"
load_variant(name,"environments")
LUA
        ok "Environment: NVIDIA variant"
    elif [ "$GPU_VARIANT" = "kvm" ] && [ -f "$HOME_CONFIG/hypr/conf/environments/kvm.lua" ]; then
        cat > "$cfg_file" << 'LUA'
local name = "kvm.lua"
load_variant(name,"environments")
LUA
        ok "Environment: KVM variant"
    else
        cat > "$cfg_file" << 'LUA'
local name = "default.lua"
load_variant(name,"environments")
LUA
        ok "Environment: Default"
    fi
}

generate_input_config() {
    local cfg_file="$HOME_CONFIG/hypr/input.lua"

    cat > "$cfg_file" << LUA
-- -----------------------------------------------------
-- Input Configuration
-- Generated by Emperor-Hyprland Installer
-- -----------------------------------------------------

hl.config({
    input = {
        kb_layout    = "${KEYBOARD_LAYOUT}",
        kb_variant   = "${KEYBOARD_VARIANT}",
        kb_model     = "",
        kb_options   = "grp:alt_shift_toggle",
        kb_rules     = "",

        follow_mouse = 1,

        sensitivity  = 0,

        touchpad     = {
            natural_scroll = true,
        },
    },
})
LUA
    ok "Keyboard config: $KEYBOARD_LAYOUT"
}

generate_settings() {
    header "Generating settings files..."

    mkdir -p "$ML4W_SETTINGS"

    echo "$DEFAULT_TERMINAL" > "$ML4W_SETTINGS/terminal.sh"
    echo "$DEFAULT_BROWSER" > "$ML4W_SETTINGS/browser.sh"
    echo "$DEFAULT_FILEMANAGER" > "$ML4W_SETTINGS/filemanager"

    if [[ "$SELECTED_THEME" == *"walker"* ]]; then
        echo "walker" > "$ML4W_SETTINGS/launcher"
    elif [[ "$SELECTED_THEME" == "transparent" ]]; then
        echo "rofi" > "$ML4W_SETTINGS/launcher"
    else
        echo "rofi" > "$ML4W_SETTINGS/launcher"
    fi

    case "$SELECTED_THEME" in
        glass)
            echo "/emperor-glass-center;/emperor-glass-center/default" > "$ML4W_SETTINGS/waybar-theme.sh"
            echo "glass" > "$ML4W_SETTINGS/dock-theme"
            echo "glass" > "$ML4W_SETTINGS/walker-theme"
            echo "default.lua" > "$ML4W_SETTINGS/variant_window"
            ;;
        glass-walker)
            echo "/emperor-glass;/emperor-glass/default" > "$ML4W_SETTINGS/waybar-theme.sh"
            echo "glass" > "$ML4W_SETTINGS/dock-theme"
            echo "glass" > "$ML4W_SETTINGS/walker-theme"
            echo "default.lua" > "$ML4W_SETTINGS/variant_window"
            ;;
        modern)
            echo "/emperor-modern;/emperor-modern/default" > "$ML4W_SETTINGS/waybar-theme.sh"
            echo "modern" > "$ML4W_SETTINGS/dock-theme"
            echo "modern" > "$ML4W_SETTINGS/walker-theme"
            echo "border-2.lua" > "$ML4W_SETTINGS/variant_window"
            ;;
        modern-walker)
            echo "/emperor-modern;/emperor-modern/default" > "$ML4W_SETTINGS/waybar-theme.sh"
            echo "modern" > "$ML4W_SETTINGS/dock-theme"
            echo "modern" > "$ML4W_SETTINGS/walker-theme"
            echo "border-2.lua" > "$ML4W_SETTINGS/variant_window"
            ;;
        transparent)
            echo "/emperor-transparent-centered;/emperor-transparent-centered/default" > "$ML4W_SETTINGS/waybar-theme.sh"
            echo "transparent" > "$ML4W_SETTINGS/dock-theme"
            echo "glass" > "$ML4W_SETTINGS/walker-theme"
            echo "transparent.lua" > "$ML4W_SETTINGS/variant_window"
            ;;
    esac

    # Default settings
    echo "50x30" > "$ML4W_SETTINGS/blur.sh"
    echo "True" > "$ML4W_SETTINGS/waybar_appmenu.sh"
    echo "True" > "$ML4W_SETTINGS/waybar_network.sh"
    echo "True" > "$ML4W_SETTINGS/waybar_systray.sh"
    echo "True" > "$ML4W_SETTINGS/waybar_window.sh"
    echo "3" > "$ML4W_SETTINGS/rofi_bordersize.sh"
    echo "default.lua" > "$ML4W_SETTINGS/variant_animation"
    echo "default.lua" > "$ML4W_SETTINGS/variant_decoration"
    echo "default.lua" > "$ML4W_SETTINGS/variant_keybinding"
    echo "default.lua" > "$ML4W_SETTINGS/variant_windowrule"
    echo "default.lua" > "$ML4W_SETTINGS/variant_monitor"
    echo "default.lua" > "$ML4W_SETTINGS/variant_environment"
    echo "default.lua" > "$ML4W_SETTINGS/variant_layout"
    echo "default.lua" > "$ML4W_SETTINGS/variant_workspace"
    echo "cursor_trail 1" > "$ML4W_SETTINGS/kitty-cursor-trail.conf"
    echo "btop" > "$ML4W_SETTINGS/systemmonitor"
    echo "evolution" > "$ML4W_SETTINGS/email"
    echo "blueman-manager" > "$ML4W_SETTINGS/bluetooth.sh"
    echo "nmtui" > "$ML4W_SETTINGS/networkmanager.sh"
    echo "flatpak run org.gnome.Calculator" > "$ML4W_SETTINGS/calculator.sh"
    echo "pinta" > "$ML4W_SETTINGS/screenshot-editor"
    echo "yay" > "$ML4W_SETTINGS/aur.sh"

    mkdir -p "$CACHE_DIR"

    ok "Settings files generated"
}

# ============================================================
#  POST-INSTALL
# ============================================================
post_install() {
    header "Post-Install Setup"

    if command -v matugen &>/dev/null; then
        local default_wp="$HOME_CONFIG/ml4w/wallpapers/default.jpg"
        if [ -f "$default_wp" ]; then
            info "Generating skema warna awal dengan matugen..."
            matugen image "$default_wp" --mode dark 2>/dev/null || warn "matugen gagal, warna akan menggunakan default"
            ok "Skema warna dihasilkan"
        fi
    else
        warn "matugen tidak ditemukan. Install manual untuk theme generation."
    fi

    if [ -f "$CONFIG_DIR/ml4w/assets/emperor-logo-white.png" ]; then
        mkdir -p "$HOME_CONFIG/emperor/assets"
        cp "$CONFIG_DIR/ml4w/assets/emperor-logo-white.png" "$HOME_CONFIG/emperor/assets/" 2>/dev/null || true
    fi

    # Create emperor symlink for backwards compatibility
    if [ ! -e "$HOME_CONFIG/emperor" ]; then
        ln -sf "$HOME_CONFIG/ml4w" "$HOME_CONFIG/emperor" 2>/dev/null || true
        ok "Symlink ~/.config/emperor -> ~/.config/ml4w dibuat"
    fi

    chmod +x "$HOME_CONFIG/ml4w/scripts/"* 2>/dev/null || true
    chmod +x "$HOME_CONFIG/hypr/scripts/"* 2>/dev/null || true
    chmod +x "$HOME_CONFIG/waybar/launch.sh" 2>/dev/null || true
    chmod +x "$HOME_CONFIG/waybar/themeswitcher.sh" 2>/dev/null || true
    chmod +x "$HOME_CONFIG/waybar/toggle.sh" 2>/dev/null || true

    ok "Permission scripts disetel"
}

show_completion() {
    echo ""
    echo -e "${GREEN}${BOLD}"
    echo "  ╔══════════════════════════════════════════════╗"
    echo "  ║                                              ║"
    echo "  ║     INSTALASI EMPEROR-HYPRLAND SELESAI!      ║"
    echo "  ║                                              ║"
    echo "  ╚══════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo ""
    echo -e "  ${BOLD}Ringkasan:${NC}"
    echo -e "  Distro:        ${GREEN}$DETECTED_DISTRO${NC}"
    echo -e "  GPU:           ${GREEN}$GPU_VARIANT${NC}"
    echo -e "  Monitor:       ${GREEN}$MONITOR_CONFIG (scale: ${MONITOR_SCALE:-1})${NC}"
    echo -e "  Keyboard:      ${GREEN}$KEYBOARD_LAYOUT${NC}"
    echo -e "  Tema:          ${GREEN}$SELECTED_THEME${NC}"
    echo -e "  Terminal:      ${GREEN}$DEFAULT_TERMINAL${NC}"
    echo -e "  Backup:        ${GREEN}$BACKUP_DIR${NC}"
    echo ""
    echo -e "  ${BOLD}Langkah selanjutnya:${NC}"
    echo -e "  1. ${YELLOW}Logout${NC} dari session saat ini"
    echo -e "  2. Pilih ${CYAN}Hyprland${NC} di display manager (SDDM/GDM)"
    echo -e "  3. Login untuk memulai Hyprland dengan Emperor rice"
    echo ""
    echo -e "  ${BOLD}Keybindings utama:${NC}"
    echo -e "  SUPER + Return    = Terminal"
    echo -e "  SUPER + B         = Browser"
    echo -e "  SUPER + E         = File Manager"
    echo -e "  SUPER + Space     = App Launcher (Rofi/Walker)"
    echo -e "  SUPER + T         = Toggle Float"
    echo -e "  SUPER + Q         = Tutup Window"
    echo -e "  SUPER + Ctrl + P  = Power Menu"
    echo ""
    echo -e "  ${BOLD}${CYAN}Credit:${NC} Based on ML4W (My Linux for Work) by Stephan Raabe"
    echo -e "  ${BOLD}${CYAN}Repo:${NC}   $REPO_URL"
    echo ""
}

# ============================================================
#  MAIN
# ============================================================
main() {
    show_banner

    if ! confirm "Mulai instalasi Emperor-Hyprland v${VERSION}?" "y"; then
        echo "Instalasi dibatalkan."
        exit 0
    fi

    detect_distro
    check_system_deps

    if confirm "Install dependensi paket? (Skip jika sudah terinstall)" "y"; then
        install_packages
    fi

    detect_gpu
    detect_monitors
    detect_keyboard
    select_theme
    select_default_apps
    deploy_configs

    generate_monitor_config
    generate_environment_config
    generate_input_config
    generate_settings

    post_install
    show_completion
}

main "$@"
