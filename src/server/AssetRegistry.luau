-- Shared Blender mesh templates. Coordinates and collision helpers are authored in studs.
local catalog = require(script.Parent.DistrictCatalog)
local G = require(script.Parent.Geometry)
local CF, V = CFrame.new, Vector3.new
local M = Enum.Material
local Registry = {}
local templates = {}
local storage = game:GetService("ServerStorage")
local function index(root)
    if not root then
        return
    end
    for _, p in ipairs(root:GetDescendants()) do
        if
            p:IsA("MeshPart")
            and catalog.assets[p.Name]
            and p.MeshId:match("^rbxassetid://%d+$")
            and p:FindFirstChildOfClass("SurfaceAppearance")
        then
            templates[p.Name] = p
        end
    end
end
index(script.Parent:FindFirstChild("DistrictKit"))
if storage then
    -- Studio retains the importer originals. The sanitized rbxmx serves standalone builds.
    local raw = workspace:FindFirstChild("DistrictKit")
    if raw and raw:FindFirstChild("TalentHub", true) and raw:FindFirstChild("CrownPool", true) then
        raw.Parent = storage
    end
    index(storage:FindFirstChild("DistrictKit"))
end
for name in pairs(catalog.assets) do
    assert(templates[name], "Missing imported district mesh " .. name)
end
local colors = {
    Glow = "FFE3A0",
    Violet = "B56FF4",
    Sky = "49C9E5",
    Ice = "C0EFFF",
    Gold = "FFC964",
    Water = "43BFDA",
    Glass = "B6D7DD",
    Ivory = "E8DFD1",
    Stone = "CEBBA4",
}
for k, c in pairs(colors) do
    colors[k] = Color3.fromHex(c)
end
local function marker(part, kind)
    part:SetAttribute("Kind", kind)
    part:AddTag("SunsetFX")
end
local function helper(g, q, scale, tint)
    local k = q[1]
    local o = V(q[2], q[3], q[4]) * scale
    local x, y, z = o.X, o.Y, o.Z
    local size = V(q[5], q[6], q[7]) * scale
    local w, h, d = size.X, size.Y, size.Z
    if k == "Solid" or k == "Glass" or k == "Lamp" or k == "Rail" then
        local glass = k == "Glass" or k == "Rail"
        local p = g:box(k, x, y, z, w, h, d, colors.Glass, glass and M.Glass or M.SmoothPlastic, k ~= "Lamp")
        p.CastShadow = false
        p.Transparency = glass and 0.72 or 1
        if k == "Lamp" then
            local light = Instance.new("PointLight")
            light.Brightness = 1.6
            light.Range = 25
            light.Shadows = false
            light.Color = colors.Glow
            light.Parent = p
        end
    elseif k == "Water" or k == "Fountain" then
        local p
        if k == "Fountain" then
            p = g:disc(k, x, y, z, w / 2, h, "white", M.Glass)
        else
            p = g:box(k, x, y, z, w, h, d, "white", M.Glass)
        end
        p.CastShadow = false
        p.Color = colors.Water
        p.Transparency = 0.29
        p.Reflectance = 0.13
        marker(p, k)
    elseif k == "Podium" then
        local p = g:disc(k, x, y, z, w / 2, h, tint or colors.Violet, M.Neon)
        p:SetAttribute("RarityColor", p.Color)
        p.CastShadow = false
        g:disc("PodiumBase", x, 1.3 * scale.Y, z, w * 0.468, 2.6 * scale.Y, "graphite", M.Metal, nil, true).Transparency =
            1
        marker(p, k)
    elseif k == "Bulb" then
        g:disc("Lantern", x, y, z, w / 2, h, colors.Glow, M.Neon)
    elseif k:sub(1, 4) == "Bars" then
        -- Static equalizer baseline also works without client animations.
        local p = g:box("Spectrum", x, y, z, w, h, d, colors[k:sub(5)], M.Neon)
        p.Transparency = 1
        p.CastShadow = false
        marker(p, k)
    elseif k == "Jet" then
        local p = g:disc("Spout", x, y + h / 2, z, w / 2, h, colors.Ice, M.Neon)
        p.Transparency = 0.46
        marker(p, k)
    else
        local p = g:box("Accent", x, y, z, w, h, d, colors[k] or colors.Glow, M.Neon)
        p.Transparency = 0.13
        p.CastShadow = false
    end
end
function Registry.add(g, name, x, y, z, yaw, sx, sy, sz, tint)
    local slot = g:at(x, y, z, yaw or 0)
    if name:sub(1, 1) == "@" then
        return slot:box("Base", 0, 0, 0, sx, sy, sz, colors[name:sub(2)], M.Concrete, true)
    end
    local meta = catalog.assets[name]
    local scale = V(sx or 1, sy or 1, sz or 1)
    local mesh = templates[name]:Clone()
    mesh.Name = name
    mesh.Anchored = true
    mesh.CanCollide = false
    mesh.CanTouch = false
    mesh.CanQuery = false
    mesh.CastShadow = not (
        name == "Paving"
        or name == "Curb"
        or name:sub(1, 5) == "Tower"
        or name == "Road"
        or name == "Crossing"
    )
    mesh.Size = V(unpack(meta.size)) * scale
    -- The Studio importer baked a half turn into the vertices, leaving helpers untouched.
    mesh.CFrame = slot.cf * CF(V(unpack(meta.center)) * scale) * CFrame.Angles(0, math.pi, 0)
    mesh.PivotOffset = mesh.CFrame:ToObjectSpace(slot.cf)
    mesh.Parent = g.model
    for _, q in ipairs(meta.helpers) do
        helper(slot, q, scale, tint)
    end
    return mesh
end
function Registry.group(g, entries)
    for _, q in ipairs(entries) do
        Registry.add(g, unpack(q))
    end
end
function Registry.socket(g, name, x, y, z, role)
    local base = g:box(name, x, y, z, 0.32, 0.32, 0.32, "graphite")
    base.Transparency = 1
    base:SetAttribute("Role", role)
    local attachment = Instance.new("Attachment")
    attachment.Name = "Anchor"
    attachment.Parent = base
    return base
end
function Registry.access(g, menu, label, x, y, z)
    local base = Registry.socket(g, menu .. "Access", x, y, z, "Interaction")
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = label
    prompt.ObjectText = menu == "Studio" and "Beat Lab" or menu
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = 11
    prompt:SetAttribute("Menu", menu)
    prompt.Parent = base
    return prompt
end
return Registry
