#!/bin/bash

# ====================================================================================================
# focus.sh
# Apply a grayscale palette or a configurable desaturation shader.
# Usage: focus.sh [on [0-100]|off]
# ====================================================================================================


# ====================================================================================================
# Configuration
# ====================================================================================================

SCRIPT_DIR="$HOME/.config/hypr/scripts"
SOURCE="$HOME/.config/hypr/lua/colors.lua"
GRAY="$HOME/.cache/focus_colors.lua"
SHADER="$HOME/.cache/focus.glsl"
BLANK="$HOME/.cache/focus_blank.glsl"
STATE="$HOME/.cache/focus.state"
COZY_STATE="$HOME/.cache/cozy.state"
MODE="${1:-on}"
SATURATION="${2:-}"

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

if [ "$MODE" = "off" ]; then
  "$SCRIPT_DIR/color_dis.sh" || exit 1
  CURRENT="$(hyprctl getoption decoration:screen_shader -j | jq -r '.str')"
  if [ "$CURRENT" = "$SHADER" ]; then
    hyprctl eval "hl.config({ decoration = { screen_shader = \"$BLANK\" } })" >/dev/null
  fi
  rm -f "$STATE"
  notify-send "Focus mode" "Off"
  exit 0
fi


# ====================================================================================================
# Argument validation
# ====================================================================================================

if [ "$MODE" != "on" ]; then
  echo "Usage: $0 [on [0-100]|off]" >&2
  exit 2
fi

if [ -n "$SATURATION" ]; then
  if ! [[ "$SATURATION" =~ ^[0-9]+$ ]] || [ "$SATURATION" -gt 100 ]; then
    echo "Usage: $0 [on [0-100]|off]" >&2
    exit 2
  fi
fi

# Disable cozy mode before enabling focus mode.
if [ -f "$COZY_STATE" ]; then
  "$SCRIPT_DIR/cozy.sh" off
fi


# ====================================================================================================
# Grayscale conversion
# ====================================================================================================

awk '
/^[[:space:]]*[A-Za-z0-9_]+[[:space:]]*=[[:space:]]*["\047]rgb\([0-9A-Fa-f]{6}\)["\047]/ {
  match($0, /[A-Za-z0-9_]+/)
  name = substr($0, RSTART, RLENGTH)
  hex = substr($0, index($0, "rgb(") + 4, 6)
  r = strtonum("0x" substr(hex, 1, 2))
  g = strtonum("0x" substr(hex, 3, 2))
  b = strtonum("0x" substr(hex, 5, 2))
  gray = int(0.2126 * r + 0.7152 * g + 0.0722 * b + 0.5)
  printf "    %s = \"rgb(%02X%02X%02X)\",\n", name, gray, gray, gray
  next
}
/^[[:space:]]*[A-Za-z0-9_]+[[:space:]]*=[[:space:]]*["\047]rgba\(/ {
  match($0, /[A-Za-z0-9_]+/)
  name = substr($0, RSTART, RLENGTH)
  values = $0
  sub(/^.*rgba\(/, "", values)
  sub(/\).*$/, "", values)
  split(values, part, ",")
  r = part[1] + 0
  g = part[2] + 0
  b = part[3] + 0
  alpha = part[4]
  gsub(/^[ \t]+|[ \t]+$/, "", alpha)
  gray = int(0.2126 * r + 0.7152 * g + 0.0722 * b + 0.5)
  printf "    %s = \"rgba(%d, %d, %d, %s)\",\n", name, gray, gray, gray, alpha
  next
}
{ print }
' "$SOURCE" >"$GRAY" || exit 1

# Generate application color files from the grayscale palette.
"$SCRIPT_DIR/color_dis.sh" "$GRAY" || exit 1

# Clear any active shader before applying the new one.
hyprctl eval "hl.config({ decoration = { screen_shader = \"$BLANK\" } })" >/dev/null


# ====================================================================================================
# Apply effect
# ====================================================================================================

if [ -n "$SATURATION" ]; then
  MIX="$(awk -v s="$SATURATION" 'BEGIN { printf "%.3f", s / 100 }')"
  cat >"$SHADER" <<EOF
#version 300 es
precision highp float;
in vec2 v_texcoord;
layout(location = 0) out vec4 fragColor;
uniform sampler2D tex;
void main() {
    vec4 c = texture(tex, v_texcoord);
    float gray = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
    c.rgb = mix(c.rgb, vec3(gray), $MIX);
    fragColor = c;
}
EOF
  hyprctl eval "hl.config({ decoration = { screen_shader = \"$SHADER\" } })" >/dev/null
  printf 'filter %s\n' "$SATURATION" >"$STATE"
  notify-send "Focus mode" "Grayscale palette, ${SATURATION}% desaturation"
else
  echo palette >"$STATE"
  notify-send "Focus mode" "Grayscale palette"
fi


# ====================================================================================================
