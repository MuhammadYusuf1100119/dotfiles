#!/usr/bin/env bash
# Symlink semua dotfiles ke lokasi aslinya
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

link() {
    mkdir -p "$(dirname "$2")"
    ln -sf "$1" "$2"
    echo "  linked: $2"
}

echo "[→] Memasang dotfiles..."

link "$DOTFILES/.config/fish/config.fish"               "$HOME/.config/fish/config.fish"
link "$DOTFILES/.config/fish/functions/clear.fish"      "$HOME/.config/fish/functions/clear.fish"
link "$DOTFILES/.config/fastfetch/config.jsonc"         "$HOME/.config/fastfetch/config.jsonc"
link "$DOTFILES/.config/lsd/config.yaml"                "$HOME/.config/lsd/config.yaml"
link "$DOTFILES/.config/starship.toml"                  "$HOME/.config/starship.toml"
link "$DOTFILES/.config/btop/btop.conf"                 "$HOME/.config/btop/btop.conf"
link "$DOTFILES/.config/btop/themes/catppuccin_mocha.theme" "$HOME/.config/btop/themes/catppuccin_mocha.theme"

echo "[✓] Selesai! Jalankan setup.sh untuk install semua paket."
