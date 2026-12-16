-- Every kit uses a floor pivot. +Z is the front of a facade.
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local G = {}
G.__index = G
local colors = {
    ink = "15111F",
    plum = "251A38",
    violet = "A855F7",
    pink = "E040FB",
    lime = "9DFF00",
    gold = "FFC83D",
    blue = "38BDF8",
    white = "FFF8ED",
    coral = "FF457E",
    mint = "42EABA",
    steel = "686284",
    silver = "ADA6CD",
    glass = "7EB7F9",
    black = "110F20",
    panel = "403455",
    stone = "9087A4",
    road = "39374E",
    edge = "CEC5D9",
    wood = "AA6D52",
    oak = "E4A36B",
    lawn = "51A95B",
    leaf = "259257",
    sun = "FFAB68",
    warm = "FFE79E",
    brass = "C78028",
    green = "79D443",
    spruce = "126B54",
    velvet = "7346A8",
    denim = "423A77",
    ivory = "F5EDE3",
    beige = "D4BBA3",
    sage = "A8C39C",
    rose = "ECA295",
    natural = "A77D56",
    limestone = "C5BEB4",
    champagne = "C9A66B",
    graphite = "353330",
    smoke = "B5C9CA",
    amber = "FFDCAD",
    lilac = "DCADFF",
}
for k, v in pairs(colors) do
    colors[k] = Color3.fromHex(v)
end
G.colors = colors

function G.new(parent, name, pivot)
    local model = Instance.new("Model")
    model.Name = name
    model.WorldPivot = pivot
    model.Parent = parent
    return setmetatable({ model = model, cf = pivot }, G)
end

function G:at(x, y, z, yaw)
    return setmetatable({ model = self.model, cf = self.cf * CF(x, y, z) * A(0, math.rad(yaw or 0), 0) }, G)
end

function G:box(name, x, y, z, w, h, d, c, mat, solid, rot, kind)
    local p = Instance.new(kind or "Part")
    p.Name = name
    p.Anchored = true
    p.CanCollide = solid == true
    p.CanTouch = false
    p.CanQuery = solid == true
    p.Size = V(w, h, d)
    p.CFrame = self.cf * CF(x, y, z) * (rot or CF())
    p.Color = colors[c] or c
    p.Material = mat or M.SmoothPlastic
    p.CastShadow = mat ~= M.Neon and (w * h * d > 1)
    if mat == M.Glass then
        p.Transparency = 0.46
    end
    p.Parent = self.model
    return p
end

function G:disc(name, x, y, z, r, depth, c, mat, axis, solid)
    local rot = if axis == "z" then A(0, math.pi / 2, 0) elseif axis == "x" then CF() else A(0, 0, math.pi / 2)
    local p = self:box(name, x, y, z, depth, 2 * r, 2 * r, c, mat, solid, rot)
    p.Shape = Enum.PartType.Cylinder
    return p
end

function G:orb(x, y, z, w, h, d, c, mat)
    local p = self:box("Gem", x, y, z, w, h, d, c, mat)
    p.Shape = Enum.PartType.Ball
    return p
end

function G:beam(a, b, width, c, mat, depth)
    local center = (a + b) * 0.5
    local p = self:box("Rail", 0, 0, 0, width, depth or width, (b - a).Magnitude, c, mat)
    p.CFrame = self.cf * CFrame.lookAt(
        center,
        b,
        if math.abs((b - a).Unit.Y) > 0.99 then V(1, 0, 0) else V(0, 1, 0)
    )
    return p
end

function G:sign(txt, x, y, z, w, h, fg, bg)
    local p = self:box("Sign", x, y, z, w, h, 0.22, bg or "ink")
    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Back
    gui.CanvasSize = Vector2.new(900, math.max(60, math.floor(900 * h / w)))
    gui.LightInfluence = 0
    gui.MaxDistance = 420
    gui.Parent = p
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(0.94, 0.89)
    label.Position = UDim2.fromScale(0.03, 0.045)
    label.BackgroundTransparency = 1
    label.TextScaled = true
    label.FontFace = Font.fromEnum(Enum.Font.GothamBlack)
    label.TextColor3 = colors[fg or "white"]
    label.Text = txt
    label.Parent = gui
    return label, p
end

function G:crown(x, y, z, s, c)
    local points = { { -3, 0 }, { -4, 4 }, { -1.6, 2.4 }, { 0, 5.6 }, { 1.6, 2.4 }, { 4, 4 }, { 3, 0 }, { -3, 0 } }
    local prev
    for _, q in ipairs(points) do
        local v = V(x + q[1] * s, y + q[2] * s, z)
        if prev then
            self:beam(prev, v, 0.28 * s, c, M.Neon)
        end
        prev = v
    end
    self:box("Base", x, y - 0.7 * s, z, 6 * s, 0.32 * s, 0.32 * s, c, M.Neon)
end

function G:plant(x, y, z, s)
    local g = self:at(x, y, z)
    g:disc("Pot", 0, s, 0, 1.22 * s, 2 * s, "white", M.Marble)
    g:disc("Lip", 0, 2 * s, 0, 1.37 * s, 0.22 * s, "brass", M.Metal)
    for i = 1, 6 do
        g:at(0, 0, 0, i * 60):box(
            "Leaf",
            0,
            3 * s,
            0.72 * s,
            s,
            (3 + i % 2) * s,
            0.48 * s,
            i % 2 == 0 and "leaf" or "green",
            M.SmoothPlastic,
            false,
            A(0.45 + i % 2 * 0.42, 0, 0),
            "WedgePart"
        )
    end
end

function G:speaker(x, y, z, s)
    local g = self:at(x, y, z)
    g:box("Cabinet", 0, 3 * s, 0, 3.8 * s, 6 * s, 3.1 * s, "ink", M.Metal, true)
    g:box("Baffle", 0, 3 * s, 1.54 * s, 3.44 * s, 5.62 * s, 0.18 * s, "panel")
    for i, r in ipairs({ 1.45, 0.77 }) do
        local cy = (i == 1 and 2 or 4.65) * s
        g:disc("Rim", 0, cy, 1.7 * s, r * s, 0.25 * s, "black", M.Metal, "z")
        g:disc("Cone", 0, cy, 1.85 * s, r * 0.78 * s, 0.16 * s, i == 1 and "gold" or "steel", M.Metal, "z")
        g:disc("Cap", 0, cy, 1.97 * s, r * 0.36 * s, 0.15 * s, "black", M.Metal, "z")
    end
    g:box("LED", 0, 5.91 * s, 1.6 * s, 3.45 * s, 0.1 * s, 0.1 * s, "pink", M.Neon)
end
return G
