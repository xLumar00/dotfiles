local asus = "desc:ASUSTek COMPUTER INC ASUS MB166C R6LMTF110689"

for i = 1, 5 do
    hl.workspace_rule({
        workspace = tostring(i),
        monitor = "eDP-1",
        default = i == 1,
    })
end

for i = 6, 10 do
    hl.workspace_rule({
        workspace = tostring(i),
        monitor = asus,
        default = i == 6,
    })
end
