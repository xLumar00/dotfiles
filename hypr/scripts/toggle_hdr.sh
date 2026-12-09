#!/usr/bin/env bash

# =====================================================================================================
# toggle_hdr.sh
# Toggle HDR auto mode on/off for Hyprland.
# =====================================================================================================

CURRENT=$(hyprctl getoption render:cm_auto_hdr | awk '/int:/ {print $2}')

if [ "$CURRENT" -eq 1 ]; then
  hyprctl eval "hl.config({ render = { cm_auto_hdr = false } })"
  notify-send "HDR Auto" "Vypnuté (SDR)" -u low
else
  hyprctl eval "hl.config({ render = { cm_auto_hdr = true } })"
  notify-send "HDR Auto" "Zapnuté (HDR)" -u normal
fi
