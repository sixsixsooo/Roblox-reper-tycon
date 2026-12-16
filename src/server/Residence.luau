-- Geometry is compiled from Blender. Gameplay collisions are deliberately independent
-- of mesh fidelity. Templates never enter the replicated world during play.
local catalog = require(script.Parent.ResidenceCatalog)
local G = require(script.Parent.Geometry)
local Tween = game:GetService("TweenService")
local storage = game:GetService("ServerStorage")
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local R = {}
local templates = {}
local function index(root)
    if not root then
        return
    end
    for _, part in ipairs(root:GetDescendants()) do
        if part:IsA("MeshPart") and catalog.assets[part.Name] and part.MeshId ~= "" then
            templates[part.Name] = part
        end
    end
end
index(script.Parent:FindFirstChild("ResidenceKit"))
-- The importer also places a preview array in Workspace. Only move our verified
-- kit out of play. Prefer Studio originals where live sync can't write MeshId.
if storage then
    local source = workspace:FindFirstChild("ResidenceKit")
    if source and source:FindFirstChild("Floor5", true) and source:FindFirstChild("Studio1", true) then
        source.Parent = storage
    end
    index(storage:FindFirstChild("ResidenceKit"))
end
for name in pairs(catalog.assets) do
    assert(templates[name], "Incomplete residence kit: " .. name)
end

local function prompt(parent, title, action, range)
    local p = Instance.new("ProximityPrompt")
    p.ObjectText = title
    p.ActionText = action
    p.MaxActivationDistance = range
    p.RequiresLineOfSight = false
    p.Parent = parent
    return p
end
local function anchor(g, x, y, z)
    local p = g:box("Interaction", x, y, z, 0.32, 0.32, 0.32, "champagne")
    p.Transparency = 1
    return p
end
local function inRange(player, point, dist)
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return point.Parent
        and root
        and hum
        and hum.Health > 0
        and (root.CFrame.Position - point.CFrame.Position).Magnitude <= dist + 0.5
end
local function entry(g, mesh, block, tier)
    local pivot = g.cf * CF(-3.5, 0, 0)
    local closed = mesh.CFrame
    local strip = g.model:FindFirstChild("Light")
    local offset = strip and closed:ToObjectSpace(strip.CFrame)
    local p = prompt(anchor(g, 2, 4.2, 0), tier == 5 and "Smart door" or "Residence", "Open", 9)
    local open, last = false, -math.huge
    p.Triggered:Connect(function(player)
        if os.clock() - last < 0.65 or not inRange(player, p.Parent, 9) then
            return
        end
        last = os.clock()
        open = not open
        block.CanCollide = not open
        p.ActionText = open and "Close" or "Open"
        -- Animate the angle, keeping the hinge fixed and the inset strip on the door.
        local angle = Instance.new("NumberValue")
        angle.Value = open and 0 or -95
        angle.Parent = mesh
        angle.Changed:Connect(function(value)
            mesh.CFrame = pivot * A(0, math.rad(value), 0) * pivot:Inverse() * closed
            if strip then
                strip.CFrame = mesh.CFrame * offset
            end
        end)
        local turn = Tween:Create(
            angle,
            TweenInfo.new(0.52, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            { Value = open and -95 or 0 }
        )
        turn.Completed:Once(function()
            angle:Destroy()
        end)
        turn:Play()
    end)
end
local function lift(g, layout)
    local half = layout.height / 2
    -- Fixed endpoints inside the gallery and on the roof, with clear landing space.
    for i, level in ipairs({ half, layout.height + 0.54 }) do
        -- Leave the sightline between the rooftop planter and the stairs clear.
        local x = layout.width / 2 - 13
        local y = level - layout.height
        local z = -10
        local plate = g:disc("Lift", x, y + 0.065, z, 2.77, 0.12, "champagne", Enum.Material.Metal)
        g:disc("Stone", x, y + 0.138, z, 2.56, 0.09, "ivory", Enum.Material.Marble)
        local p = prompt(plate, "Private lift", i == 1 and "Roof terrace" or "Gallery", 7)
        p.Triggered:Connect(function(player)
            if inRange(player, plate, 7) then
                local arrival = i == 1 and 0.54 or -half
                player.Character:PivotTo(g.cf * CF(x, arrival + 3.8, z))
            end
        end)
    end
end

local function helpers(g, desc, scale, mesh, tier)
    for _, q in ipairs(desc.helpers) do
        local kind = q[1]
        local pos = V(q[2], q[3], q[4]) * scale
        local size = V(q[5], q[6], q[7]) * scale
        local glass = kind == "Glass" or kind == "Rail"
        local lit = kind == "Light" or kind == "Lamp"
        if kind == "Rail" then
            size = V(size.X, size.Y, size.Z / math.cos(math.rad(q[8])))
        end
        local mat = if glass then Enum.Material.Glass elseif lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
        -- Positive local Z points downhill. The Blender authoring angle has the opposite sign.
        local p = g:box(
            kind,
            pos.X,
            pos.Y,
            pos.Z,
            size.X,
            size.Y,
            size.Z,
            glass and "smoke" or "amber",
            mat,
            not lit,
            A(math.rad(-q[8]), 0, 0)
        )
        p.CastShadow = false
        p.Transparency = if glass then 0.72 elseif lit then 0.15 else 1
        if kind == "Lamp" then
            local light = Instance.new("PointLight")
            light.Brightness = 1.35
            light.Range = math.min(29, 12 + tier * 4)
            light.Color = G.colors.amber
            light.Shadows = false
            light.Parent = p
        elseif kind == "Door" then
            entry(g, mesh, p, tier)
        end
    end
end

local function spawnSlot(parent, cf, layout, slot, tier)
    local name = slot .. tier
    local desc = catalog.assets[name]
    local spot = layout.spots[slot]
    local g = G.new(parent, slot, cf * CF(spot[1], spot[2], spot[3]) * A(0, math.rad(spot[4] or 0), 0))
    local native = catalog.layouts[tier]
    local scale = V(1, 1, 1)
    if slot == "Window" then
        scale = V(layout.span / native.span, layout.height / native.height, 1)
    elseif slot == "Wall" then
        scale = V((layout.width - 1) / (native.width - 1), layout.height / native.height, 1)
    end
    local mesh = templates[name]:Clone()
    mesh.Name = name
    mesh.Anchored = true
    mesh.CanCollide = false
    mesh.CanTouch = false
    mesh.CanQuery = false
    mesh.CastShadow = true
    mesh.Size = V(unpack(desc.size)) * scale
    -- Studio baked a half turn into the GLB meshes. Correct the mesh basis only.
    -- Centers, collisions, and interaction points already use the authored plot axes.
    mesh.CFrame = g.cf * CF(V(unpack(desc.center)) * scale) * A(0, math.pi, 0)
    mesh.PivotOffset = mesh.CFrame:ToObjectSpace(g.cf)
    mesh.Parent = g.model
    helpers(g, desc, scale, mesh, tier)
    if slot == "Studio" then
        local p = prompt(anchor(g, 3.43, 3.42, 4.24), "Music workstation", "Make a beat", 10)
        p:SetAttribute("Menu", "Studio")
    elseif slot == "Roof" and tier == 5 then
        lift(g, layout)
    end
    g.model:SetAttribute("Tier", tier)
    return g.model
end

function R.update(s, item)
    local levels = s.residence
    local layout = catalog.layouts[levels.Floor]
    local root = s.house
    local all = not root or root:GetAttribute("Stage") ~= levels.Floor
    local old = root
    if all then
        root = G.new(nil, "Residence", s.plot.cf).model
        root:SetAttribute("Stage", levels.Floor)
        root:SetAttribute("Title", layout.name)
    end
    local changed
    for slot in pairs(layout.spots) do
        local prev = root:FindFirstChild(slot)
        local level = levels[slot]
        if not prev or prev:GetAttribute("Tier") ~= level then
            local model = spawnSlot(nil, s.plot.cf, layout, slot, level)
            if prev then
                prev:Destroy()
            end
            model.Parent = root
            changed = model
        end
    end
    if all then
        if old then
            old:Destroy()
        end
        root.Parent = s.fixtures
        s.house = root
        changed = root
    end
    if item and changed then
        changed:SetAttribute("UpgradeTime", workspace:GetServerTimeNow())
        changed:SetAttribute(
            "Effect",
            if all and levels.Floor == 5 or not s.nextItem then "Sky" elseif all then "Expand" else "Item"
        )
        changed:AddTag("ResidenceReveal")
    end
    return changed
end
return R
