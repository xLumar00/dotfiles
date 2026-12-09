hl.on("hyprland.start", function()
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("systemctl --user start hyprland-session.target")

	-- polkit agent: /usr/libexec/polkit-gnome-authentication-agent-1 is not installed.

	-- hl.exec_cmd("waybar")
	hl.exec_cmd("swaybg -i /home/arxibald_00/hyprland_assets/backgrounds/roof_60d.png -m fill")
	-- hl.exec_cmd("swaync")

	-- nm-applet is not installed; blueman-applet handles the tray.
	-- hl.exec_cmd("blueman-applet")
end)
