-- Run from project root with lune run tools/check.luau [rojo-place.rbxl output.rbxl]
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")
local args = require("@lune/process").args
local game = if args[1] then roblox.deserializePlace(fs.readFile(args[1])) else roblox.Instance.new("DataModel")
local world = game:GetService("Workspace")
local lighting = game:GetService("Lighting")
local rng = Random
    or {
        new = function(seed)
            math.randomseed(seed)
            return {
                NextInteger = function(_, lo, hi)
                    return math.random(lo, hi)
                end,
            }
        end,
    }
local modules = {}
local tasks = {
    wait = require("@lune/task").wait,
    delay = function(_, fn)
        fn()
    end,
    spawn = function(fn, ...)
        fn(...)
    end,
    defer = function(fn)
        fn()
    end,
}
local services = {
    RunService = {
        IsStudio = function()
            return true
        end,
    },
    TextService = {
        FilterStringAsync = function()
            error("offline")
        end,
    },
    TweenService = {
        Create = function()
            return { Play = function() end }
        end,
    },
    Debris = { AddItem = function() end },
    SoundService = game:GetService("SoundService"),
}
local storage = setmetatable({
    WaitForChild = function(_, name)
        return name
    end,
}, {
    __index = function(_, k)
        return k
    end,
})
services.ReplicatedStorage = storage
local function use(name)
    if modules[name] then
        return modules[name]
    end
    local path = "src/"
        .. (if fs.isFile("src/shared/" .. name .. ".luau")
            then "shared/"
            elseif fs.isFile("src/client/" .. name .. ".luau") then "client/"
            else "server/")
        .. name
        .. ".luau"
    local names = setmetatable({}, {
        __index = function(_, k)
            return k
        end,
    })
    local env = table.clone(roblox)
    env.Random = rng
    env.script = { Parent = names }
    env.game = {
        GameId = 0,
        ReplicatedStorage = storage,
        Players = services.Players,
        GetService = function(_, k)
            return services[k]
        end,
    }
    env.task = tasks
    env.workspace = world
    env.TweenInfo = { new = function() end }
    env.DateTime = {
        now = function()
            return { UnixTimestampMillis = os.time() * 1000 }
        end,
    }
    env.require = use
    modules[name] = luau.load(fs.readFile(path), { debugName = path, environment = env })()
    return modules[name]
end
local map = use("MapBuilder")
local cfg = use("GameConfig")
local factory = use("ModelFactory")
local first = map.build(world, lighting)
local count = #first.root:GetDescendants()
local city = map.build(world, lighting)
assert(#city.root:GetDescendants() == count and #city.plots == 8)
local ids = {}
local full = roblox.Instance.new("Folder")
for i, upgrade in ipairs(cfg.UPGRADES) do
    assert(not ids[upgrade.id] and (i == 1 or ids[upgrade.requires]))
    ids[upgrade.id] = true
    local model = factory.create(full, city.plots[1].cf, upgrade)
    assert(#model:GetDescendants() >= 4, upgrade.id)
end
factory.collector(full, city.plots[1].cf)
for _, group in ipairs({ city.root, full }) do
    for _, p in ipairs(group:GetDescendants()) do
        if p:IsA("BasePart") then
            local pos = p.CFrame.Position
            assert(pos.Magnitude < 500 and p.Anchored and p.Size.Magnitude > 0, p.Name)
        end
    end
end
print("Map instances", count, "Full plot equipment", #full:GetDescendants(), "Purchases", #cfg.UPGRADES)
if args[2] then
    local camera = roblox.Instance.new("Camera")
    camera.CFrame = roblox.CFrame.lookAt(roblox.Vector3.new(0, 354, 355), roblox.Vector3.new(0, 4, -21))
    camera.Focus = roblox.CFrame.new(0, 4, 0)
    camera.Parent = world
    world.CurrentCamera = camera
    world.StreamingEnabled = true
    world.StreamingMinRadius = 128
    world.StreamingTargetRadius = 384
    for _, path in ipairs(fs.readDir("src/server")) do
        if path:match("luau$") then
            assert(game:GetService("ServerScriptService"):FindFirstChild(path:split(".")[1]), path)
        end
    end
    local data = roblox.serializePlace(game)
    assert(roblox.deserializePlace(data):GetService("Workspace"):FindFirstChild("RapperTycoonWorld"))
    fs.writeFile(args[2], data)
end

local E, D, I, R, H =
    use("EconomyService"), use("DataService"), use("InventoryService"), use("RatingService"), use("ChartService")
local old = D.normalize({
    cash = 18293,
    owned = { stage = true, mic = true },
    fame = 33,
    receipts = { "paid" },
    trackIds = { "123_456_789" },
    custom = "kept",
})
assert(
    old.cash == 18293
        and old.owned.mic
        and old.owned.stage
        and old.trackIds[1] == "123_456_789"
        and old.receipts[1] == "paid"
        and old.custom == "kept"
)
local function session(id)
    local s = {
        player = { UserId = id, DisplayName = "Artist" .. id },
        profile = D.normalize(),
        hype = 0,
        ratings = 0,
        volatile = true,
        notify = function() end,
        heard = {},
        offered = {},
        timers = {},
    }
    I.refresh(s)
    E.refresh(s)
    return s
end
local s = session(133)
local time = 0
for i, it in ipairs(cfg.UPGRADES) do
    assert(s.nextItem == it and not E.purchase(s, "unknown"))
    if s.profile.cash < it.price then
        assert(not E.purchase(s, it.id))
        local waitTime = math.ceil((it.price - s.profile.cash) / s.income)
        E.tick(s, waitTime)
        time += waitTime
        local before = s.profile.cash
        local amount = E.collect(s)
        assert(E.collect(s) == 0 and amount > 0 and before + amount == s.profile.cash)
    end
    assert(E.purchase(s, it.id) and not E.purchase(s, it.id))
    I.claim(s, "build")
    I.claim(s, "build")
end
I.refresh(s)
assert(s.gearCount == 8 and not s.nextItem and s.level == 8 and s.count == 48)
print("Empire from $100 without gear, beats or paid products:", time, "earning seconds")
for _, h in ipairs({ 0, 1, 80, 500 }) do
    s.hype = h
    E.refresh(s)
    assert(s.income == s.base * (1 + math.min(h * 0.025, 2)))
    local odds, rare = I.odds(h)
    local sum = 0
    for _, v in ipairs(odds) do
        sum += v
    end
    assert(math.abs(sum - 100) < 0.0001 and (h == 0 or rare > 20))
end

local notes = {}
for i = 1, 4 do
    notes[i] = table.create(16, false)
    notes[i][i] = true
end
local author, listener = session(900), session(901)
H.publish(author, { bpm = 0 / 0, title = "invalid", pattern = notes })
assert(#author.profile.trackIds == 0)
H.publish(author, { bpm = 120, title = "valid", pattern = notes })
local t = H.list(listener, "new")[1]
assert(t.bpm == 120 and t.pattern[3][3] and #H.list(author, "mine") == 1)
author.profile.cash = 5000
H.promote(author, t.id)
H.promote(author, t.id)
assert(author.profile.cash == 2500 and #H.list(listener, "promoted") == 1)
author.listening = { id = t.id, at = -10 }
assert(not R.allowed(author, t, 5, 10))
listener.listening = { id = t.id, at = 0 }
assert(not R.allowed(listener, t, 4, 7) and not R.allowed(listener, t, 0 / 0, 9))
for i = 1, 2 do
    listener.listening = { id = t.id, at = os.clock() - 10 }
    H.vote(listener, { id = t.id, stars = 5 })
end
H.refresh(author)
assert(author.hype == 2 and author.ratings == 1 and listener.profile.cash == 100 + cfg.CHART.reward)
assert(
    H.list(listener, "top")[1].voteCount == 1
        and H.list(listener, "artists")[1].artistHype == 2
        and #H.list(listener, "trending") == 1
)
local pair = {}
for i = 1, cfg.CHART.pairCap do
    assert(R.reserve(pair, i))
end
assert(not R.reserve(pair, 1000))
print("Profiles, economy, collection, promotion, HYPE and vote limits passed")

-- Drive Roblox callbacks against real offline instances. No emulation of physics, rendering or network.
local hooks = {}
local function signal(instance, key)
    hooks[instance] = hooks[instance] or {}
    return {
        Connect = function(_, callback)
            hooks[instance][key] = callback
        end,
    }
end
for _, k in ipairs({
    "Activated",
    "MouseEnter",
    "MouseLeave",
    "InputBegan",
    "InputEnded",
    "Changed",
    "Triggered",
    "Touched",
}) do
    roblox.implementProperty("Instance", k, function(obj)
        return signal(obj, k)
    end)
end
roblox.implementMethod("Instance", "GetPropertyChangedSignal", signal)
roblox.implementMethod("Instance", "WaitForChild", function(obj, key)
    return obj:FindFirstChild(key)
end)
roblox.implementMethod("Sound", "Play", function() end)
roblox.implementMethod("Sound", "Stop", function() end)
roblox.implementMethod("ParticleEmitter", "Emit", function() end)
local T = use("TycoonService")
local buyer = session(205)
local char = roblox.Instance.new("Model")
buyer.player.Character = char
local root = roblox.Instance.new("Part")
root.CFrame = roblox.CFrame.new()
root.Name = "HumanoidRootPart"
root.Parent = char
local hum = roblox.Instance.new("Humanoid")
hum.Health = 100
hum.Parent = char
buyer.push = function()
    T.refresh(buyer)
end
T.claim(buyer, city.plots[2])
local function press(p, player)
    local prompt = p.part:FindFirstChildOfClass("ProximityPrompt")
    hooks[prompt].Triggered(player)
end
press(buyer.pad, buyer.player)
assert(buyer.count == 0, "Out of range purchase")
roblox.implementMethod("Model", "PivotTo", function(model, target)
    assert(model == char)
    root.CFrame = target
end)
T.travel(buyer, "Build")
press(buyer.pad, author.player)
assert(buyer.count == 0, "Foreign purchase")
press(buyer.pad, buyer.player)
assert(buyer.count == 1 and buyer.profile.owned.bed and buyer.profile.cash == 50)
E.tick(buyer, 10)
root.CFrame = buyer.collect.part.CFrame
press(buyer.collect, buyer.player)
assert(buyer.profile.cash == 140 and buyer.profile.pending == 0)
T.release(buyer)
assert(not city.plots[2].owner and not city.plots[2].model:FindFirstChild("Fixtures"))
print("Plot distance, owner, first purchase, collection and release passed")

local viewport = roblox.Vector2.new(1440, 900)
local create = use("UI").new
use("UI").new = function(kind, ...)
    local object = create(kind, ...)
    if kind == "ScreenGui" then
        object.AbsoluteSize = viewport
    end
    return object
end
local pg = roblox.Instance.new("PlayerGui")
services.Players = { LocalPlayer = {
    UserId = listener.player.UserId,
    WaitForChild = function()
        return pg
    end,
} }
services.RunService.BindToRenderStep = function() end
services.RunService.UnbindFromRenderStep = function() end
services.ProximityPromptService = { PromptTriggered = signal(pg, "trigger") }
services.UserInputService = { InputBegan = signal(pg, "input") }
local music = roblox.Instance.new("SoundGroup")
music.Name = "RapMusic"
music.Parent = services.SoundService
if not world.CurrentCamera then
    local cam = roblox.Instance.new("Camera")
    cam.Parent = world
    world.CurrentCamera = cam
end
local app = {
    pages = table.clone(use("Social")),
    options = { effects = true, music = true, smooth = true },
    send = function() end,
    query = {
        InvokeServer = function(_, mode)
            return H.list(listener, mode)
        end,
    },
    state = {
        cash = 100,
        income = 5,
        fame = 0,
        level = 1,
        hype = 0,
        tracks = 0,
        ratings = 0,
        plotIndex = 1,
        nextIndex = 1,
        count = 0,
        pending = 0,
        gearCount = 0,
        inventory = buyer.inventory,
        gearBonus = 0,
        baseRare = 20,
        rare = 20,
        fanBonus = 0,
        bonus = 0,
        volatile = true,
        waitSeconds = 60,
    },
}
app.pages.Shop = use("Shop")
use("BeatLab")(app)
use("UIController").start(app)
local gui = pg:FindFirstChild("RapperTycoonUI")
local function clickPlay()
    for _, obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("TextButton") and obj.Text:find("PLAY") then
            hooks[obj].Activated()
            return
        end
    end
    error("No Play button")
end
clickPlay()
for _, dims in ipairs({ { 1440, 900 }, { 375, 700 }, { 812, 330 }, { 1024, 728 } }) do
    viewport = roblox.Vector2.new(unpack(dims))
    gui.AbsoluteSize = viewport
    hooks[gui].AbsoluteSize()
    for _, name in ipairs({ "Tycoon", "Charts", "Studio", "Shop", "Inventory", "Rewards", "Settings" }) do
        app.open(name)
        local body = gui:FindFirstChild("Content", true)
        assert(body and #body:GetChildren() > 0, name)
        for _, child in ipairs(body:GetDescendants()) do
            if child:IsA("GuiObject") then
                local sz = child.Size
                assert(sz.X.Offset >= 0 and sz.Y.Offset >= 0, name .. " negative size")
            end
        end
    end
end
print("Built 7 panels at 4 viewport sizes using offline UI instances")

-- Exercise the persistent path against a private UpdateAsync double, never a Roblox store.
local saved = nil
local token = 0
services.HttpService = {
    GenerateGUID = function()
        token += 1
        return tostring(token)
    end,
}
local profiles = {
    UpdateAsync = function(_, key, fn)
        assert(key == "205")
        local nextValue = fn(saved)
        if nextValue then
            saved = nextValue
        end
        return nextValue
    end,
}
services.DataStoreService = {
    GetDataStore = function(_, name)
        assert(name == "RapperProfiles_v1")
        return profiles
    end,
}
cfg.IS_STAGING = true
modules.DataService = nil
local persistent = use("DataService")
local test = persistent.open(buyer.player)
assert(not test.volatile and not persistent.open(buyer.player), "Concurrent load was allowed")
test.profile.cash = 80
test.profile.pending = 500
assert(persistent.receipt(test, "abc") and persistent.receipt(test, "abc"))
assert(persistent.save(test, true))
test = persistent.open(buyer.player)
assert(test.profile.cash == 10080 and test.profile.pending == 500 and #test.profile.receipts == 1)
assert(persistent.receipt(test, "abc") and test.profile.cash == 10080)
assert(persistent.save(test, true))
saved.version = 99
assert(not persistent.open(buyer.player) and saved.version == 99)
print("Profile lease, duplicate receipt, rejoin and future schema guard passed")
