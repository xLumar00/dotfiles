#!/bin/bash

# ====================================================================================================
# mode_work.sh
# Switch to workspace 10 and open Neovim.
# ====================================================================================================

# Notify and switch workspace.
notify-send "Announcement" "Work mode enabled."

hyprctl dispatch workspace 10
hyprctl dispatch exec "[workspace 10] kitty nvim"

echo "Success"


# ====================================================================================================
