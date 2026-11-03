#!/bin/bash

# ====================================================================================================
# screenshot.sh
# Capture a region, window, monitor, or full screen and copy it to the clipboard.
# Usage: screenshot.sh [region|window|monitor|full]
# ====================================================================================================

# Output directory and capture mode.
OUTPUT_DIR="${SCREENSHOT_DIR:-$HOME/desktop/screenshots}"
MODE="${1:-region}"

mkdir -p "$OUTPUT_DIR" || exit 1

# Create a temporary file and ensure it is removed on exit.
FILE="$OUTPUT_DIR/screenshot_${MODE}_$(date +'%Y-%m-%d_%H-%M-%S').png"
TMP="$(mktemp --suffix=.png)" || exit 1
trap 'rm -f "$TMP"' EXIT

# Capture the requested area.
case "$MODE" in
  region)
    GEOM="$(slurp)" || { notify-send "Screenshot" "Cancelled."; exit 0; }
    grim -g "$GEOM" - >"$TMP"
    ;;
  window)
    GEOM="$(hyprctl activewindow -j | jq -r 'if .address == null or .address == "0x0" then empty else "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])" end')"
    [ -n "$GEOM" ] || { notify-send "Screenshot" "No active window."; exit 1; }
    grim -g "$GEOM" - >"$TMP"
    ;;
  monitor)
    MON="$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')"
    [ -n "$MON" ] || { notify-send "Screenshot" "No focused monitor."; exit 1; }
    grim -o "$MON" - >"$TMP"
    ;;
  full)
    grim - >"$TMP"
    ;;
  *)
    echo "Usage: $0 [region|window|monitor|full]" >&2
    exit 2
    ;;
esac

# Validate, save, copy, and notify.
if [ ! -s "$TMP" ]; then
  notify-send "Screenshot" "Capture failed."
  exit 1
fi

mv "$TMP" "$FILE"
wl-copy <"$FILE"
notify-send -i "$FILE" "Screenshot saved" "$(basename "$FILE")"
echo "Saved: $FILE"


# ====================================================================================================
