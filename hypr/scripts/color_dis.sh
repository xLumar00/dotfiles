#!/bin/bash

# ====================================================================================================
# color_dis.sh
# Generate application color files from hypr/lua/colors.lua.
# ====================================================================================================

# ====================================================================================================
# Configuration
# ====================================================================================================

set -euo pipefail

SOURCE="${1:-$HOME/.config/hypr/lua/colors.lua}"

[ -r "$SOURCE" ] || {
  echo "Source not found: $SOURCE" >&2
  exit 1
}

CONFIG_DIR="$HOME/.config"

KITTY_DEST="$CONFIG_DIR/kitty/colors.conf"
WAYBAR_DEST="$CONFIG_DIR/waybar/colors.css"
SWAYNC_DEST="$CONFIG_DIR/swaync/colors.css"
GTK3_COLORS="$CONFIG_DIR/gtk-3.0/colors.css"
GTK4_COLORS="$CONFIG_DIR/gtk-4.0/colors.css"
WOFI_COLORS="$CONFIG_DIR/wofi/colors"
HYPRLOCK_COLORS="$CONFIG_DIR/hypr/hyprlock-colors.conf"

STARSHIP_COLORS="$CONFIG_DIR/starship/starship_colors.toml"
STARSHIP_DEST="$CONFIG_DIR/starship/starship.toml"
STARSHIP_BASE="$CONFIG_DIR/starship/starship_base.toml"

YAZI_COLORS="$CONFIG_DIR/yazi/colors.toml"
YAZI_DEST="$CONFIG_DIR/yazi/theme.toml"
YAZI_BASE="$CONFIG_DIR/yazi/theme_base.toml"

CAVA_DEST="$CONFIG_DIR/cava/config"
CAVA_BASE="$CONFIG_DIR/cava/config_base"

FASTFETCH_DEST="$CONFIG_DIR/fastfetch/config.jsonc"
FASTFETCH_BASE="$CONFIG_DIR/fastfetch/config_base.jsonc"

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/color_dis.XXXXXX")"
TMP_FILES=()
DEST_FILES=()
STAGE_TMP=""
STAGE_DEST=""

cleanup() {
  local file
  for file in "${TMP_FILES[@]:-}"; do
    [ -n "$file" ] && rm -f "$file"
  done
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

die() {
  echo "color_dis: $*" >&2
  exit 1
}

stage_begin() {
  STAGE_DEST="$1"
  mkdir -p "$(dirname "$STAGE_DEST")"
  STAGE_TMP="$(mktemp "${STAGE_DEST}.tmp.XXXXXX")"
  TMP_FILES+=("$STAGE_TMP")
  DEST_FILES+=("$STAGE_DEST")
}

commit_files() {
  local i
  for i in "${!TMP_FILES[@]}"; do
    chmod 0644 "${TMP_FILES[$i]}"
    mv -f "${TMP_FILES[$i]}" "${DEST_FILES[$i]}"
  done
  TMP_FILES=()
  DEST_FILES=()
}

# ====================================================================================================
# Parse palette
# ====================================================================================================

declare -A RGB=()
declare -A RGBA=()
ORDER=()

RE_HEX='^[[:space:]]*([A-Za-z0-9_]+)[[:space:]]*=[[:space:]]*["'\'']rgb\(([0-9A-Fa-f]{6})\)["'\'']'
RE_DEC='^[[:space:]]*([A-Za-z0-9_]+)[[:space:]]*=[[:space:]]*["'\'']rgb\(([0-9]+),[[:space:]]*([0-9]+),[[:space:]]*([0-9]+)\)["'\'']'
RE_RGBA='^[[:space:]]*([A-Za-z0-9_]+)[[:space:]]*=[[:space:]]*["'\'']rgba\(([0-9]+),[[:space:]]*([0-9]+),[[:space:]]*([0-9]+),[[:space:]]*([0-9.]+)\)["'\'']'

while IFS= read -r line || [ -n "$line" ]; do
  if [[ "$line" =~ $RE_HEX ]]; then
    name="${BASH_REMATCH[1]}"
    RGB["$name"]="${BASH_REMATCH[2]^^}"
    ORDER+=("$name")
  elif [[ "$line" =~ $RE_DEC ]]; then
    name="${BASH_REMATCH[1]}"
    printf -v value '%02X%02X%02X' "${BASH_REMATCH[2]}" "${BASH_REMATCH[3]}" "${BASH_REMATCH[4]}"
    RGB["$name"]="$value"
    ORDER+=("$name")
  elif [[ "$line" =~ $RE_RGBA ]]; then
    name="${BASH_REMATCH[1]}"
    RGBA["$name"]="${BASH_REMATCH[2]}, ${BASH_REMATCH[3]}, ${BASH_REMATCH[4]}, ${BASH_REMATCH[5]}"
    ORDER+=("$name")
  fi
done <"$SOURCE"

[ ${#ORDER[@]} -gt 0 ] || die "no colors parsed from $SOURCE"

for key in background foreground selection_background selection_foreground cursor cursor_text_color url_color surface surface_alt; do
  [ -n "${RGB[$key]:-}" ] || die "missing rgb token: $key"
done

for i in {0..15}; do
  [ -n "${RGB[color$i]:-}" ] || die "missing rgb token: color$i"
done

[ -n "${RGBA[semi_transparent]:-}" ] || die "missing rgba token: semi_transparent"

PALETTE_KEYS=(background foreground selection_background selection_foreground cursor cursor_text_color url_color)
for i in {0..15}; do
  PALETTE_KEYS+=("color$i")
done

# ====================================================================================================
# Helpers
# ====================================================================================================

print_css_header() {
  printf '/* ==================================================================================================== */\n'
  printf '/* %s */\n' "$1"
  printf '/* %s */\n' "$2"
  printf '/* ==================================================================================================== */\n\n\n'
}

print_hash_header() {
  printf '# ====================================================================================================\n'
  printf '# %s\n' "$1"
  printf '# %s\n' "$2"
  printf '# ====================================================================================================\n\n\n'
}

css_value() {
  local key="$1"
  if [ -n "${RGB[$key]:-}" ]; then
    printf '#%s' "${RGB[$key]}"
  elif [ -n "${RGBA[$key]:-}" ]; then
    printf 'rgba(%s)' "${RGBA[$key]}"
  else
    die "missing color: $key"
  fi
}

define_color() {
  printf '@define-color %s %s;\n' "$1" "$(css_value "$2")"
}

root_var() {
  printf '  --%s: %s;\n' "${1//_/-}" "$(css_value "$2")"
}

gtk_palette_pairs() {
  cat <<'EOF'
accent_color color9
accent_bg_color color1
accent_fg_color color15
destructive_color color9
destructive_bg_color color1
destructive_fg_color color15
success_color color11
success_bg_color color11
success_fg_color color0
warning_color color3
warning_bg_color color3
warning_fg_color color0
error_color color9
error_bg_color color1
error_fg_color color15
window_bg_color background
window_fg_color foreground
view_bg_color surface
view_fg_color color7
headerbar_bg_color surface_alt
headerbar_fg_color foreground
headerbar_border_color color9
headerbar_backdrop_color background
card_bg_color surface_alt
card_fg_color foreground
dialog_bg_color surface_alt
dialog_fg_color foreground
popover_bg_color surface_alt
popover_fg_color foreground
sidebar_bg_color surface_alt
sidebar_fg_color foreground
sidebar_backdrop_color background
thumbnail_bg_color surface
thumbnail_fg_color foreground
active_toggle_bg_color color1
active_toggle_fg_color color15
EOF
}

gtk_static_pairs() {
  cat <<'EOF'
headerbar_shade_color rgba(0,0,0,0.5)
card_shade_color rgba(0,0,0,0.5)
sidebar_shade_color rgba(0,0,0,0.5)
shade_color rgba(0,0,0,0.5)
scrollbar_outline_color rgba(0,0,0,0.5)
EOF
}

emit_css_palette() {
  local name
  for name in "${ORDER[@]}"; do
    if [ -n "${RGB[$name]:-}" ]; then
      printf '@define-color %s #%s;\n' "$name" "${RGB[$name]}"
    elif [ -n "${RGBA[$name]:-}" ]; then
      printf '@define-color %s rgba(%s);\n' "$name" "${RGBA[$name]}"
    fi
  done
}

emit_kitty() {
  local name
  for name in "${PALETTE_KEYS[@]}"; do
    printf '%s #%s\n' "$name" "${RGB[$name]}"
  done
}

emit_toml() {
  local name
  for name in "${PALETTE_KEYS[@]}"; do
    printf '%s = "#%s"\n' "$name" "${RGB[$name]}"
  done
}

emit_wofi() {
  local i
  for i in {0..15}; do
    printf '#%s\n' "${RGB[color$i]}"
  done
}

emit_gtk_defines() {
  local name key value
  while read -r name key; do
    [ -n "$name" ] || continue
    define_color "$name" "$key"
  done < <(gtk_palette_pairs)
  while read -r name value; do
    [ -n "$name" ] || continue
    printf '@define-color %s %s;\n' "$name" "$value"
  done < <(gtk_static_pairs)
}

emit_gtk_root() {
  local name key value
  while read -r name key; do
    [ -n "$name" ] || continue
    root_var "$name" "$key"
  done < <(gtk_palette_pairs)
  while read -r name value; do
    [ -n "$name" ] || continue
    printf '  --%s: %s;\n' "${name//_/-}" "$value"
  done < <(gtk_static_pairs)
}

emit_hyprlock() {
  printf '$hl_background = rgb(%s)\n' "${RGB[background]}"
  printf '$hl_foreground = rgb(%s)\n' "${RGB[foreground]}"
  printf '$hl_surface = rgb(%s)\n' "${RGB[surface]}"
  printf '$hl_semi_transparent = rgba(%s)\n' "${RGBA[semi_transparent]}"
  printf '$hl_accent = rgb(%s)\n' "${RGB[color9]}"
  printf '$hl_accent_dark = rgb(%s)\n' "${RGB[color1]}"
  printf '$hl_secondary = rgb(%s)\n' "${RGB[color11]}"
  printf '$hl_muted = rgb(%s)\n' "${RGB[color7]}"
  printf '$hl_error = rgb(%s)\n' "${RGB[color9]}"
}

emit_cava() {
  printf '\n[color]\n\n'
  printf "background = '#%s'\n" "${RGB[background]}"
  printf "foreground = '#%s'\n" "${RGB[color11]}"
  printf 'gradient = 1\n'
  printf 'gradient_count = 3\n'
  printf "gradient_color_1 = '#%s'\n" "${RGB[background]}"
  printf "gradient_color_2 = '#%s'\n" "${RGB[color3]}"
  printf "gradient_color_3 = '#%s'\n" "${RGB[color3]}"
}

emit_fastfetch() {
  sed \
    -e "s/@COLOR9@/#${RGB[color9]}/g" \
    -e "s/@COLOR15@/#${RGB[color15]}/g" \
    "$FASTFETCH_BASE"
}

# ====================================================================================================
# Generate files
# ====================================================================================================

stage_begin "$WAYBAR_DEST"
{
  print_css_header "colors.css" "Waybar palette generated by color_dis.sh."
  emit_css_palette
} >"$STAGE_TMP"

stage_begin "$SWAYNC_DEST"
{
  print_css_header "colors.css" "SwayNC palette generated by color_dis.sh."
  emit_css_palette
} >"$STAGE_TMP"

stage_begin "$GTK3_COLORS"
{
  print_css_header "colors.css" "GTK 3 semantic and surface colors generated by color_dis.sh."
  emit_gtk_defines
} >"$STAGE_TMP"

stage_begin "$GTK4_COLORS"
{
  print_css_header "colors.css" "GTK 4 and libadwaita colors generated by color_dis.sh."
  emit_gtk_defines
  printf '\n\n:root {\n'
  emit_gtk_root
  printf '}\n'
} >"$STAGE_TMP"

stage_begin "$KITTY_DEST"
{
  print_hash_header "colors.conf" "Kitty palette generated by color_dis.sh."
  emit_kitty
} >"$STAGE_TMP"

stage_begin "$WOFI_COLORS"
emit_wofi >"$STAGE_TMP"

STARSHIP_TMP="$(mktemp "$TMP_DIR/starship_colors.XXXXXX")"
{
  print_hash_header "starship_colors.toml" "Starship palette generated by color_dis.sh."
  emit_toml
} >"$STARSHIP_TMP"

stage_begin "$STARSHIP_COLORS"
cat "$STARSHIP_TMP" >"$STAGE_TMP"

stage_begin "$STARSHIP_DEST"
cat "$STARSHIP_BASE" "$STARSHIP_TMP" >"$STAGE_TMP"

YAZI_TMP="$(mktemp "$TMP_DIR/yazi_colors.XXXXXX")"
{
  print_hash_header "colors.toml" "Yazi palette generated by color_dis.sh."
  emit_toml
} >"$YAZI_TMP"

stage_begin "$YAZI_COLORS"
cat "$YAZI_TMP" >"$STAGE_TMP"

stage_begin "$YAZI_DEST"
cat "$YAZI_BASE" "$YAZI_TMP" >"$STAGE_TMP"

stage_begin "$HYPRLOCK_COLORS"
{
  print_hash_header "hyprlock-colors.conf" "Hyprlock palette generated by color_dis.sh."
  emit_hyprlock
} >"$STAGE_TMP"

[ -r "$CAVA_BASE" ] || die "missing Cava base: $CAVA_BASE"
stage_begin "$CAVA_DEST"
{
  cat "$CAVA_BASE"
  emit_cava
} >"$STAGE_TMP"

[ -r "$FASTFETCH_BASE" ] || die "missing Fastfetch base: $FASTFETCH_BASE"
stage_begin "$FASTFETCH_DEST"
emit_fastfetch >"$STAGE_TMP"

# ====================================================================================================
# Commit and reload
# ====================================================================================================

commit_files

if command -v hyprctl >/dev/null 2>&1; then
  hyprctl eval "hl.config({ general = { col = { active_border = \"rgb(${RGB[color11]})\", inactive_border = \"rgb(${RGB[color11]})\" } } })" >/dev/null 2>&1 || true
fi

if pgrep -x waybar >/dev/null 2>&1; then
  pkill -USR2 -x waybar || true
fi

if pgrep -x swaync >/dev/null 2>&1 && command -v swaync-client >/dev/null 2>&1; then
  swaync-client --reload-css --skip-wait >/dev/null 2>&1 || true
fi

if pgrep -x cava >/dev/null 2>&1; then
  pkill -USR1 -x cava || true
fi

echo "Success."

# ====================================================================================================
