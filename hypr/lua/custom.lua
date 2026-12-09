hl.config({
	ecosystem = {
		enforce_permissions = true,
	},
	render = {
		direct_scanout = 0,
		--cm_enabled = false,
		cm_auto_hdr = false,
	},
})

hl.permission({
	binary = "/usr/(bin|local/bin)/grim",
	type = "screencopy",
	mode = "allow",
})

hl.permission({
	binary = "/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland",
	type = "screencopy",
	mode = "allow",
})

hl.permission({
	binary = "/usr/(bin|local/bin)/hyprpm",
	type = "plugin",
	mode = "allow",
})

hl.permission({
	binary = "/usr/(bin|local/bin)/wf-recorder",
	type = "screencopy",
	mode = "allow",
})
