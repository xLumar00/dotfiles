#!/bin/bash

notify-send "Announcement" "Work mode enabled."

hyprctl dispatch workspace 10
hyprctl dispatch exec "[workspace 10] kitty nvim"

echo "Success"
