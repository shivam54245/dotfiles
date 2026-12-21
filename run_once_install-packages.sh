#!/bin/bash
set -e

echo "==> Updating apt and installing core packages..."
sudo apt update
sudo apt install -y \
  hyprland waybar wofi kitty neovim lf swaync cava mpv \
  curl git unzip fontconfig yt-dlp ffmpeg \
  gcc g++ gdb python3 python3-pip

echo "==> Installing Zen Browser (tarball)..."
if [ ! -d "$HOME/.tarball-installations/zen" ]; then
  curl -fsSL https://github.com/zen-browser/updates-server/raw/refs/heads/main/install.sh | bash
else
  echo "Zen Browser already installed, skipping."
fi

echo "==> Ensuring wallpaper directory exists..."
mkdir -p "$HOME/Pictures/wallpapers/Final"

echo "==> Refreshing font cache..."
fc-cache -fv

echo "==> Applying Catppuccin Mocha Mauve cursor to GTK/dconf..."
if command -v gsettings >/dev/null 2>&1; then
  gsettings set org.gnome.desktop.interface cursor-theme 'catppuccin-mocha-mauve-cursors'
  gsettings set org.gnome.desktop.interface cursor-size 24
fi

echo ""
echo "Done! Next manual steps:"
echo "  1. Run 'source ~/.bashrc' (or open a new Kitty window)."
echo "  2. Open 'nvim' once so lazy.nvim installs your plugins from lazy-lock.json."
echo "  3. Log out and start Hyprland to load the cursor & env vars."tings set org.gnome.desktop.interface cursor-size 24
