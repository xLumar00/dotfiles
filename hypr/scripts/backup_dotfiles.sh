#!/bin/bash

#SOUCES
KITTY="$HOME/.config/kitty"
WAYBAR="$HOME/.config/waybar"
WOFI="$HOME/.config/wofi"
CAVA="$HOME/.config/cava"
YAZI="$HOME/.config/yazi"
FASTFETCH="$HOME/.config/fastfetch"
HYPRLAND="$HOME/.config/hypr"
NVIM="$HOME/.config/nvim"
STARSHIP="$HOME/.config/starship"
ASSETS="$HOME/HyprlandAssets"

SOURCES=("$KITTY" "$WAYBAR" "$WOFI" "$CAVA" "$YAZI" "$FASTFETCH" "$HYPRLAND" "$NVIM" "$STARSHIP" "$ASSETS")

#DESTINATION
GIT_DEST="$HOME/git/dotfiles"
mkdir -p "$GIT_DEST"

DALTON_DEST="$HOME/backup"
mkdir -p "$DALTON_DEST"

#REMOVE OLD AND COPY NEW
rm -rf "$GIT_DEST"/*
#rm -rf "$DALTON_DEST"/*

for item in "${SOURCES[@]}"; do
  cp -r "$item" "$GIT_DEST"
  cp -a "$item" "$DALTON_DEST"
done

#BACKUP TO DALTON
# rsync -avP ~/backup/ arxibald_00@100.104.216.91:/mnt/backup/preston/

echo "Success."
