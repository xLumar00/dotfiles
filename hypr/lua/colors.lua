-- ====================================================================================================
-- colors.lua
-- Single source of truth for the color palette; color_dis.sh generates downstream files.
-- ====================================================================================================


-- ====================================================================================================
-- Colors (monochrome grayscale palette with red/orange accents)
-- color_dis.sh reads this file and generates kitty, waybar, wofi, swaync,
-- starship, yazi, GTK, Hyprlock, Cava, and Fastfetch color files.
-- Edit this file, not the generated ones.
-- ====================================================================================================

return {
    -- Base colors
    background = "rgb(121212)",           -- Near-black graphite background
    foreground = "rgb(EDEDED)",           -- Bright white for maximum readability
    selection_background = "rgb(3D241A)", -- Dark brown selection background
    selection_foreground = "rgb(FFFFFF)", -- Pure white selection text
    semi_transparent = "rgba(18, 18, 18, 0.50)",

    -- Surface colors for GTK and other layered UI surfaces
    surface = "rgb(1C1C1C)",              -- Elevated surface background
    surface_alt = "rgb(242424)",          -- Cards, dialogs, and popovers

    -- Kitty and cursor colors
    cursor = "rgb(FF2A2A)",               -- Red cursor accent
    cursor_text_color = "rgb(121212)",    -- Dark text inside the cursor
    url_color = "rgb(D4D4D4)",            -- Light gray for links

    -- ANSI 16-color terminal palette
    -- 0/8: Background and muted gray (comments, .bak files)
    color0 = "rgb(121212)",               -- Background
    color8 = "rgb(5E5E5E)",               -- Readable steel gray (comments)

    -- 1/9: Red accent pair
    color1 = "rgb(CC241D)",               -- Dark red
    color9 = "rgb(FF3333)",               -- Bright red

    -- 2/10: Neutral gray pair
    color2 = "rgb(8A8A8A)",               -- Medium gray
    color10 = "rgb(C8C8C8)",              -- Light ash gray

    -- 3/11: Orange accent pair
    color3 = "rgb(B86B43)",               -- Muted orange
    color11 = "rgb(D48259)",              -- Bright orange

    -- 4/12: Graphite gray pair (directories)
    color4 = "rgb(6E6E6E)",               -- Dark graphite
    color12 = "rgb(A8A8A8)",              -- Light graphite

    -- 5/13: Neutral gray pair
    color5 = "rgb(828282)",               -- Neutral gray
    color13 = "rgb(BFBFBF)",              -- Aluminum gray

    -- 6/14: Metallic gray pair
    color6 = "rgb(949494)",               -- Metallic gray
    color14 = "rgb(E0E0E0)",              -- Platinum

    -- 7/15: White pair (body text and highlights)
    color7 = "rgb(D4D4D4)",               -- Light gray text
    color15 = "rgb(FFFFFF)",              -- Pure bright white
}


-- ====================================================================================================
