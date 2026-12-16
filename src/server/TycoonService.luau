local G = require(script.Parent.Geometry)
local Residence = require(script.Parent.Residence)
local E = require(script.Parent.EconomyService)
local C = require(game.ReplicatedStorage.GameConfig)
local sounds = require(game.ReplicatedStorage.SoundLibrary)
local Tween = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local T = {}
local V, CF = Vector3.new, CFrame.new
local function cashText(value)
    local digits = string.format("%.0f", math.floor(value))
    local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return "$" .. grouped
end
local function label(part, txt, c)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(171, 69)
    gui.StudsOffsetWorldSpace = V(0, 4.7, 0)
    gui.MaxDistance = 55
    gui.AlwaysOnTop = true
    gui.Parent = part
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundColor3 = G.colors.graphite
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
    line.Thickness = 1.4
    return text, line
end

local function fx(parent, cf, c)
    local gem = G.new(parent, "Unlocked", cf)
    local p = gem:disc("Pulse", 0, 0.5, 0, 2.7, 0.19, c, Enum.Material.Neon)
    local spark = Instance.new("ParticleEmitter")
    spark.Color = ColorSequence.new(G.colors.champagne, G.colors.ivory)
    spark.Rate = 0
    spark.SpreadAngle = Vector2.new(45, 45)
    spark.Speed = NumberRange.new(8, 15)
    spark.Lifetime = NumberRange.new(0.35, 0.7)
    spark.Size = NumberSequence.new(0.28, 0)
    spark.Parent = p
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://" .. sounds[2].id
    sound.Volume = 0.16
    sound.PlaybackSpeed = 1.24
    sound.RollOffMaxDistance = 46
    sound.Parent = p
    sound:Play()
    task.delay(0.1, function()
        if spark.Parent then
            spark:Emit(12)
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
    g:disc("Base", 0, 0.19, 0, 3.54, 0.25, "champagne", Enum.Material.Metal)
    local ring = g:disc("Ring", 0, 0.34, 0, 3.31, 0.16, c, Enum.Material.Neon)
    g:disc("Inset", 0, 0.45, 0, 3.07, 0.12, "graphite", Enum.Material.Marble)
    local p = g:disc(name, 0, 0.52, 0, 2.72, 0.13, c, Enum.Material.SmoothPlastic)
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
    s.pad = pad(s, "Buy", cf, "sage", function()
        if s.busy or s.nextItem ~= item then
            return
        end
        if not E.purchase(s, item.id) then
            s.notify("Collect more cash at your vault")
            return
        end
        Residence.update(s, item)
        s.pad.model:Destroy()
        s.pad = nil
        fx(s.fixtures, cf, "champagne")
        s.notify(
            if not s.nextItem
                then "Sky Penthouse  •  All suites complete!"
                else item.name .. "  •  +$" .. item.income .. "/s"
        )
        buyPad(s)
        s.push()
    end)
    s.pad.text.Text = ("%s\nL%d  →  L%d\n%s"):format(item.name, item.tier - 1, item.tier, cashText(item.price))
end

function T.refresh(s)
    if not s.fixtures then
        return
    end
    s.collect.text.Text = "COLLECT CASH\n" .. cashText(s.profile.pending)
    local padInfo = s.pad
    if padInfo then
        local c = if s.profile.cash >= s.nextItem.price then G.colors.sage else G.colors.rose
        padInfo.part.Color = c
        padInfo.ring.Color = c
        padInfo.text.TextColor3 = c
        padInfo.line.Color = c
    end
    s.plot.ownerLabel.Text = "P"
        .. s.plot.index
        .. "   •   "
        .. s.player.DisplayName
        .. "   /   "
        .. C.RESIDENCES[s.residence.Floor]
end

function T.claim(s, plot)
    plot.owner = s
    plot.floor.Material = Enum.Material.Concrete
    plot.floor.Color = G.colors.limestone
    plot.sign.Enabled = false
    s.plot = plot
    local folder = Instance.new("Folder")
    folder.Name = "Fixtures"
    folder.Parent = plot.model
    s.fixtures = folder
    local plaza = G.new(folder, "Courtyard", plot.cf)
    for i = -4, 4 do
        plaza:box("Inlay", i * 10, -0.02, 0, 0.075, 0.06, 87, "beige")
        plaza:box("Inlay", 0, -0.02, i * 10, 93, 0.06, 0.075, "beige")
    end
    plaza:box("Walkway", 0, 0.01, 32, 19, 0.15, 24, "ivory", Enum.Material.Marble)
    for _, side in ipairs({ -1, 1 }) do
        plaza:box("Edge", 9.4 * side, 0.12, 32, 0.16, 0.13, 24, "champagne", Enum.Material.Metal)
        for z = 33, 39, 3 do
            plaza:beam(V(0, 0.15, z), V(side * 1.9, 0.15, z + 1.2), 0.24, "champagne", Enum.Material.Metal, 0.08)
        end
        for _, z in ipairs({ -28, -5, 18, 35 }) do
            local x = side * 39
            plaza:box("Border", x, 0.68, z, 5, 1.36, 11, "ivory", Enum.Material.Marble, true)
            plaza:box("Hedge", x, 1.58, z, 4.52, 0.68, 10.6, "sage", Enum.Material.Grass)
            plaza:plant(x, 1.8, z, 1.1)
        end
    end
    Residence.update(s)
    local vault = plaza:at(-19, 0, 21)
    vault:box("Vault", 0, 3.38, 0, 8.2, 6.76, 3.5, "natural", Enum.Material.Wood, true)
    vault:box("Face", 0, 3.38, 1.8, 7.6, 6.31, 0.27, "graphite", Enum.Material.Metal)
    vault:disc("Lock", 0, 3.38, 2.1, 2.74, 0.35, "champagne", Enum.Material.Metal, "z")
    vault:disc("Dial", 0, 3.38, 2.32, 2.49, 0.18, "graphite", Enum.Material.Metal, "z")
    local dollar = vault:sign("$", 0, 3.38, 2.49, 2.6, 3.21, "ivory", "graphite")
    dollar.Parent.CanvasSize = Vector2.new(90, 110)
    vault:box("Rim", 0, 6.84, 0, 8.42, 0.21, 3.8, "ivory", Enum.Material.Marble)
    local cf = plot.cf * CF(-19, 0, 28)
    s.collect = pad(s, "Collect", cf, "amber", function()
        if s.busy then
            return
        end
        local value = E.collect(s)
        if value > 0 then
            fx(folder, cf, "champagne")
            s.notify("+" .. cashText(value) .. " collected")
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
        cf *= CF(-19, 4, 28)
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
        s.house = nil
        s.pad = nil
        s.collect = nil
    end
end
return T
