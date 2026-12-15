local G = require(script.Parent.Geometry)
local Factory = require(script.Parent.ModelFactory)
local E = require(script.Parent.EconomyService)
local C = require(game.ReplicatedStorage.GameConfig)
local sounds = require(game.ReplicatedStorage.SoundLibrary)
local Tween = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local T = {}
local V, CF = Vector3.new, CFrame.new
local function label(part, txt, c)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(168, 55)
    gui.StudsOffsetWorldSpace = V(0, 4.7, 0)
    gui.MaxDistance = 68
    gui.AlwaysOnTop = true
    gui.Parent = part
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundColor3 = G.colors.ink
    text.BackgroundTransparency = 0.11
    text.Font = Enum.Font.GothamBlack
    text.TextSize = 15
    text.TextColor3 = G.colors[c]
    text.Text = txt
    text.Parent = gui
    Instance.new("UICorner", text).CornerRadius = UDim.new(0, 12)
    local line = Instance.new("UIStroke", text)
    line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    line.Color = G.colors[c]
    line.Thickness = 2
    return text, line
end

local function fx(parent, cf, c)
    local gem = G.new(parent, "Unlocked", cf)
    local p = gem:disc("Pulse", 0, 0.5, 0, 2.7, 0.19, c, Enum.Material.Neon)
    local spark = Instance.new("ParticleEmitter")
    spark.Color = ColorSequence.new(p.Color, G.colors.white)
    spark.Rate = 0
    spark.SpreadAngle = Vector2.new(45, 45)
    spark.Speed = NumberRange.new(8, 15)
    spark.Lifetime = NumberRange.new(0.35, 0.7)
    spark.Size = NumberSequence.new(0.64, 0)
    spark.Parent = p
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://" .. sounds[2].id
    sound.Volume = 0.32
    sound.PlaybackSpeed = 1.65
    sound.RollOffMaxDistance = 46
    sound.Parent = p
    sound:Play()
    task.delay(0.1, function()
        if spark.Parent then
            spark:Emit(22)
        end
    end)
    Tween:Create(p, TweenInfo.new(0.55), { Transparency = 1, Size = V(0.13, 13, 13) }):Play()
    Debris:AddItem(gem.model, 1.4)
end

local PAD_RANGE = 6
local function near(s, p)
    local char = s.player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 or s.closing then
        return false
    end
    local d = root.CFrame.Position - p.CFrame.Position
    return d.Magnitude <= PAD_RANGE + 0.35
end

local function pad(s, name, cf, c, callback)
    local g = G.new(s.fixtures, name, cf)
    g:disc("Base", 0, 0.19, 0, 3.54, 0.25, "ink", Enum.Material.Metal)
    local ring = g:disc("Ring", 0, 0.34, 0, 3.36, 0.21, c, Enum.Material.Neon)
    g:disc("Inset", 0, 0.47, 0, 2.87, 0.1, "plum")
    local p = g:disc(name, 0, 0.55, 0, 1.98, 0.15, c, Enum.Material.Neon)
    local txt, line = label(p, "", c)
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = name
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = PAD_RANGE
    prompt.UIOffset = Vector2.new(0, 24)
    prompt.Parent = p
    local function trigger(player)
        if player ~= s.player or s.plot.owner ~= s or not p.Parent or not near(s, p) then
            return
        end
        local now = os.clock()
        if now < (s.timers[name] or 0) then
            return
        end
        s.timers[name] = now + 0.65
        callback()
    end
    p.CanTouch = true
    p.Touched:Connect(function(hit)
        if hit.Parent == s.player.Character then
            trigger(s.player)
        end
    end)
    prompt.Triggered:Connect(trigger)
    return { model = g.model, part = p, ring = ring, text = txt, line = line, cf = cf }
end

local function buyPad(s)
    local item = s.nextItem
    if not item then
        return
    end
    local cf = s.plot.cf * CF(item.padX, 0, item.padZ)
    s.pad = pad(s, "Buy", cf, "lime", function()
        if s.busy or s.nextItem ~= item then
            return
        end
        if not E.purchase(s, item.id) then
            s.notify("Collect more cash at your vault")
            return
        end
        local model = Factory.create(s.fixtures, s.plot.cf, item)
        for _, p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") then
                local goal = p.CFrame
                p.CFrame = goal + V(0, 2.6, 0)
                Tween:Create(p, TweenInfo.new(0.4, Enum.EasingStyle.Back), { CFrame = goal }):Play()
            end
        end
        s.pad.model:Destroy()
        s.pad = nil
        fx(s.fixtures, cf, "lime")
        s.notify(item.name .. "  •  +$" .. item.income .. "/s")
        buyPad(s)
        s.push()
    end)
    s.pad.text.Text = item.name .. "\n$" .. item.price
end

function T.refresh(s)
    if not s.fixtures then
        return
    end
    s.collect.text.Text = "COLLECT CASH\n$" .. math.floor(s.profile.pending)
    local padInfo = s.pad
    if padInfo then
        local c = if s.profile.cash >= s.nextItem.price then G.colors.lime else G.colors.coral
        padInfo.part.Color = c
        padInfo.ring.Color = c
        padInfo.text.TextColor3 = c
        padInfo.line.Color = c
    end
    s.plot.ownerLabel.Text = "P" .. s.plot.index .. "   •   " .. s.player.DisplayName .. "   /   LV " .. s.level
end

function T.claim(s, plot)
    plot.owner = s
    plot.floor.Material = Enum.Material.Concrete
    plot.floor.Color = G.colors.steel
    plot.sign.Enabled = false
    s.plot = plot
    local folder = Instance.new("Folder")
    folder.Name = "Fixtures"
    folder.Parent = plot.model
    s.fixtures = folder
    local plaza = G.new(folder, "Courtyard", plot.cf)
    for i = -4, 4 do
        plaza:box("Inlay", i * 10, -0.02, 0, 0.11, 0.06, 87, "panel")
        plaza:box("Inlay", 0, -0.02, i * 10, 93, 0.06, 0.11, "panel")
    end
    plaza:box("Walkway", 0, 0.01, 29, 18, 0.15, 30, "plum", Enum.Material.Marble)
    for _, side in ipairs({ -1, 1 }) do
        plaza:box("Edge", 8.8 * side, 0.12, 29, 0.22, 0.2, 30, "pink", Enum.Material.Neon)
        plaza:plant(side * 7, 0.12, 17, 1)
        for z = 31, 39, 4 do
            plaza:beam(V(0, 0.15, z), V(side * 2.35, 0.15, z + 1.6), 0.4, "gold", Enum.Material.Neon, 0.08)
        end
    end
    for _, item in ipairs(C.UPGRADES) do
        if s.profile.owned[item.id] then
            Factory.create(folder, plot.cf, item)
        end
    end
    Factory.collector(folder, plot.cf * CF(0, 0, 18))
    local cf = plot.cf * CF(0, 0, 25)
    s.collect = pad(s, "Collect", cf, "gold", function()
        if s.busy then
            return
        end
        local value = E.collect(s)
        if value > 0 then
            fx(folder, cf, "gold")
            s.notify("+$" .. value .. " collected")
            s.push()
        end
    end)
    buyPad(s)
    T.refresh(s)
end

function T.travel(s, target)
    local char = s.player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        return
    end
    local cf = s.plot.cf
    if target == "Plaza" then
        cf = CF(0, 9, 24)
    elseif target == "Vault" then
        cf *= CF(0, 4, 25)
    elseif target == "Build" and s.nextItem then
        cf *= CF(s.nextItem.padX, 4, s.nextItem.padZ + 4.25)
    else
        cf *= CF(0, 4, 37)
    end
    char:PivotTo(cf)
end

function T.release(s)
    local plot = s.plot
    if plot and plot.owner == s then
        plot.owner = nil
        plot.floor.Color = G.colors.lawn
        plot.floor.Material = Enum.Material.Grass
        plot.sign.Enabled = true
        plot.ownerLabel.Text = "P" .. plot.index .. "   •   AVAILABLE"
        s.fixtures:Destroy()
        s.fixtures = nil
    end
end
return T
