#!/bin/bash

# ====================================================================================================
# backup_dotfiles.sh
# Copy selected dotfiles to local backup destinations and rsync them to Dalton.
# ====================================================================================================

# ====================================================================================================
# Sources
# ====================================================================================================

KITTY="$HOME/.config/kitty"
WAYBAR="$HOME/.config/waybar"
WOFI="$HOME/.config/wofi"
CAVA="$HOME/.config/cava"
YAZI="$HOME/.config/yazi"
FASTFETCH="$HOME/.config/fastfetch"
HYPRLAND="$HOME/.config/hypr"
NVIM="$HOME/.config/nvim"
STARSHIP="$HOME/.config/starship"
ASSETS="$HOME/hyprland_assets"

SOURCES=("$KITTY" "$WAYBAR" "$WOFI" "$CAVA" "$YAZI" "$FASTFETCH" "$HYPRLAND" "$NVIM" "$STARSHIP" "$ASSETS")

# ====================================================================================================
# Destinations
# ====================================================================================================

GIT_DEST="$HOME/git/xLumar/dotfiles"
mkdir -p "$GIT_DEST"

DALTON_DEST="$HOME/backup"
mkdir -p "$DALTON_DEST"

# Dalton Tailscale address.
SERVER_IP="100.104.216.91"

# ====================================================================================================
# Local copy + git
# ====================================================================================================

# Remove old copies and copy the current files.
rm -rf "$GIT_DEST"/*

for item in "${SOURCES[@]}"; do
  cp -r "$item" "$GIT_DEST"
  cp -a "$item" "$DALTON_DEST"
done

# Restore tracked files that were deleted from the working tree.
git diff --name-only --diff-filter=D | xargs -r git restore

cd "$GIT_DEST" || exit 1
git add .
git diff --staged | tee diff.txt | wl-copy

echo "Diff was saved to diff.txt and copied to clipboard."

# ====================================================================================================
# Remote backup
# ====================================================================================================

if ! ping -c 1 -W 2 "$SERVER_IP" >/dev/null 2>&1; then
  echo "Dalton does not respond to ping. Restarting tailscale."
  sudo systemctl restart tailscaled
  sudo tailscale up
fi

echo "Waiting for tailscale restart..."
sleep 5

if ! ping -c 1 -W 2 "$SERVER_IP" >/dev/null 2>&1; then
  echo "Dalton no response. Exiting..."
  exit 1
fi

echo "Dalton connected. Initiating backup."
rsync -avP ~/backup/ arxibald_00@100.104.216.91:/mnt/storage/preston/

echo "Success."

# ====================================================================================================
