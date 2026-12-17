local A = require(script.Parent.AssetRegistry)
local G = require(script.Parent.Geometry)
local layout = require(script.Parent.MapConfig)
local Lighting = require(script.Parent.LightingController)
local C = require(game.ReplicatedStorage.GameConfig)
local CF, V = CFrame.new, Vector3.new
local Env = {}
local function invisible(g, x, y, z, w, h, d)
    local p = g:box("Walkable", x, y, z, w, h, d, "limestone", nil, true)
    p.Transparency = 1
    p.CastShadow = false
    return p
end
local function text(g, title, x, y, z, w, h, tint)
    local label, p = g:sign(title, x, y, z, w, h, "ivory", "graphite")
    label.TextColor3 = Color3.fromHex(tint or "FFF6DC")
    label.Parent.CanvasSize = Vector2.new(440, math.floor(440 * h / w))
    p.Transparency = 1
    p.CastShadow = false
    return label
end
local function plot(root, origin, index)
    local g = G.new(root, "StudioPlot" .. index, origin)
    local floor = g:box("Plot", 0, -0.34, 0, 122, 0.68, 90, Color3.fromHex("79A365"), Enum.Material.Grass, true)
    A.group(g, layout.groups.Border)
    local x = index <= 4 and 52 or -52
    A.add(g, "PlotSign", x, 0, 38)
    local num = text(g, tostring(index), x, 5.51, 39.5, 6.11, 5.88, "FFDF90")
    num.Parent.CanvasSize = Vector2.new(98, 94)
    local owner = g:sign("P" .. index .. "   •   AVAILABLE", x, 1.35, 40, 16.9, 2.38, "ivory", "graphite")
    local sign = Instance.new("SurfaceGui")
    sign.Name = "Vacant"
    sign.Face = Enum.NormalId.Top
    sign.CanvasSize = Vector2.new(732, 540)
    sign.MaxDistance = 165
    sign.Parent = floor
    local status = Instance.new("TextLabel")
    status.Size = UDim2.fromScale(1, 1)
    status.BackgroundTransparency = 1
    status.FontFace = Font.fromEnum(Enum.Font.GothamBlack)
    status.Text = "P" .. index .. "   /   AVAILABLE"
    status.TextSize = 42
    status.TextTransparency = 0.24
    status.TextColor3 = Color3.fromHex("FFF3CD")
    status.Parent = sign
    return { model = g.model, cf = origin, index = index, floor = floor, sign = sign, ownerLabel = owner }
end
local function board(g)
    local rows, tracks = {}, {}
    text(g, "TOP TRACKS", 0, 15.71, -15.33, 17.4, 1.59, "A6EDFF")
    for i = 1, 3 do
        tracks[i] = text(g, "#" .. i .. "   —", 0, 16 - i * 1.63, -15.32, 17.5, 1.41)
    end
    text(g, "TOP FANS   /   SERVER", 0, 9.37, -15.33, 17.4, 1.42, "FFE09C")
    for i = 1, 2 do
        rows[i] = text(g, "#" .. i .. "   —", 0, 9.32 - i * 1.55, -15.32, 17.5, 1.43)
    end
    return rows, tracks
end
local function venue(root, origin, key)
    local pos = layout.venues[key]
    local g = G.new(root, key .. "Venue", origin * CF(pos[1], 0, pos[2]))
    A.add(g, key, 0, 0, 0)
    if key == "TalentHub" then
        for i, v in ipairs(layout.pods) do
            local row = G.new(g.model, "Podium" .. i, g.cf * CF(v[1], 2, v[2]))
            local tint = Color3.fromHex(C.PODIUM_COLORS[i])
            A.add(row, "Podium", 0, 0, 0, 0, 1, 1, 1, tint)
            local marker = A.socket(row, "Artist", 0, 2.65, 0, "Talent")
            marker:SetAttribute("Index", i)
            marker:SetAttribute("RarityColor", tint)
            A.socket(row, "Interact", 0, 3.8, 3.7, "TalentInteraction")
        end
    elseif key == "Records" then
        A.access(g, "Charts", "Browse tracks", 0, 4.7, 13.43)
        A.access(g, "Studio", "Make a beat", 0, 5, -11)
    elseif key == "Boutique" then
        A.access(g, "Shop", "Browse shop", 0, 4.54, 13.4)
    elseif key == "Stage" then
        A.access(g, "Studio", "Make a beat", 0, 7, -3)
        for i = -2, 2 do
            A.socket(g, "Performer" .. (i + 3), i * 8, 3.2, 6, "Event")
        end
        A.socket(g, "MixPosition", 0, 3.2, -9, "LiveAudio")
    elseif key == "CrownPool" then
        local basin = g:disc("Basin", 0, 0.89, 0, 15.92, 1.78, "limestone", nil, nil, true)
        basin.Transparency = 1
        basin.CastShadow = false
        local crown = g:disc("Crown", 0, 6.31, 0, 7.61, 8.85, "champagne", nil, nil, true)
        crown.Transparency = 1
        crown.CastShadow = false
        text(g, "SPAWN  PLAZA", 0, 1.07, 16.12, 12, 1.23)
    end
    return g
end
function Env.build(world, lighting)
    local previous = world:FindFirstChild("RapperTycoonWorld")
    local root = Instance.new("Folder")
    root.Name = "RapperTycoonWorld"
    root:SetAttribute("District", "Sunset Records")
    local origin = CF(0, C.DISTRICT_Y, 0)
    local g = G.new(root, "SunsetDistrict", origin)
    A.group(g, layout.groups.Public)
    -- Low collision sheets match the finished paving. Individual tiles never participate in physics.
    invisible(g, 0, -0.15, -32, 385, 0.3, 465)
    invisible(g, 0, -0.45, -32, 428, 0.38, 508)
    for _, s in ipairs({ -1, 1 }) do
        invisible(g, 213 * s, 12, -32, 0.75, 27, 507)
        invisible(g, 0, 12, -32 + s * 253, 427, 27, 0.75)
    end
    local bay = g:box("Lagoon", 0, -3.78, -32, 950, 0.37, 940, Color3.fromHex("5299AF"), Enum.Material.Glass)
    bay.Reflectance = 0.16
    bay.CastShadow = false
    -- Bases connect the skyline beyond the waterfront.
    for _, s in ipairs({ -1, 1 }) do
        g:box("Quay", s * 281, -2.36, -32, 85, 5, 493, "limestone", Enum.Material.Concrete)
        g:box("Quay", 0, -2.36, -32 + s * 324, 642, 5, 95, "limestone", Enum.Material.Concrete)
    end
    local rows, tracks = board(venue(root, origin, "Records"))
    for _, name in ipairs({ "Stage", "Boutique", "TalentHub", "CrownPool" }) do
        venue(root, origin, name)
    end
    local spawn = g:box("PlazaSpawn", 0, 0.1, C.PLAZA_Z, 9, 0.2, 9, "ivory", nil, true, nil, "SpawnLocation")
    spawn.Transparency = 1
    spawn.Duration = 0
    spawn.Neutral = true
    local plots = {}
    for i, p in ipairs(layout.plots) do
        plots[i] = plot(root, origin * CF(p[1], 0, p[2]), i)
    end
    assert(#plots == 8)
    Lighting.apply(lighting)
    if previous then
        previous:Destroy()
    end
    root.Parent = world
    return { plots = plots, spawn = spawn, rows = rows, tracks = tracks, root = root }
end
return Env
