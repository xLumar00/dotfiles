#!/bin/bash

# ====================================================================================================
# cozy.sh
# Apply warm brightness and a color-temperature shader.
# Usage: cozy.sh <brightness 1-100> <warmth 0-100> | cozy.sh off
# ====================================================================================================


# ====================================================================================================
# Configuration
# ====================================================================================================

SCRIPT_DIR="$HOME/.config/hypr/scripts"
STATE="$HOME/.cache/cozy.state"
FOCUS_STATE="$HOME/.cache/focus.state"
SHADER="$HOME/.cache/cozy.glsl"
BLANK="$HOME/.cache/cozy_blank.glsl"
BL="$(brightnessctl --list | awk -F"'" '$4 == "backlight" { print $2; exit }')"
KBD="$(brightnessctl --list | awk -F"'" '/kbd_backlight/ { print $2; exit }')"

mkdir -p "$HOME/.cache" || exit 1


# ====================================================================================================
# Blank shader
# ====================================================================================================

cat >"$BLANK" <<'EOF'
#version 300 es
precision highp float;
in vec2 v_texcoord;
layout(location = 0) out vec4 fragColor;
uniform sampler2D tex;
void main() {
    fragColor = texture(tex, v_texcoord);
}
EOF


# ====================================================================================================
# Disable mode
# ====================================================================================================

if [ "$1" = "off" ]; then
  CURRENT="$(hyprctl getoption decoration:screen_shader -j | jq -r '.str')"
  if [ "$CURRENT" = "$SHADER" ]; then
    hyprctl eval "hl.config({ decoration = { screen_shader = \"$BLANK\" } })" >/dev/null
  fi
  if [ -f "$STATE" ]; then
    read -r OLD_BL OLD_KBD <"$STATE"
    [ -n "$BL" ] && brightnessctl -d "$BL" set "${OLD_BL}%"
    [ -n "$KBD" ] && brightnessctl -d "$KBD" set "$OLD_KBD"
    rm -f "$STATE"
    notify-send "Cozy mode" "Off"
  fi
  exit 0
fi


# ====================================================================================================
# Argument validation
# ====================================================================================================

BRIGHTNESS="${1:-40}"
WARMTH="${2:-60}"

if ! [[ "$BRIGHTNESS" =~ ^[0-9]+$ ]] || [ "$BRIGHTNESS" -lt 1 ] || [ "$BRIGHTNESS" -gt 100 ] ||
  ! [[ "$WARMTH" =~ ^[0-9]+$ ]] || [ "$WARMTH" -gt 100 ]; then
  echo "Usage: $0 <brightness 1-100> <warmth 0-100> | $0 off" >&2
  exit 2
fi

# Disable focus mode before enabling cozy mode.
if [ -f "$FOCUS_STATE" ]; then
  "$SCRIPT_DIR/focus.sh" off
fi


# ====================================================================================================
# Save current brightness
# ====================================================================================================

if [ ! -f "$STATE" ]; then
  OLD_BL=""
  OLD_KBD=""
  if [ -n "$BL" ]; then
    CUR="$(brightnessctl -d "$BL" get)"
    MAX="$(brightnessctl -d "$BL" max)"
    OLD_BL=$((CUR * 100 / MAX))
  fi
  [ -n "$KBD" ] && OLD_KBD="$(brightnessctl -d "$KBD" get)"
  printf '%s %s\n' "${OLD_BL:-100}" "${OLD_KBD:-0}" >"$STATE"
fi

[ -n "$BL" ] && brightnessctl -d "$BL" set "${BRIGHTNESS}%"
[ -n "$KBD" ] && brightnessctl -d "$KBD" set 1


# ====================================================================================================
# Apply effect
# ====================================================================================================

G="$(awk -v w="$WARMTH" 'BEGIN { printf "%.3f", 1 - 0.13 * w / 100 }')"
B="$(awk -v w="$WARMTH" 'BEGIN { printf "%.3f", 1 - 0.35 * w / 100 }')"

cat >"$SHADER" <<EOF
#version 300 es
precision highp float;
in vec2 v_texcoord;
layout(location = 0) out vec4 fragColor;
uniform sampler2D tex;
void main() {
    vec4 c = texture(tex, v_texcoord);
    c.rgb *= vec3(1.0, $G, $B);
    fragColor = c;
}
EOF

hyprctl eval "hl.config({ decoration = { screen_shader = \"$SHADER\" } })" >/dev/null
notify-send "Cozy mode" "Brightness ${BRIGHTNESS}%, warmth ${WARMTH}%"


# ====================================================================================================
