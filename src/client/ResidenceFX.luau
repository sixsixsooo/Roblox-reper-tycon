-- Only newly purchased slots are tagged. Late streaming must not replay old purchases.
local Collection = game:GetService("CollectionService")
local Tween = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local gold = Color3.fromHex("FFE2AB")
local function animate(part, seconds, properties)
    Tween:Create(part, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties):Play()
end
local function wave(model, delayTime, width)
    task.delay(delayTime, function()
        if not model.Parent then
            return
        end
        local ground = model:FindFirstChild("Floor") or model.Parent:FindFirstChild("Floor")
        if not ground then
            return
        end
        local p = Instance.new("Part")
        p.Shape = Enum.PartType.Cylinder
        p.Anchored = true
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.CastShadow = false
        p.Material = Enum.Material.Neon
        p.Color = gold
        p.Transparency = 0.69
        p.Size = Vector3.new(0.08, 1, 1)
        p.CFrame = ground:GetPivot() * CFrame.new(0, 0.15, -9) * CFrame.Angles(0, 0, math.pi / 2)
        p.Parent = model
        animate(p, 1.35, { Size = Vector3.new(0.08, width, width), Transparency = 1 })
        Debris:AddItem(p, 1.5)
    end)
end
return function(app)
    local seen = setmetatable({}, { __mode = "k" })
    local function reveal(model)
        if seen[model] or not app.options.effects or not model:IsDescendantOf(workspace) then
            return
        end
        local at = model:GetAttribute("UpgradeTime")
        if not at or workspace:GetServerTimeNow() - at > 2.5 then
            return
        end
        seen[model] = true
        local mode = model:GetAttribute("Effect")
        local sky = mode == "Sky"
        local duration = if sky then 1.65 elseif mode == "Expand" then 1.14 else 0.69
        local hl = Instance.new("Highlight")
        hl.Adornee = model
        hl.DepthMode = Enum.HighlightDepthMode.Occluded
        hl.FillColor = gold
        hl.OutlineColor = gold
        hl.FillTransparency = 0.85
        hl.OutlineTransparency = 0.16
        hl.Parent = model
        animate(hl, duration, { FillTransparency = 1, OutlineTransparency = 1 })
        Debris:AddItem(hl, duration + 0.05)
        for _, p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") and p.Transparency < 1 then
                p.LocalTransparencyModifier = 1
                animate(p, duration * 0.87, { LocalTransparencyModifier = 0 })
            end
        end
        if mode ~= "Item" then
            wave(model, 0, 61)
        end
        if sky then
            wave(model, 0.48, 78)
            local target = model:FindFirstChildWhichIsA("MeshPart", true)
            if target then
                local burst = Instance.new("ParticleEmitter")
                burst.Rate = 0
                burst.Color = ColorSequence.new(gold, Color3.new(1, 1, 1))
                burst.Size = NumberSequence.new(0.37, 0)
                burst.Lifetime = NumberRange.new(1, 2.1)
                burst.Speed = NumberRange.new(7, 14)
                burst.SpreadAngle = Vector2.new(44, 44)
                burst.LightEmission = 0.65
                burst.Parent = target
                burst:Emit(44)
                Debris:AddItem(burst, 2.25)
            end
        end
    end
    Collection:GetInstanceAddedSignal("ResidenceReveal"):Connect(function(model)
        task.defer(reveal, model)
    end)
end
