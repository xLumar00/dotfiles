local palette = require("lua.palette")

hl.config({
    general = {
        gaps_in = 7,
        gaps_out = 12,
        border_size = 1,
        col = {
            inactive_border = palette.accent,
            active_border = palette.accent,
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },
    dwindle = {
        preserve_split = true,
        force_split = 2,
    },
    master = {
        new_status = "master",
    },
    xwayland = {
        force_zero_scaling = true,
    },
})
