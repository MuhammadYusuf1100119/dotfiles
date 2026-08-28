#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════╗
# ║          Arch Linux Console Rice - Full Setup           ║
# ║    Fish + Starship + Fastfetch + lsd + Nerd Fonts       ║
# ╚══════════════════════════════════════════════════════════╝

set -euo pipefail

# ── Warna untuk output ──────────────────────────────────────
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
RESET='\033[0m'

log()  { echo -e "${CYAN}${BOLD}[→]${RESET} $*"; }
ok()   { echo -e "${GREEN}${BOLD}[✓]${RESET} $*"; }
warn() { echo -e "${YELLOW}${BOLD}[!]${RESET} $*"; }
die()  { echo -e "${RED}${BOLD}[✗]${RESET} $*" >&2; exit 1; }

# ── Cek pacman ─────────────────────────────────────────────
command -v pacman &>/dev/null || die "Skrip ini hanya untuk Arch Linux / turunannya."

# Semua paket target ada di repo resmi — gunakan pacman langsung
PKG() { sudo pacman -S --needed --noconfirm "$@"; }

# ── Rebuild paru jika rusak (libalpm versi mismatch) ────────
if command -v paru &>/dev/null && ! paru --version &>/dev/null 2>&1; then
    warn "paru rusak (libalpm mismatch) — rebuilding dari AUR..."
    sudo pacman -S --needed --noconfirm git base-devel
    tmp=$(mktemp -d)
    git clone https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
    (cd "$tmp/paru-bin" && makepkg -si --noconfirm)
    rm -rf "$tmp"
    ok "paru berhasil di-rebuild"
elif ! command -v paru &>/dev/null && ! command -v yay &>/dev/null; then
    warn "Tidak ada AUR helper — menginstal paru..."
    sudo pacman -S --needed --noconfirm git base-devel
    tmp=$(mktemp -d)
    git clone https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
    (cd "$tmp/paru-bin" && makepkg -si --noconfirm)
    rm -rf "$tmp"
    ok "paru terinstal"
fi

echo ""
echo -e "${CYAN}${BOLD}"
cat << 'EOF'
   ___             __       __    _
  / _ | __________/ /      / /   (_)__  __ ____ __
 / __ |/ __/ __/ _ /  _   / /__ / / _ \/ // /\ \ /
/_/ |_/_/  \__/_//_/ (_) /____/_/_//_/\_,_//_\_\

        Console Rice Setup untuk Arch Linux
EOF
echo -e "${RESET}"
echo ""

# ════════════════════════════════════════════════════════════
# 1. PAKET DASAR
# ════════════════════════════════════════════════════════════
log "Memperbarui sistem..."
sudo pacman -Syu --noconfirm

log "Menginstal paket utama..."
PKG \
    fish \
    starship \
    fastfetch \
    lsd \
    bat \
    fzf \
    zoxide \
    eza \
    fd \
    ripgrep \
    htop \
    btop \
    neovim \
    git \
    curl \
    wget \
    unzip \
    man-db \
    man-pages

ok "Paket utama selesai diinstal"

# ════════════════════════════════════════════════════════════
# 2. NERD FONT (JetBrains Mono — mendukung semua ikon)
# ════════════════════════════════════════════════════════════
log "Menginstal Nerd Font (JetBrainsMono)..."
PKG ttf-jetbrains-mono-nerd

ok "Nerd Font terinstal"

# ════════════════════════════════════════════════════════════
# 3. FISH — SET SEBAGAI DEFAULT SHELL
# ════════════════════════════════════════════════════════════
log "Mengatur fish sebagai shell default..."
FISH_PATH="$(command -v fish)"

# Tambahkan ke /etc/shells jika belum ada
grep -qxF "$FISH_PATH" /etc/shells || echo "$FISH_PATH" | sudo tee -a /etc/shells

# Ubah shell default pengguna saat ini
if [[ "$SHELL" != "$FISH_PATH" ]]; then
    chsh -s "$FISH_PATH"
    ok "Default shell diganti ke fish (berlaku setelah login ulang)"
else
    ok "fish sudah menjadi shell default"
fi

# ════════════════════════════════════════════════════════════
# 4. KONFIGURASI FISH
# ════════════════════════════════════════════════════════════
log "Menulis konfigurasi fish..."

FISH_DIR="$HOME/.config/fish"
mkdir -p "$FISH_DIR/functions" "$FISH_DIR/conf.d"

# config.fish utama
cat > "$FISH_DIR/config.fish" << 'FISHEOF'
# ──────────────────────────────────────────────────────────
#  Fish Config — Arch Linux Rice
# ──────────────────────────────────────────────────────────

# Matikan greeting bawaan fish
set -g fish_greeting ""

# ── PATH ──────────────────────────────────────────────────
fish_add_path ~/.local/bin
fish_add_path ~/.cargo/bin

# ── Variabel lingkungan ───────────────────────────────────
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx PAGER   bat
set -gx BAT_THEME "Catppuccin-mocha"
set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --follow --exclude .git"
set -gx FZF_DEFAULT_OPTS "--height 40% --layout=reverse --border --color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 --color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc --color=marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8"

# ── Alias ls → lsd ───────────────────────────────────────
alias ls    "lsd --icon always --color always"
alias l     "lsd --icon always --color always -l"
alias ll    "lsd --icon always --color always -la"
alias lt    "lsd --icon always --color always --tree --depth 2"
alias lta   "lsd --icon always --color always --tree --depth 3 -a"

# ── Alias umum ───────────────────────────────────────────
alias ..    "cd .."
alias ...   "cd ../.."
alias ....  "cd ../../.."
alias c     "clear"
alias q     "exit"

# ── Editor ───────────────────────────────────────────────
alias vim   "nvim"
alias vi    "nvim"
alias nano  "nvim"

# ── Pacman / AUR ─────────────────────────────────────────
alias pac   "sudo pacman"
alias pacs  "sudo pacman -S"
alias pacr  "sudo pacman -Rns"
alias pacq  "pacman -Q"
alias pacss "pacman -Ss"
alias upd   "sudo pacman -Syu"

# ── Utilitas ─────────────────────────────────────────────
alias cat    "bat"
alias grep   "grep --color=auto"
alias df     "df -h"
alias du     "du -h"
alias free   "free -h"
alias ip     "ip -color=auto"

# ── Git singkat ───────────────────────────────────────────
alias gs  "git status"
alias ga  "git add"
alias gc  "git commit"
alias gp  "git push"
alias gl  "git log --oneline --graph --decorate"

# ── zoxide menggantikan cd ────────────────────────────────
zoxide init fish | source

# ── Starship prompt ──────────────────────────────────────
starship init fish | source

# ── fzf key-bindings ─────────────────────────────────────
fzf --fish | source

# ── Tampilkan fastfetch hanya di sesi interaktif pertama ─
if status is-interactive
    and not set -q FASTFETCH_SHOWN
    set -gx FASTFETCH_SHOWN 1
    fastfetch
end
FISHEOF

ok "Konfigurasi fish selesai"

# ════════════════════════════════════════════════════════════
# 5. STARSHIP — TEMA CATPPUCCIN MOCHA
# ════════════════════════════════════════════════════════════
log "Menulis konfigurasi Starship..."

mkdir -p "$HOME/.config"
cat > "$HOME/.config/starship.toml" << 'STAREOF'
# ──────────────────────────────────────────────────────────
#  Starship — Catppuccin Mocha palette
# ──────────────────────────────────────────────────────────
"$schema" = "https://starship.rs/config-schema.json"

format = """
[╭─](bold #6c7086)\
$os\
$username\
$hostname\
$directory\
$git_branch\
$git_status\
$git_metrics\
$fill\
$nodejs$rust$python$golang$java$php\
$cmd_duration\
$time\
[─╮](bold #6c7086)
[╰─](bold #6c7086)$character"""

add_newline = true

palette = "catppuccin_mocha"

[os]
disabled = false
style = "bg:surface0 fg:text"
format = "[ $symbol]($style)"

[os.symbols]
Arch = "󰣇"
Ubuntu = ""
Debian = ""
Fedora = ""
Manjaro = ""
NixOS = ""
Pop = ""
Windows = "󰍲"
Macos = "󰀵"

[username]
style_user   = "bg:surface0 fg:lavender bold"
style_root   = "bg:surface0 fg:red bold"
format       = "[ $user]($style)"
disabled     = false
show_always  = false

[hostname]
ssh_only = false
style    = "bg:surface0 fg:sapphire"
format   = "[@$hostname ]($style)"

[directory]
style            = "bg:surface1 fg:sky bold"
read_only_style  = "bg:surface1 fg:red"
format           = "[ 󰉋 $path]($style)[$read_only]($read_only_style)[ ](bg:surface2)"
truncation_length = 4
truncate_to_repo = true
read_only        = " 󰌾"

[git_branch]
symbol = " "
style  = "bg:surface2 fg:mauve"
format = "[ $symbol$branch]($style)"

[git_status]
style  = "bg:surface2 fg:red"
format = "[ $all_status$ahead_behind ]($style)"

[git_metrics]
added_style   = "bg:surface2 fg:green"
deleted_style = "bg:surface2 fg:red"
format        = "([+$added ]($added_style))([-$deleted ]($deleted_style))"
disabled      = false

[fill]
symbol = " "

[nodejs]
symbol = "󰎙 "
style  = "bg:surface1 fg:green"
format = "[ $symbol$version ]($style)"

[rust]
symbol = "󱘗 "
style  = "bg:surface1 fg:peach"
format = "[ $symbol$version ]($style)"

[python]
symbol = "󰌛 "
style  = "bg:surface1 fg:yellow"
format = "[ $symbol$version ]($style)"

[golang]
symbol = "󰟓 "
style  = "bg:surface1 fg:teal"
format = "[ $symbol$version ]($style)"

[java]
symbol = "󰬷 "
style  = "bg:surface1 fg:red"
format = "[ $symbol$version ]($style)"

[cmd_duration]
min_time   = 500
style      = "fg:yellow"
format     = "[ 󱦟 $duration ]($style)"

[time]
disabled  = false
style     = "fg:overlay1"
format    = "[ 󰥔 $time ]($style)"
time_format = "%H:%M"

[character]
success_symbol = "[❯](bold fg:green)"
error_symbol   = "[❯](bold fg:red)"
vimcmd_symbol  = "[❮](bold fg:lavender)"

# ── Catppuccin Mocha palette ───────────────────────────────
[palettes.catppuccin_mocha]
rosewater = "#f5e0dc"
flamingo  = "#f2cdcd"
pink      = "#f5c2e7"
mauve     = "#cba6f7"
red       = "#f38ba8"
maroon    = "#eba0ac"
peach     = "#fab387"
yellow    = "#f9e2af"
green     = "#a6e3a1"
teal      = "#94e2d5"
sky       = "#89dceb"
sapphire  = "#74c7ec"
blue      = "#89b4fa"
lavender  = "#b4befe"
text      = "#cdd6f4"
subtext1  = "#bac2de"
subtext0  = "#a6adc8"
overlay2  = "#9399b2"
overlay1  = "#7f849c"
overlay0  = "#6c7086"
surface2  = "#585b70"
surface1  = "#45475a"
surface0  = "#313244"
base      = "#1e1e2e"
mantle    = "#181825"
crust     = "#11111b"
STAREOF

ok "Konfigurasi Starship selesai"

# ════════════════════════════════════════════════════════════
# 6. FASTFETCH — KONFIGURASI KHUSUS ARCH LINUX
# ════════════════════════════════════════════════════════════
log "Menulis konfigurasi Fastfetch..."

FETCH_DIR="$HOME/.config/fastfetch"
mkdir -p "$FETCH_DIR"

cat > "$FETCH_DIR/config.jsonc" << 'FETCHEOF'
{
    "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
    "logo": {
        "source": "arch",
        "color": {
            "1": "cyan",
            "2": "blue"
        },
        "padding": {
            "top": 1,
            "left": 2,
            "right": 2
        }
    },
    "display": {
        "separator": " 󰁔 ",
        "color": {
            "keys":   "blue",
            "title":  "cyan"
        },
        "bar": {
            "charElapsed": "━",
            "charTotal":   "─",
            "borderLeft":  "[",
            "borderRight": "]"
        }
    },
    "modules": [
        {
            "type": "title",
            "format": "{6}@{7}",
            "color": {
                "user": "cyan",
                "at":   "white",
                "host": "blue"
            }
        },
        "separator",
        {
            "type": "os",
            "key": "  OS",
            "keyColor": "cyan"
        },
        {
            "type": "kernel",
            "key": "  Kernel",
            "keyColor": "cyan"
        },
        {
            "type": "packages",
            "key": "󰏗  Packages",
            "keyColor": "blue"
        },
        {
            "type": "shell",
            "key": "  Shell",
            "keyColor": "blue"
        },
        {
            "type": "wm",
            "key": "󱂬  WM",
            "keyColor": "mauve"
        },
        {
            "type": "terminal",
            "key": "  Terminal",
            "keyColor": "mauve"
        },
        {
            "type": "terminalfont",
            "key": "  Font",
            "keyColor": "mauve"
        },
        {
            "type": "theme",
            "key": "󰉼  Theme",
            "keyColor": "green"
        },
        {
            "type": "icons",
            "key": "  Icons",
            "keyColor": "green"
        },
        {
            "type": "cursor",
            "key": "󰳾  Cursor",
            "keyColor": "green"
        },
        "break",
        {
            "type": "cpu",
            "key": "  CPU",
            "keyColor": "red"
        },
        {
            "type": "gpu",
            "key": "󰿵  GPU",
            "keyColor": "red"
        },
        {
            "type": "memory",
            "key": "󰍛  Memory",
            "keyColor": "yellow",
            "format": "{1} / {2} ({3})"
        },
        {
            "type": "disk",
            "key": "󰋊  Disk",
            "keyColor": "yellow",
            "folders": "/",
            "format": "{1} / {2} ({3})"
        },
        {
            "type": "display",
            "key": "󰍹  Display",
            "keyColor": "yellow"
        },
        {
            "type": "uptime",
            "key": "󰅐  Uptime",
            "keyColor": "yellow"
        },
        "break",
        {
            "type": "colors",
            "paddingLeft": 0,
            "symbol": "circle"
        }
    ]
}
FETCHEOF

ok "Konfigurasi Fastfetch selesai"

# ════════════════════════════════════════════════════════════
# 7. BAT — TEMA CATPPUCCIN MOCHA
# ════════════════════════════════════════════════════════════
log "Menginstal tema Catppuccin untuk bat..."

BAT_THEMES="$(bat --config-dir)/themes"
mkdir -p "$BAT_THEMES"

curl -sLo "$BAT_THEMES/Catppuccin-mocha.tmTheme" \
    "https://raw.githubusercontent.com/catppuccin/bat/main/themes/Catppuccin%20Mocha.tmTheme"

bat cache --build &>/dev/null
ok "Tema bat selesai"

# ════════════════════════════════════════════════════════════
# 8. LSD — KONFIGURASI IKON & WARNA
# ════════════════════════════════════════════════════════════
log "Menulis konfigurasi lsd..."

mkdir -p "$HOME/.config/lsd"
cat > "$HOME/.config/lsd/config.yaml" << 'LSDEOF'
# ── lsd config ────────────────────────────────────────────
classic:          false
blocks:           [permission, user, size, date, name]
color:            always
icons:
  when:           always
  theme:          fancy
  separator:      " "
layout:           grid
sorting:
  column:         name
  dir-grouping:   first
date:             "+%d %b %Y %H:%M"
size:             short
permission:       rwx
symlink-arrow:    "➜"
total-size:       false
LSDEOF

ok "Konfigurasi lsd selesai"

# ════════════════════════════════════════════════════════════
# 9. BTOP — TEMA CATPPUCCIN
# ════════════════════════════════════════════════════════════
log "Menginstal tema btop..."

BTOP_THEME_DIR="$HOME/.config/btop/themes"
mkdir -p "$BTOP_THEME_DIR"

curl -sLo "$BTOP_THEME_DIR/catppuccin_mocha.theme" \
    "https://raw.githubusercontent.com/catppuccin/btop/main/themes/catppuccin_mocha.theme"

# Terapkan tema di config btop
mkdir -p "$HOME/.config/btop"
if [[ -f "$HOME/.config/btop/btop.conf" ]]; then
    sed -i 's/^color_theme =.*/color_theme = "catppuccin_mocha"/' "$HOME/.config/btop/btop.conf"
else
    echo 'color_theme = "catppuccin_mocha"' > "$HOME/.config/btop/btop.conf"
    echo 'theme_background = false'        >> "$HOME/.config/btop/btop.conf"
fi

ok "Tema btop selesai"

# ════════════════════════════════════════════════════════════
# 10. FISH ABBR (SINGKATAN INTERAKTIF)
# ════════════════════════════════════════════════════════════
log "Menambahkan abbreviations fish..."

# Jalankan dalam konteks fish
fish -c '
    abbr --add --global ff fastfetch
    abbr --add --global bt btop
    abbr --add --global ht htop
    abbr --add --global nv nvim
    abbr --add --global mk mkdir -p
    abbr --add --global rm "rm -i"
    abbr --add --global cp "cp -i"
    abbr --add --global mv "mv -i"
' 2>/dev/null || warn "Tidak bisa menambahkan abbr sekarang — akan aktif setelah login ke fish"

ok "Abbreviations selesai"

# ════════════════════════════════════════════════════════════
# SELESAI
# ════════════════════════════════════════════════════════════
echo ""
echo -e "${GREEN}${BOLD}"
cat << 'EOF'
╔══════════════════════════════════════════════════════════╗
║                   SETUP SELESAI!                        ║
╚══════════════════════════════════════════════════════════╝
EOF
echo -e "${RESET}"
echo -e " ${CYAN}Yang telah diinstal & dikonfigurasi:${RESET}"
echo -e "  ${GREEN}✓${RESET}  ${BOLD}fish${RESET}       — shell default"
echo -e "  ${GREEN}✓${RESET}  ${BOLD}starship${RESET}   — prompt dengan ikon"
echo -e "  ${GREEN}✓${RESET}  ${BOLD}fastfetch${RESET}  — info sistem dengan logo Arch"
echo -e "  ${GREEN}✓${RESET}  ${BOLD}lsd${RESET}        — ls dengan ikon file"
echo -e "  ${GREEN}✓${RESET}  ${BOLD}bat${RESET}        — cat dengan syntax highlight"
echo -e "  ${GREEN}✓${RESET}  ${BOLD}fzf${RESET}        — fuzzy finder"
echo -e "  ${GREEN}✓${RESET}  ${BOLD}zoxide${RESET}     — cd pintar"
echo -e "  ${GREEN}✓${RESET}  ${BOLD}btop${RESET}       — monitor sistem"
echo -e "  ${GREEN}✓${RESET}  ${BOLD}JetBrainsMono NF${RESET} — Nerd Font untuk ikon"
echo ""
echo -e " ${YELLOW}LANGKAH SELANJUTNYA:${RESET}"
echo -e "  1. ${BOLD}Ganti font terminal${RESET} ke ${CYAN}JetBrainsMono Nerd Font${RESET}"
echo -e "  2. ${BOLD}Logout & login ulang${RESET} agar fish aktif sebagai shell default"
echo -e "  3. Jalankan ${CYAN}fastfetch${RESET} untuk melihat logo Arch"
echo -e "  4. Jalankan ${CYAN}ll${RESET} untuk melihat ls dengan ikon"
echo ""
