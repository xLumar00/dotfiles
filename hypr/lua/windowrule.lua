hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

hl.layer_rule({
    name = "swaync-control-center-blur",
    match = { namespace = "^(swaync-control-center)$" },
    blur = true,
})

hl.layer_rule({
    name = "swaync-notification-window-blur",
    match = { namespace = "^(swaync-notification-window)$" },
    blur = true,
})

hl.layer_rule({
    name = "swaync-control-center-alpha",
    match = { namespace = "^(swaync-control-center)$" },
    ignore_alpha = 0.1,
})

hl.layer_rule({
    name = "swaync-notification-window-alpha",
    match = { namespace = "^(swaync-notification-window)$" },
    ignore_alpha = 0.1,
})
