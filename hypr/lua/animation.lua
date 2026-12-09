hl.config({
    animations = {
        enabled = true,
    },
})

hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("sharp", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "sharp" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "sharp" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, bezier = "sharp" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "sharp", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "sharp", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "sharp" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "sharp" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "sharp" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "sharp" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "sharp", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "sharp", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "sharp" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "sharp" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "sharp", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "sharp", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "sharp", style = "fade" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "sharp" })
