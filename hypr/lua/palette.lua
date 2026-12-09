local ok, colors = pcall(require, "lua.colors")

return {
    accent = (ok and type(colors) == "table" and colors.color11) or "rgb(D48259)",
}
