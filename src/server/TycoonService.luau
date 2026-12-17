local G = require(script.Parent.Geometry)
local Residence = require(script.Parent.Residence)
local Outdoors = require(script.Parent.PlotVisualService)
local MapConfig = require(script.Parent.MapConfig)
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

local function gardenPad(s)
    if s.gardenPad then
        return
    end
    local offer = C.LANDSCAPE[s.nextGarden]
    if not offer then
        return
    end
    local cf = s.plot.cf * CF(32, 0, 28)
    s.gardenPad = pad(s, "Garden", cf, "champagne", function()
        if s.busy or C.LANDSCAPE[s.nextGarden] ~= offer then
            return
        end
        if not E.purchase(s, offer.id) then
            s.notify("Collect more cash at your vault")
            return
        end
        s.gardenPad.model:Destroy()
        s.gardenPad = nil
        Outdoors.refresh(s, offer)
        fx(s.fixtures, cf, "champagne")
        s.notify(offer.name .. "   •   Courtyard upgraded")
        gardenPad(s)
        s.push()
    end)
    s.gardenPad.text.Text = ("GARDEN  •  OPTIONAL\n%s\n%s"):format(offer.name, cashText(offer.price))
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
        if item.slot == "Floor" then
            Outdoors.refresh(s, item)
            gardenPad(s)
        end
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
    local function paint(padInfo, offer, color)
        if not padInfo or not offer then
            return
        end
        local c = if s.profile.cash >= offer.price then color else G.colors.rose
        padInfo.part.Color = c
        padInfo.ring.Color = c
        padInfo.text.TextColor3 = c
        padInfo.line.Color = c
    end
    paint(s.pad, s.nextItem, G.colors.sage)
    paint(s.gardenPad, C.LANDSCAPE[s.nextGarden], G.colors.champagne)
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
    Outdoors.refresh(s)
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
    gardenPad(s)
    T.refresh(s)
end

function T.travel(s, target)
    local char = s.player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        return
    end
    local cf = s.plot.cf
    if target == "Plaza" then
        cf = CF(0, C.DISTRICT_Y + 4, C.PLAZA_Z)
    elseif target == "Garden" then
        cf *= CF(32, 4, 32.25)
    elseif target == "TalentHub" or target == "Records" or target == "Stage" or target == "Boutique" then
        local pos = MapConfig.venues[target]
        -- Land in prompt range, with a clear view of the booth or shop entrance.
        local offset = if target == "Stage" then 6 elseif target == "TalentHub" then 28 else 22
        cf = CF(pos[1], C.DISTRICT_Y + (target == "Stage" and 7 or 4), pos[2] + offset)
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
        plot.floor.Color = Color3.fromHex("79A365")
        plot.floor.Material = Enum.Material.Grass
        plot.sign.Enabled = true
        plot.ownerLabel.Text = "P" .. plot.index .. "   •   AVAILABLE"
        s.fixtures:Destroy()
        s.fixtures = nil
        s.house = nil
        s.landscape = nil
        s.gardenPad = nil
        s.pad = nil
        s.collect = nil
    end
end
return T
