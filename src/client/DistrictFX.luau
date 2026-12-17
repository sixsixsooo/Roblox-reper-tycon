-- Cosmetic details follow streamed surfaces, with one rate-limited update for the district.
local Collection = game:GetService("CollectionService")
local Run = game:GetService("RunService")
local mobile = game:GetService("UserInputService").TouchEnabled
local V, CF = Vector3.new, CFrame.new
local function light(parent, name, color)
    local p = Instance.new("Part")
    p.Name = name
    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.CastShadow = false
    p.Material = Enum.Material.Neon
    p.Color = color
    p.Parent = parent
    return p
end
local function spectrum(p, add)
    local bars = {}
    local count = if p.Size.X < 10 then 11 elseif mobile then 17 else 25
    local stride = p.Size.X / count
    for i = 1, count do
        bars[i] = add(light(p, "Band", p.Color))
    end
    return function(t)
        for i, b in ipairs(bars) do
            local level = 0.17 + 0.45 * math.sin(1.71 * i + t * 3.1) ^ 2 + 0.36 * math.sin(0.19 * i - t * 2.7) ^ 4
            local height = p.Size.Y * level
            b.Size = V(stride * 0.57, height, p.Size.Z)
            b.CFrame = p.CFrame * CF((i - (count + 1) / 2) * stride, (height - p.Size.Y) * 0.5, 0)
        end
    end
end
local function waterfall(p, add)
    local count = mobile and 22 or 42
    local streams = {}
    local function point(dir, r, h)
        local a = add(Instance.new("Attachment"))
        a.Position = p.CFrame:VectorToObjectSpace(dir * r + V(0, h, 0))
        a.Axis = p.CFrame:VectorToObjectSpace(dir)
        a.Parent = p
        return a
    end
    for i = 1, count do
        local angle = i * 2 * math.pi / count
        local dir = V(math.cos(angle), 0, math.sin(angle))
        local b = add(Instance.new("Beam"))
        b.Attachment0 = point(dir, 8.85, 2.38)
        b.Attachment1 = point(dir, 10.03, 0.08)
        b.Attachment1.Axis = p.CFrame:VectorToObjectSpace(-Vector3.yAxis)
        b.CurveSize0 = 0.89
        b.CurveSize1 = 1.48
        b.Segments = 6
        b.FaceCamera = true
        b.Width0 = 0.19
        b.Width1 = 0.34
        b.Color = ColorSequence.new(Color3.fromRGB(228, 255, 255), Color3.fromRGB(107, 220, 251))
        b.LightEmission = 0.58
        b.Transparency = NumberSequence.new(0.32)
        b.Parent = p
        streams[i] = b
    end
    return function(t)
        p.Reflectance = 0.16 + 0.045 * math.sin(t * 2)
        for i, b in ipairs(streams) do
            b.Width1 = 0.34 + 0.13 * math.cos(3.9 * t + i * 2.4)
            b.CurveSize0 = 0.85 + 0.22 * math.sin(t * 3 + i)
        end
    end
end
local function glints(p, add)
    local glows = {}
    for i = 1, (mobile and 4 or 9) do
        glows[i] = add(light(p, "Caustic", Color3.fromRGB(200, 245, 255)))
    end
    return function(t)
        for i, g in ipairs(glows) do
            local wave = t * 0.91 + i * 4
            g.Transparency = 0.74 + 0.25 * math.sin(wave)
            g.Size = V(p.Size.X * (0.14 + 0.09 * math.sin(wave)), 0.027, 0.058)
            g.CFrame = p.CFrame
                * CF(
                    p.Size.X * 0.35 * math.cos(i * 13 + t * 0.37),
                    p.Size.Y / 2 + 0.03,
                    p.Size.Z * 0.44 * math.sin(i * 2.5 + t * 0.26)
                )
        end
    end
end
local function bind(p, add)
    local k = p:GetAttribute("Kind")
    if k == "Fountain" then
        return waterfall(p, add)
    elseif k == "Water" then
        return glints(p, add)
    elseif k == "BarsGold" or k == "BarsViolet" then
        return spectrum(p, add)
    elseif k == "Podium" then
        local phase = p.Position.X * 0.2
        return function(t)
            p.Transparency = 0.14 + 0.12 * math.sin(2 * t + phase)
        end
    elseif k == "Jet" then
        local size, cf = p.Size, p.CFrame
        return function(t)
            local d = 0.62 * math.sin(2.4 * t + cf.X)
            p.Size = size + V(d, 0, 0)
            p.CFrame = cf * CF(d / 2, 0, 0)
        end
    end
end
return function(app)
    local active = {}
    local function remove(p)
        local item = active[p]
        if not item then
            return
        end
        for _, child in ipairs(item.parts) do
            child:Destroy()
        end
        active[p] = nil
    end
    local function register(p)
        if active[p] or not p:IsA("BasePart") or not p:IsDescendantOf(workspace) then
            return
        end
        local item = { parts = {} }
        item.step = bind(p, function(o)
            table.insert(item.parts, o)
            return o
        end)
        if item.step then
            active[p] = item
            item.step(0)
        end
    end
    Collection:GetInstanceAddedSignal("SunsetFX"):Connect(register)
    Collection:GetInstanceRemovedSignal("SunsetFX"):Connect(remove)
    for _, p in ipairs(Collection:GetTagged("SunsetFX")) do
        register(p)
    end
    local elapsed = 0
    Run.Heartbeat:Connect(function(dt)
        elapsed += dt
        local cam = workspace.CurrentCamera
        if elapsed < (mobile and 0.11 or 0.055) or not cam or not app.options.effects then
            return
        end
        elapsed = 0
        local t = os.clock()
        for p, item in pairs(active) do
            if (cam.CFrame.Position - p.Position).Magnitude < (mobile and 115 or 190) then
                item.step(t)
            end
        end
    end)
end
