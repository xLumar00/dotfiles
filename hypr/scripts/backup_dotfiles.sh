#!/bin/bash

# ====================================================================================================
# backup_dotfiles.sh
# Copy selected dotfiles to local backup destinations and rsync them to Dalton.
# ====================================================================================================

# ====================================================================================================
# Sources
# ====================================================================================================

# Directories
KITTY="$HOME/.config/kitty"
WAYBAR="$HOME/.config/waybar"
WOFI="$HOME/.config/wofi"
CAVA="$HOME/.config/cava"
YAZI="$HOME/.config/yazi"
FASTFETCH="$HOME/.config/fastfetch"
HYPRLAND="$HOME/.config/hypr"
NVIM="$HOME/.config/nvim"
STARSHIP="$HOME/.config/starship"
NAVI="$HOME/.local/share/navi"
ADMIN="$HOME/.config/admin"
SCREENSHOTS="$HOME/desktop/screenshots"
GEMINI="$HOME/.gemini"
ALTON="$HOME/alton"
SWAYNC="$HOME/.config/swaync"
# Files
MIMEAPPS="$HOME/.config/mimeapps.list"
BASHRC="$HOME/.bashrc"
DNF="$HOME/.config/packages-dnf.txt"
REPOLIST="$HOME/.config/dnf-repos.txt"
FLATPAK="$HOME/.config/packages-ftp.txt"

# Variables for remote backup
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/admin/backup.env"
if [[ -f "$CONFIG_FILE" ]]; then
  source "$CONFIG_FILE"
else
  echo "Missing $CONFIG_FILE (define SERVER_IP, SERVER_USER, SERVER_DEST)." >&2
  exit 1
fi

GITHUB_SOURCES=("$KITTY" "$WAYBAR" "$WOFI" "$CAVA" "$YAZI" "$FASTFETCH" "$HYPRLAND" "$NVIM" "$STARSHIP" "$NAVI" "$SWAYNC" "$MIMEAPPS" "$DNF" "$REPOLIST" "$FLATPAK")
DALTON_SOURCES=("$KITTY" "$WAYBAR" "$WOFI" "$CAVA" "$YAZI" "$FASTFETCH" "$HYPRLAND" "$NVIM" "$STARSHIP" "$NAVI" "$ADMIN" "$SCREENSHOTS" "$GEMINI"
  "$ALTON" "$SWAYNC" "$MIMEAPPS" "$BASHRC" "$DNF" "$REPOLIST" "$FLATPAK")

# ====================================================================================================
# Destinations
# ====================================================================================================

# Local package data backup update
dnf repolist --enabled | awk 'NR>1 {print $1}' >"$REPOLIST"
dnf repoquery --userinstalled --qf "%{name}\n" | sort -u >"$DNF"
flatpak list --app --columns=application | sort -u >"$FLATPAK"

GITHUB_DEST="$HOME/git/xLumar/dotfiles"
mkdir -p "$GITHUB_DEST"

# ====================================================================================================
# Local copy + git
# ====================================================================================================

# Remove old copies and copy the current files.
rm -rf "$GITHUB_DEST"/*

for item in "${GITHUB_SOURCES[@]}"; do
  cp -r "$item" "$GITHUB_DEST"
done

cd "$GITHUB_DEST" || exit 1

# Restore tracked files that were deleted from the working tree.
git diff --name-only --diff-filter=D | xargs -r git restore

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
  echo "Waiting for tailscale restart..."
  sleep 5
fi

if ! ping -c 1 -W 2 "$SERVER_IP" >/dev/null 2>&1; then
  echo "Dalton no response. Exiting..."
  exit 1
fi

echo "Dalton connected. Initiating backup."

rsync -avP "${DALTON_SOURCES[@]}" "${SERVER_USER}@${SERVER_IP}:${SERVER_DEST}"

echo "Success."

# ====================================================================================================
