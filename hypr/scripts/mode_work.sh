#!/bin/bash

# ====================================================================================================
# mode_work.sh
# Switch to workspace 10 and open Neovim.
# ====================================================================================================

# Notify and switch workspace.
notify-send "Announcement" "Work mode enabled."

hyprctl dispatch 'hl.dsp.focus({ workspace = "10" })'
hyprctl dispatch 'hl.dsp.exec_cmd("kitty nvim", { workspace = "10" })'

echo "Success"


# ====================================================================================================
