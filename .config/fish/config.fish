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
set -gx TERM_FONT "VictorMono Nerd Font Mono"
set -gx BAT_THEME "Catppuccin-mocha"
set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --follow --exclude .git"
set -gx FZF_DEFAULT_OPTS "--height 40% --layout=reverse --border --color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 --color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc --color=marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8"

# ── Alias ls → lsd ───────────────────────────────────────
alias ls    "lsd --icon always --color always --classify --group-dirs first"
alias l     "lsd --icon always --color always --classify --group-dirs first -l"
alias ll    "lsd --icon always --color always --classify --group-dirs first -la"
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
