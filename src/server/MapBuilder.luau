local G = require(script.Parent.Geometry)
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local Map = {}
local sides = { -1, 1 }

local function light(g, x, y, z, c, range)
    local p = g:box("Diffuser", x, y, z, 1.8, 0.5, 1.8, c, M.Neon)
    local lamp = Instance.new("PointLight")
    lamp.Color = p.Color
    lamp.Range = range
    lamp.Brightness = 1.35
    lamp.Parent = p
end

local function palm(g, s)
    g:disc("Bark", 0, 8 * s, 0, 0.87 * s, 16 * s, "wood", M.Wood)
    for i = 1, 4 do
        g:disc("Band", 0, 3 * i * s, 0, 0.92 * s, 0.32 * s, "warm", M.Neon)
    end
    for i = 1, 8 do
        local f = g:at(0, 16 * s, 0, 45 * i)
        local c = if i % 2 == 0 then "green" else "leaf"
        f:box("Frond", 0, s, 3 * s, 3 * s, 1.3 * s, 6.8 * s, c, nil, false, A(-0.31, 0, 0))
        f:box(
            "Tip",
            0,
            0.88 * s,
            7.75 * s,
            2.7 * s,
            1.25 * s,
            4.7 * s,
            c,
            nil,
            false,
            A(0.58, math.pi, 0),
            "WedgePart"
        )
    end
end

local function planter(g, w)
    g:box("Planter", 0, 1, 0, w, 2, 4.2, "edge", M.Concrete, true)
    g:box("Hedge", 0, 2.5, 0, w - 0.65, 1.9, 3.8, "spruce", M.Grass)
    for i = -2, 2 do
        g:orb(i * w / 5, 3.5, 0, 3.2, 2.15, 3.2, i % 2 == 0 and "green" or "leaf")
        g:orb(i * w / 5, 3.65, 1.35, 1.2, 0.95, 1.2, i % 2 == 0 and "gold" or "coral")
    end
end

local function lamp(g)
    g:disc("Foot", 0, 0.55, 0, 1.1, 1.1, "steel", M.Metal)
    g:disc("Post", 0, 5, 0, 0.38, 10, "ink", M.Metal)
    g:box("Lantern", 0, 11, 0, 1.38, 3, 1.38, "warm", M.Neon)
    g:box("Cap", 0, 12.7, 0, 1.9, 0.45, 1.9, "ink", M.Metal)
end

local function bench(g)
    for _, x in ipairs(sides) do
        g:box("Base", x * 4, 1, 0, 0.75, 2, 3, "ink", M.Metal, true)
        g:box("Back", x * 4, 2.8, -1.3, 0.5, 3, 0.4, "ink", M.Metal)
    end
    for i = 0, 2 do
        g:box("Slat", 0, 2, i - 1, 10, 0.4, 0.89, "oak", M.Wood, true)
        if i < 2 then
            g:box("Slat", 0, 3 + i, -1.35, 10, 0.82, 0.35, "wood", M.Wood)
        end
    end
end

local function skyline(g)
    local rng = Random.new(771)
    local function tower(b)
        local h = rng:NextInteger(34, 112)
        local accent = ({ "violet", "pink", "blue", "warm" })[rng:NextInteger(1, 4)]
        b:box("Tower", 0, h / 2, 0, 28, h, 26, rng:NextInteger(0, 1) == 1 and "denim" or "plum", M.Slate, true)
        b:box("Penthouse", 0, h + 3, 0, 22, 6, 20, "steel", M.Metal)
        b:box("Cornice", 0, h, 0, 28.5, 0.6, 26.5, accent, M.Neon)
        b:box("Mast", 5, h + 9, 0, 0.55, 9, 0.55, "ink")
        b:orb(5, h + 14, 0, 1, 1, 1, "coral", M.Neon)
        for _, yaw in ipairs({ 0, 90, -90 }) do
            local f = b:at(0, 0, 0, yaw)
            local z = yaw == 0 and 13.05 or 14.05
            f:box("Accent", -11, 0.6 * h, z, 0.52, 0.73 * h, 0.2, accent, M.Neon)
            for i = 1, math.floor(h / 7) - 1 do
                local x = rng:NextInteger(-3, 4)
                f:box(
                    "Windows",
                    x,
                    7 * i,
                    z,
                    rng:NextInteger(8, 18),
                    2.15,
                    0.18,
                    i % 4 == 0 and "warm" or accent,
                    i % 3 == 0 and M.Neon or M.SmoothPlastic
                )
            end
        end
    end
    for _, s in ipairs(sides) do
        for i = -9, 9 do
            tower(g:at(32 * i, 0, s * 241, s == 1 and 180 or 0))
        end
        for i = -6, 6 do
            tower(g:at(s * 308, 0, i * 34, -s * 90))
        end
        g:box("Boundary", s * 294, 8, 0, 1, 16, 480, "ink", nil, true).Transparency = 1
        g:box("Boundary", 0, 8, s * 226, 598, 16, 1, "ink", nil, true).Transparency = 1
    end
end

local function roads(g)
    g:box("City", 0, -2, 0, 620, 3, 510, "road", M.Asphalt, true)
    g:box("Pavement", 0, -0.5, 0, 592, 1, 458, "stone", M.Concrete, true)
    local function avenue(b, len)
        b:box("Boulevard", 0, 0.04, 0, len, 0.1, 20, "road", M.Asphalt, true)
        for _, s in ipairs(sides) do
            b:box("Curb", 0, 0.19, s * 10.4, len, 0.42, 0.8, "edge", M.Concrete, true)
            b:box("Line", 0, 0.105, s * 8.6, len, 0.04, 0.26, "white")
        end
        for x = -len / 2 + 6, len / 2 - 5, 13 do
            b:box("Stripe", x, 0.12, 0, 5, 0.04, 0.42, "edge")
        end
    end
    for _, s in ipairs(sides) do
        avenue(g:at(0, 0, s * 129), 534)
        avenue(g:at(s * 277, 0, 0, 90), 278)
        avenue(g:at(s * 156, 0, 0), 222)
        for _, x in ipairs({ 55, 161, 256 }) do
            for i = -3, 3 do
                g:box("Crosswalk", s * x, 0.16, i * 2.35, 9, 0.08, 1.24, "white")
            end
        end
        for _, x in ipairs({ 84, 203 }) do
            local f = g:at(x * s, 0.2, 0)
            for i = 0, 1 do
                for _, j in ipairs(sides) do
                    f:beam(V((i * 5 - 2) * s, 0, 0), V((i * 5 + 1) * s, 0, 4 * j), 1, "lime", M.Neon, 0.08)
                end
            end
        end
        for z = -140, 140, 35 do
            lamp(g:at(290 * s, 0, z))
        end
        for x = -6, 6 do
            local b = g:at(x * 43, 0, s * 214)
            palm(b, 1.35 + 0.15 * (x % 3))
            planter(b:at(0, 0, -s * 5), 27)
        end
        for i = 1, 12 do
            local z = (46 + i * 9) * s
            g:box("Promenade", 0, 0.16, z, 26, 0.38, 8.7, "edge", M.Concrete, true)
            for _, j in ipairs(sides) do
                g:box("Runway", 14 * j, 0.22, z, 0.4, 0.4, 8.8, "pink", M.Neon)
                if i % 4 == 1 then
                    lamp(g:at(17 * j, 0, z))
                    planter(g:at(23 * j, 0, z, 90), 17)
                    palm(g:at(31 * j, 0, z), 1.2)
                elseif i % 4 == 3 then
                    bench(g:at(j * 19, 0, z, -90 * j))
                end
            end
        end
        for _, x in ipairs({ 60, 117, 185, 247 }) do
            planter(g:at(x * s, 0, 179), 26)
            bench(g:at(x * s, 0, 173, 180))
            palm(g:at((x + 17) * s, 0, 180), 1.4)
            lamp(g:at(x * s, 0, 145))
        end
    end
end

local function plaza(g)
    for i, row in ipairs({
        { 49, "edge" },
        { 46, "plum" },
        { 43, "pink" },
        { 42, "steel" },
        { 35, "white" },
        { 34, "plum" },
        { 30, "gold" },
        { 29, "panel" },
    }) do
        g:disc("Plaza", 0, 0.11 * i, 0, row[1], 0.26, row[2], i % 3 == 0 and M.Neon or M.Marble, nil, true)
    end
    for i = 1, 16 do
        local b = g:at(0, 0, 0, i * 22.5)
        b:box("Inlay", 0, 0.65, 38, 1.25, 0.12, 6, "lilac", M.Neon)
        if i % 2 == 1 then
            b:box("Bollard", 0, 2, 45, 1.55, 3.6, 1.55, "ink", M.Metal)
            b:box("Cap", 0, 4, 45, 1.4, 0.8, 1.4, "gold", M.Neon)
        end
    end
    g:disc("Pedestal", 0, 2, 0, 14, 2.6, "ink", M.Marble, nil, true)
    g:disc("Halo", 0, 3.4, 0, 13, 0.38, "gold", M.Neon)
    g:disc("Pedestal", 0, 5, 0, 11, 3.2, "velvet", M.Metal, nil, true)
    g:disc("Ring", 0, 6.8, 0, 11.4, 0.48, "warm", M.Neon)
    g:sign("SPAWN  PLAZA", 0, 4.9, 11.3, 18, 3.1, "gold")
    g:disc("Gold", 0, 9, 0, 8.7, 4, "gold", M.Metal)
    for _, h in ipairs({ 7.5, 10.8 }) do
        g:disc("Filigree", 0, h, 0, 9.3, 0.52, "warm", M.Neon)
    end
    for i = 1, 12 do
        local b = g:at(0, 0, 0, 30 * i)
        local y = i % 2 == 0 and 20 or 15
        local tip = V(0, y, 11)
        for _, s in ipairs(sides) do
            b:beam(V(s * 2.3, 10, 8.2), tip, 2.8, "gold", M.Metal)
            b:beam(V(s * 2.3, 10, 9.6), tip + V(0, 0, 1), 0.34, "warm", M.Neon)
        end
        b:orb(0, y, 11, 2.7, 2.7, 2.7, "gold", M.Neon)
        b:orb(0, 9, 8.7, 1.6, 1.9, 1.6, "pink", M.Glass)
    end
    light(g, 0, 14, 0, "warm", 27)
    local spawn = g:box("PlazaSpawn", 0, 1, 22, 8, 0.4, 8, "white", nil, false, nil, "SpawnLocation")
    spawn.Transparency = 1
    spawn.Duration = 0
    return spawn
end

local function portal(g, tab, z, c)
    local p = g:disc(tab, 0, 0.65, z, 6, 0.33, c, M.Neon)
    g:disc("Inset", 0, 0.86, z, 5.25, 0.24, "plum")
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Open " .. tab
    prompt.ObjectText = "Rapper Tycoon"
    prompt.MaxActivationDistance = 13
    prompt.RequiresLineOfSight = false
    prompt:SetAttribute("Menu", tab)
    prompt.Parent = p
end

local function venue(b, tab, title, c)
    b:box("Floor", 0, 0.24, 0, 86, 0.5, 50, "plum", M.Marble, true)
    b:box("Back", 0, 17, -24, 83, 34, 2, "denim", M.Concrete, true)
    b:box("Canopy", 0, 31, 0, 86, 3, 51, "ink", M.Metal, true)
    b:box("Roofline", 0, 32.5, 0, 87, 0.55, 52, c, M.Neon)
    b:box("Roof", 0, 33, 0, 85, 0.58, 50, "plum", M.Metal)
    for _, s in ipairs(sides) do
        b:box("Roof trim", s * 40, 33.38, 0, 0.42, 0.24, 46, c, M.Neon)
        b:box("Marquee edge", s * 41, 24, 25.15, 0.45, 12, 0.38, c, M.Neon)
    end
    b:box("Header", 0, 24, 24, 84, 12, 2, "plum", M.Metal)
    b:box("Trim", 0, 18, 26, 86, 0.6, 2, c, M.Neon)
    b:sign(title, 0, 24.5, 25.25, 63, 9.5, tab == "Shop" and "gold" or "white")
    for _, s in ipairs(sides) do
        b:box("Wing", s * 41, 15, 0, 1.4, 30, 50, "glass", M.Glass, true)
        for i = 1, 3 do
            local x = (8 + 11 * (i - 1)) * s
            b:box("Mullion", x, 9, 24, 0.9, 18, 1.4, "ink", M.Metal, true)
            b:box("Glazing", x + 5.5 * s, 9, 24, 10.3, 17.5, 0.5, "glass", M.Glass, true).Transparency = 0.73
        end
        b:box("Pillar", s * 41, 16, 24, 2.4, 32, 3, "ink", M.Metal, true)
        b:box("Light", s * 41, 16, 25.6, 0.5, 30, 0.3, c, M.Neon)
        b:box("Handle", s * 9, 6, 24.8, 0.5, 5, 0.65, c, M.Metal)
        b:box("Display", s * 23, 2, 12, 25, 3, 9, "panel", M.Metal, true)
        b:box("Stripe", s * 23, 3.55, 12, 25, 0.25, 9, c, M.Neon)
        b:speaker(s * 30, 3.7, 12, 1.4)
        b:plant(s * 36, 0.5, 28, 1.6)
        b:at(s * 17, 4, 12):crown(0, 2, 0, 1.35, c)
        light(b, 20 * s, 16, 14, c, 27)
    end
    b:sign(
        tab == "Studio" and "MAKE  A  BEAT" or tab == "Shop" and "VIP  STUDIO" or "TOP  TRACKS",
        0,
        10,
        -22,
        54,
        10,
        c
    )
    portal(b, tab, 28, c)
    if tab == "Charts" then
        for i = 0, 1 do
            b:disc("Halo", 0, 32 + i * 4, 0, 39 - i * 2, 3.8, "plum", M.Metal)
            b:disc("Rim", 0, 34 + i * 4, 0, 39 - i * 2, 0.5, "pink", M.Neon)
            b:disc("Vinyl", 0, 34.45 + i * 4, 0, 38 - i * 2, 0.54, "ink", M.Metal)
        end
        for i = -6, 6 do
            local h = 6 + math.floor(11 * math.abs(math.cos(i * 0.68)))
            for n = 1, h, 2 do
                b:box("Spectrum", 3 * i, 38 + n, 7, 2.25, 1.55, 2, n > 10 and "blue" or "pink", M.Neon)
            end
        end
        for i, r in ipairs({ 10, 9.35, 7, 6.6, 3, 1 }) do
            b:disc(
                "Vinyl",
                33,
                30,
                26 + i * 0.25,
                r,
                0.48,
                ({ "pink", "ink", "steel", "ink", "violet", "white" })[i],
                i == 1 and M.Neon or M.Metal,
                "z"
            )
        end
    else
        b:crown(0, 34, 15, 2.4, c)
    end
end

local function truss(g, x, h)
    for _, s in ipairs(sides) do
        g:box("Post", x + s * 1.6, h / 2, 0, 0.58, h, 0.6, "silver", M.Metal)
    end
    for i = 0, math.floor(h / 4) - 1 do
        local dx = i % 2 == 0 and 1.6 or -1.6
        g:beam(V(x - dx, i * 4, 0), V(x + dx, i * 4 + 4, 0), 0.42, "silver", M.Metal)
    end
end

local function stage(g)
    g:box("Stage", 0, 2, 0, 86, 4, 42, "plum", M.Metal, true)
    g:box("Footlights", 0, 3.6, 21, 86, 0.65, 0.5, "pink", M.Neon)
    for i = 1, 6 do
        g:box("Steps", 0, i * 0.33, 30 - i * 1.5, 20, 0.66 * i, 1.6, "steel", nil, true)
    end
    g:box("LED Wall", 0, 18, -15, 75, 29, 1, "ink", M.Metal, true)
    g:crown(0, 11, -14, 3, "pink")
    g:box("Rig", 0, 35, 10, 83, 1.4, 2, "silver", M.Metal)
    for _, s in ipairs(sides) do
        truss(g:at(0, 0, 10), 40 * s, 36)
        g:beam(V(40 * s, 36, 10), V(0, 46, 10), 1.2, "silver", M.Metal)
        g:speaker(33 * s, 4, 14, 2.35)
        g:box("Deck", 12 * s, 5, 11, 7, 2, 5, "black", M.Metal, true, A(-0.2, 0, 0))
        for i = 1, 3 do
            local x = (i * 9 - 1) * s
            g:disc("Spot", x, 33, 10, 1.45, 3, "ink", M.Metal)
            local p = g:disc("Lens", x, 31.4, 10, 1.26, 0.32, "pink", M.Neon)
            local endPoint = g:box("Target", x * 0.75, 4, 14, 0.1, 0.1, 0.1, "white")
            endPoint.Transparency = 1
            local cone = Instance.new("Beam")
            cone.Attachment0 = Instance.new("Attachment", p)
            cone.Attachment1 = Instance.new("Attachment", endPoint)
            cone.Width0 = 1
            cone.Width1 = 10
            cone.FaceCamera = true
            cone.Color = ColorSequence.new(G.colors.pink)
            cone.Transparency = NumberSequence.new(0.56, 0.97)
            cone.Parent = p
        end
    end
    g:sign("LIVE   STAGE", 0, 39, 11, 48, 8)
    light(g, 0, 15, 5, "pink", 24)
end

local function board(b, chart)
    for _, s in ipairs(sides) do
        truss(b, 40 * s, 32)
    end
    b:box("Billboard", 0, 18, 0, 76, 30, 2, "ink", M.Metal)
    for _, y in ipairs({ 3, 33 }) do
        b:box("Edge", 0, y, 1, 77, 0.68, 1, "pink", M.Neon)
    end
    b:crown(0, 34, 0, 1.45, "gold")
    for _, s in ipairs(sides) do
        planter(b:at(s * 19, 0, 5), 32)
        b:box("Frame", s * 37.7, 18, 1, 0.5, 30, 0.48, "violet", M.Neon)
    end
    if chart then
        b:sign("★   TOP FANS   /   SERVER", 0, 28, 1.25, 71, 7, "gold")
        local rows = {}
        for i = 1, 3 do
            rows[i] = b:sign("#" .. i .. "    —", 0, 26 - 6 * i, 1.2, 70, 5.7, "white", "plum")
        end
        return rows
    end
    for i, r in ipairs({ 12, 11, 8, 7.4, 4, 1.3 }) do
        b:disc(
            "Record",
            -20,
            18,
            1 + i * 0.32,
            r,
            0.4,
            ({ "violet", "plum", "steel", "ink", "pink", "gold" })[i],
            i == 1 and M.Neon or M.Metal,
            "z"
        )
    end
    b:sign("DROP  A  BEAT", 15, 23, 1.2, 42, 7)
    b:sign("CLIMB THE CHARTS", 15, 14, 1.2, 42, 7, "lime")
    return nil
end

local function plot(root, cf, index)
    local g = G.new(root, "StudioPlot" .. index, cf)
    local floor = g:box("Plot", 0, 0.3, 0, 96, 0.7, 90, "lawn", M.Grass, true)
    local surface = Instance.new("SurfaceGui")
    surface.Face = Enum.NormalId.Top
    surface.Adornee = floor
    surface.CanvasSize = Vector2.new(960, 900)
    surface.LightInfluence = 0
    surface.MaxDistance = 460
    surface.Parent = floor
    local tag = Instance.new("TextLabel")
    tag.Text = "P" .. index .. "\nTYCOON"
    tag.Size = UDim2.fromScale(0.26, 0.19)
    tag.Position = UDim2.fromScale(0.37, 0.405)
    tag.TextColor3 = G.colors.white
    tag.FontFace = Font.fromEnum(Enum.Font.GothamBlack)
    tag.TextScaled = true
    tag.Parent = surface
    tag.BackgroundColor3 = G.colors.ink
    tag.BackgroundTransparency = 0.07
    Instance.new("UICorner", tag).CornerRadius = UDim.new(0, 30)
    local border = Instance.new("UIStroke", tag)
    border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    border.Thickness = 5
    border.Color = G.colors.lime
    for _, s in ipairs(sides) do
        g:box("Trim", 47.7 * s, 0.7, 0, 0.48, 0.4, 90, "champagne", M.Metal)
        g:box("Trim", 0, 0.7, 44.7 * s, 96, 0.4, 0.48, "champagne", M.Metal)
        palm(g:at(44 * s, 0.6, -40), 1.07)
        lamp(g:at(44 * s, 0.6, 41))
        for _, z in ipairs({ -21, 8, 31 }) do
            g:box("Marker", s * 46.5, 1.58, z, 1.25, 2.1, 1.25, "ink", M.Metal)
            g:box("Cap", s * 46.5, 2.75, z, 1.23, 0.43, 1.23, "warm", M.Neon)
        end
        planter(g:at(28 * s, 0, 48), 30)
        g:box("Gate", s * 11.5, 1.82, 44, 1.25, 3.64, 1.5, "graphite", M.Metal, true)
        g:box("GateLight", s * 11.5, 3.71, 44, 1.28, 0.18, 1.53, "amber", M.Neon)
    end
    -- Keep the home camera sight line clear. Face the street beside the entry.
    g:box("Plaque", 25, 3.65, 43, 23, 7.3, 1.16, "limestone", M.Marble, true)
    g:box("Strip", 25, 7.32, 43, 23.2, 0.15, 1.32, "champagne", M.Metal)
    local owner = g:sign("P" .. index .. "   •   AVAILABLE", 25, 4.78, 43.66, 22.35, 3.6, "ivory", "graphite")
    return { model = g.model, ownerLabel = owner, cf = cf * CF(0, 0.7, 0), index = index, floor = floor, sign = surface }
end

local function sky(l)
    l.ClockTime = 17.25
    l.Brightness = 2.65
    l.Ambient = Color3.fromRGB(143, 123, 165)
    l.OutdoorAmbient = Color3.fromRGB(175, 153, 190)
    l.EnvironmentDiffuseScale = 0.52
    l.EnvironmentSpecularScale = 0.62
    l.GlobalShadows = true
    local function effect(kind, values)
        local e = l:FindFirstChild("Rap" .. kind) or l:FindFirstChildOfClass(kind) or Instance.new(kind)
        e.Name = "Rap" .. kind
        for k, v in pairs(values) do
            e[k] = v
        end
        e.Parent = l
    end
    effect("BloomEffect", { Intensity = 0.27, Size = 23, Threshold = 1.25 })
    effect(
        "ColorCorrectionEffect",
        { Contrast = 0.07, Saturation = 0.14, TintColor = Color3.fromRGB(255, 244, 251) }
    )
    local air = l:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
    air.Color = Color3.fromRGB(253, 201, 223)
    air.Decay = Color3.fromRGB(172, 121, 217)
    air.Density = 0.27
    air.Haze = 1.45
    air.Glare = 0.15
    air.Parent = l
end

function Map.build(world, lighting)
    local old = world:FindFirstChild("RapperTycoonWorld")
    local root = Instance.new("Folder")
    root.Name = "RapperTycoonWorld"
    local g = G.new(root, "SunsetDistrict", CF(0, 4, 0))
    roads(g)
    skyline(g)
    local spawn = plaza(g)
    local rows = board(g:at(-215, 0, -174), true)
    venue(g:at(-109, 0, -179), "Shop", "PREMIUM  SHOP", "gold")
    venue(g:at(0, 0, -179), "Charts", "CHARTS   HUB", "pink")
    stage(g:at(109, 0, -179))
    board(g:at(215, 0, -174))
    venue(g:at(0, 0, 179, 180), "Studio", "BEAT   LAB", "violet")
    for _, s in ipairs(sides) do
        for _, z in ipairs({ -66, 66 }) do
            planter(g:at(s * 161, 0, z, 90), 31)
            planter(g:at(s * 51, 0, z, 90), 30)
            lamp(g:at(52 * s, 0, z + 21))
            bench(g:at(45 * s, 0, z, -s * 90))
        end
        for _, x in ipairs({ 79, 136, 202, 256 }) do
            lamp(g:at(s * x, 0, -147))
            planter(g:at(s * x, 0, -152), 16)
        end
    end
    local plots = {}
    for i, x in ipairs({ -214, -108, 108, 214 }) do
        for _, s in ipairs(sides) do
            local index = (i > 2 and i + 2 or i) + (s > 0 and 2 or 0)
            plots[index] = plot(root, g:at(x, 0, s * 66, s > 0 and 180 or 0).cf, index)
        end
    end
    sky(lighting)
    if old then
        old:Destroy()
    end
    root.Parent = world
    return { plots = plots, spawn = spawn, rows = rows, root = root }
end
return Map
