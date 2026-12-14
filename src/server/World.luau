local Config = require(game.ReplicatedStorage.GameConfig)

local World = {}
local plots = {}

local function part(parent, name, size, position, color, material)
    local object = Instance.new("Part")
    object.Name = name
    object.Anchored = true
    object.Size = size
    object.Position = position
    object.Color = color
    object.Material = material or Enum.Material.SmoothPlastic
    object.TopSurface = Enum.SurfaceType.Smooth
    object.BottomSurface = Enum.SurfaceType.Smooth
    object.Parent = parent
    return object
end

local function label(parent, text, size, offset)
    local gui = Instance.new("BillboardGui")
    gui.Name = "Label"
    gui.Size = size or UDim2.fromOffset(250, 70)
    gui.StudsOffset = offset or Vector3.new(0, 3, 0)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 130
    gui.Parent = parent
    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "Text"
    textLabel.Size = UDim2.fromScale(1, 1)
    textLabel.BackgroundTransparency = 1
    textLabel.TextScaled = true
    textLabel.Font = Enum.Font.GothamBlack
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.TextStrokeTransparency = 0.35
    textLabel.Text = text
    textLabel.Parent = gui
    return textLabel
end

local function addFixture(parent, origin, item)
    local model = Instance.new("Model")
    model.Name = item.id
    model.Parent = parent
    local p = function(name, size, offset, color, material)
        return part(model, name, size, origin + offset, color, material)
    end
    if item.id == "mic" then
        p("Stand", Vector3.new(0.35, 5, 0.35), Vector3.new(-15, 2.8, 0), Color3.fromRGB(42, 44, 58), Enum.Material.Metal)
        p("Microphone", Vector3.new(0.9, 1.4, 0.9), Vector3.new(-15, 5.7, 0), item.color, Enum.Material.Metal)
    elseif item.id == "desk" then
        p("Desk", Vector3.new(9, 2.6, 4), Vector3.new(-4, 1.8, -9), Color3.fromRGB(54, 43, 74), Enum.Material.Wood)
        p("Mixer", Vector3.new(6, 0.35, 2.5), Vector3.new(-4, 3.3, -9), item.color, Enum.Material.Metal)
        p("Screen", Vector3.new(3.5, 2.5, 0.3), Vector3.new(-4, 5, -10), Color3.fromRGB(41, 207, 240), Enum.Material.Neon)
    elseif item.id == "booth" then
        p("BoothFloor", Vector3.new(10, 0.3, 10), Vector3.new(11, 0.7, -8), item.color, Enum.Material.Neon)
        p("BoothWall", Vector3.new(0.4, 8, 10), Vector3.new(16, 4.5, -8), Color3.fromRGB(70, 56, 90), Enum.Material.Glass)
        p("BoothBack", Vector3.new(10, 8, 0.4), Vector3.new(11, 4.5, -13), Color3.fromRGB(70, 56, 90), Enum.Material.Glass)
    elseif item.id == "speakers" then
        for _, x in ipairs({ -13, -2 }) do
            p("Speaker", Vector3.new(3, 6, 2), Vector3.new(x, 3.5, -14), Color3.fromRGB(30, 31, 42), Enum.Material.Metal)
            p("Cone", Vector3.new(1.7, 1.7, 0.3), Vector3.new(x, 3.2, -12.8), item.color, Enum.Material.Neon)
        end
    elseif item.id == "lights" then
        for _, x in ipairs({ -17, 0, 17 }) do
            p("LightBar", Vector3.new(0.4, 8, 0.4), Vector3.new(x, 4.5, 15), item.color, Enum.Material.Neon)
        end
    elseif item.id == "stage" then
        p("Stage", Vector3.new(28, 2, 12), Vector3.new(0, 1.5, 12), Color3.fromRGB(46, 37, 65), Enum.Material.Metal)
        p("StageGlow", Vector3.new(28, 0.4, 1), Vector3.new(0, 2.7, 6), item.color, Enum.Material.Neon)
        p("Backdrop", Vector3.new(28, 12, 0.8), Vector3.new(0, 7.5, 18), Color3.fromRGB(37, 31, 58), Enum.Material.SmoothPlastic)
    end
    return model
end

function World.Build(onPurchase)
    local old = workspace:FindFirstChild("RapperTycoonWorld")
    if old then old:Destroy() end
    local root = Instance.new("Folder")
    root.Name = "RapperTycoonWorld"
    root.Parent = workspace

    part(root, "CentralPlaza", Vector3.new(380, 1, 230), Vector3.new(0, -0.5, 0), Color3.fromRGB(30, 29, 49), Enum.Material.Slate)
    part(root, "PlazaGlow", Vector3.new(8, 0.15, 230), Vector3.new(0, 0.08, 0), Color3.fromRGB(152, 72, 255), Enum.Material.Neon)
    local title = part(root, "CentralSign", Vector3.new(28, 10, 1), Vector3.new(0, 10, 0), Color3.fromRGB(55, 39, 84), Enum.Material.Neon)
    label(title, "RAPPER TYCOON", UDim2.fromOffset(400, 90), Vector3.new(0, 1, 0))

    local positions = {
        Vector3.new(-150, 0, -63), Vector3.new(-50, 0, -63),
        Vector3.new(50, 0, -63), Vector3.new(150, 0, -63),
        Vector3.new(-150, 0, 63), Vector3.new(-50, 0, 63),
        Vector3.new(50, 0, 63), Vector3.new(150, 0, 63),
    }
    table.clear(plots)
    for index, origin in ipairs(positions) do
        local model = Instance.new("Model")
        model.Name = "StudioPlot" .. index
        model.Parent = root
        part(model, "Floor", Vector3.new(54, 1, 54), origin + Vector3.new(0, 0, 0), Color3.fromRGB(49, 43, 68), Enum.Material.SmoothPlastic)
        part(model, "BackWall", Vector3.new(54, 15, 1), origin + Vector3.new(0, 8, -26), Color3.fromRGB(72, 53, 105))
        part(model, "LeftWall", Vector3.new(1, 15, 54), origin + Vector3.new(-26, 8, 0), Color3.fromRGB(72, 53, 105))
        part(model, "RightWall", Vector3.new(1, 15, 54), origin + Vector3.new(26, 8, 0), Color3.fromRGB(72, 53, 105))
        part(model, "RoofTrim", Vector3.new(54, 1, 1), origin + Vector3.new(0, 15.5, 26), Color3.fromRGB(166, 84, 255), Enum.Material.Neon)
        local sign = part(model, "OwnerSign", Vector3.new(23, 5, 1), origin + Vector3.new(0, 11, 26), Color3.fromRGB(41, 34, 65), Enum.Material.Neon)
        sign.Transparency = 1
        sign.CanCollide = false
        local ownerLabel = label(sign, "AVAILABLE STUDIO", UDim2.fromOffset(320, 55), Vector3.new(0, 1.5, 0))
        local spawn = Instance.new("SpawnLocation")
        spawn.Name = "PlotSpawn"
        spawn.Anchored = true
        spawn.Size = Vector3.new(6, 1, 6)
        spawn.Position = origin + Vector3.new(0, 1, 19)
        spawn.Transparency = 1
        spawn.Neutral = true
        spawn.Parent = model
        local fixtures = Instance.new("Folder")
        fixtures.Name = "Fixtures"
        fixtures.Parent = model
        local fixtureModels = {}
        for upgradeIndex, upgrade in ipairs(Config.UPGRADES) do
            local pad = part(model, "Buy_" .. upgrade.id, Vector3.new(7, 0.5, 7), origin + Vector3.new(-20 + ((upgradeIndex - 1) % 3) * 20, 0.8, 3 + math.floor((upgradeIndex - 1) / 3) * 9), upgrade.color, Enum.Material.Neon)
            label(pad, upgrade.name .. "\n$" .. upgrade.price, UDim2.fromOffset(160, 60), Vector3.new(0, 2.7, 0))
            local prompt = Instance.new("ProximityPrompt")
            prompt.ActionText = "Buy $" .. upgrade.price
            prompt.ObjectText = upgrade.name
            prompt.HoldDuration = 0.2
            prompt.MaxActivationDistance = 12
            prompt.Parent = pad
            prompt.Triggered:Connect(function(player)
                onPurchase(player, index, upgrade.id)
            end)
            fixtureModels[upgrade.id] = addFixture(fixtures, origin, upgrade)
        end
        plots[index] = { model = model, origin = origin, spawn = spawn, ownerLabel = ownerLabel, fixtures = fixtureModels, ownerId = nil }
    end
    return plots
end

function World.GetPlots()
    return plots
end

function World.SetOwner(index, player)
    local plot = plots[index]
    if not plot then return end
    plot.ownerId = player and player.UserId or nil
    plot.ownerLabel.Text = player and (player.DisplayName .. "'S STUDIO") or "AVAILABLE STUDIO"
end

function World.SetUpgrades(index, owned)
    local plot = plots[index]
    if not plot then return end
    for id, model in pairs(plot.fixtures) do
        local visible = owned[id] == true
        for _, descendant in ipairs(model:GetDescendants()) do
            if descendant:IsA("BasePart") then
                descendant.Transparency = visible and 0 or 1
                descendant.CanCollide = visible
            end
        end
    end
end

return World
