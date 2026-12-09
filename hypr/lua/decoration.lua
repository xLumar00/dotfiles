hl.config({
    decoration = {
        rounding = 0,
        rounding_power = 1, -- 0.57 requires at least 1; rounding is disabled above.
        active_opacity = 1,
        inactive_opacity = 0.8,
        fullscreen_opacity = 1,
        shadow = {
            enabled = false,
        },
        blur = {
            enabled = true,
            size = 8,
            passes = 2,
            new_optimizations = true,
            vibrancy = 0.0,
            brightness = 0.6,
        },
    },
})
