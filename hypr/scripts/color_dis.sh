#!/bin/bash

SOURCE="$HOME/.config/hypr/colors.conf"

#Simple destinations (CSS/CONF)
KITTY_DEST="$HOME/.config/kitty/colors.conf"
WAYBAR_DEST="$HOME/.config/waybar/colors.css"
WOFI_DEST="$HOME/.config/wofi/colors.css"
SWAYNC_DEST="$HOME/.config/swaync/colors.css"

#Base required destinations
STARSHIP_COLORS="$HOME/.config/starship/starship_colors.toml"
YAZI_COLORS="$HOME/.config/yazi/colors.toml"

STARSHIP_DEST="$HOME/.config/starship/starship.toml"
YAZI_DEST="$HOME/.config/yazi/theme.toml"

STARSHIP_BASE="$HOME/.config/starship/starship_base.toml"
YAZI_BASE="$HOME/.config/yazi/theme_base.toml"

# Príprava
echo "/*Script Generated */" >"$WAYBAR_DEST"
echo "/*Script Generated */" >"$WOFI_DEST"
echo "/*Script Generated */" >"$SWAYNC_DEST"
echo "#Script Generated" >"$KITTY_DEST"
echo "[Script Generated]" >"$STARSHIP_DEST"
echo "[Script Generated]" >"$YAZI_DEST"
>"$STARSHIP_COLORS"
>"$YAZI_COLORS"
####################################################################################################

# 1. WAYBAR (CSS)
sed -n 's/^\$\([^ ]*\) = rgb(\([^)]*\)).*/@define-color \1 #\2;/p' "$SOURCE" >>"$WAYBAR_DEST"
# RGBA
sed -n 's/^\$\([^ ]*\) = rgba(\([^)]*\)).*/@define-color \1 rgba(\2);/p' "$SOURCE" >>"$WAYBAR_DEST"
####################################################################################################

# 2. KITTY (Conf)
sed -n 's/^\$\([^ ]*\) = rgb(\([^)]*\)).*/\1 #\2/p' "$SOURCE" >>"$KITTY_DEST"
####################################################################################################

# 3. STARSHIP (TOML) - formát: meno = "#hex"
sed -n 's/^\$\([^ ]*\) = rgb(\([^)]*\)).*/\1 = "#\2"/p' "$SOURCE" >>"$STARSHIP_COLORS"
####################################################################################################

# 4. YAZI (TOML)
sed -n 's/^\$\([^ ]*\) = rgb(\([^)]*\)).*/\1 = "#\2"/p' "$SOURCE" >>"$YAZI_COLORS"
####################################################################################################

# 5. WOFI (CSS)
sed -n 's/^\$\([^ ]*\) = rgb(\([^)]*\)).*/@define-color \1 #\2;/p' "$SOURCE" >>"$WOFI_DEST"
# RGBA
sed -n 's/^\$\([^ ]*\) = rgba(\([^)]*\)).*/@define-color \1 rgba(\2);/p' "$SOURCE" >>"$WOFI_DEST"
####################################################################################################

# 6. SWAYNC (CSS)
sed -n 's/^\$\([^ ]*\) = rgb(\([^)]*\)).*/@define-color \1 #\2;/p' "$SOURCE" >>"$SWAYNC_DEST"
# RGBA
sed -n 's/^\$\([^ ]*\) = rgba(\([^)]*\)).*/@define-color \1 rgba(\2);/p' "$SOURCE" >>"$SWAYNC_DEST"
####################################################################################################

# Waybar Reload (in case of dependency stuck)
pkill -USR2 waybar

# Na záver spojíme statický config s vygenerovanými farbami
cat "$STARSHIP_BASE" "$STARSHIP_COLORS" >"$STARSHIP_DEST"
cat "$YAZI_BASE" "$YAZI_COLORS" >"$YAZI_DEST"
####################################################################################################

echo "Success."
