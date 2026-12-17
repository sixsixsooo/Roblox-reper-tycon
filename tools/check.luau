-- Run from project root with lune run tools/check.luau [rojo-place.rbxl output.rbxl]
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")
local args = require("@lune/process").args
local game = if args[1] then roblox.deserializePlace(fs.readFile(args[1])) else roblox.Instance.new("DataModel")
local world = game:GetService("Workspace")
local lighting = game:GetService("Lighting")
local serde = require("@lune/serde")
local manifest = serde.decode("json", fs.readFile("ASSET_MANIFEST.json"))
local imported = serde.decode("json", fs.readFile("assets/residence/roblox.json"))
assert(manifest.version == imported.version, "Blender catalog and imported kit revisions differ")
assert(not game:GetService("ServerScriptService"):FindFirstChild("ResidenceQA"), "Remove temporary QA scripts before packaging")
local kit = game:GetService("ServerScriptService"):FindFirstChild("ResidenceKit")
    or roblox.deserializeModel(fs.readFile("src/server/ResidenceKit.rbxmx"))[1]
assert(#kit:GetChildren()==65)
local server = game:GetService("ServerScriptService")
assert(not server:FindFirstChild("DistrictQA") and not server:FindFirstChild("DistrictTour"))
assert(not game:GetService("StarterPlayer"):FindFirstChild("DistrictQA",true))
local district = server:FindFirstChild("DistrictKit")
    or roblox.deserializeModel(fs.readFile("src/server/DistrictKit.rbxmx"))[1]
local districtIds = serde.decode("json",fs.readFile("assets/district/roblox.json"))
local districtInfo = serde.decode("json",fs.readFile("assets/district/manifest.json"))
assert(districtInfo.version==districtIds.version and #district:GetChildren()==30)
assert(manifest.district.version==districtIds.version and manifest.district.count==30)
local seen={}
for _,mesh in ipairs(district:GetChildren()) do
    local sa=mesh:FindFirstChildOfClass("SurfaceAppearance")
    assert(mesh.MeshId==districtIds.meshes[mesh.Name] and not seen[mesh.MeshId] and sa,mesh.Name)
    seen[mesh.MeshId]=true
    for k,id in pairs(districtIds.maps) do assert(sa[k]==id,k) end
    assert((mesh.Size-roblox.Vector3.new(unpack(districtInfo.assets[mesh.Name].size))).Magnitude<.01,mesh.Name)
end
for _,name in ipairs({"MapConfig","DistrictCatalog"}) do
    assert(fs.readFile("src/server/"..name..".luau"):gsub("\r","")==fs.readFile("assets/district/"..name..".luau"):gsub("\r",""),name)
end
local meshes = {}
for _, piece in ipairs(kit:GetChildren()) do
    local sa=piece:FindFirstChildOfClass("SurfaceAppearance")
    assert(piece:IsA("MeshPart") and piece.MeshId:match("^rbxassetid://%d+$"),piece.Name)
    assert(sa and sa.NormalMap~="" and sa.ColorMap~="" and sa.MetalnessMap~="" and sa.RoughnessMap~="",piece.Name)
    assert(piece.MeshId == imported.meshes[piece.Name] and not meshes[piece.MeshId], piece.Name)
    meshes[piece.MeshId] = true
    for prop, id in pairs(imported.maps) do assert(sa[prop] == id, piece.Name .. " " .. prop) end
    local original = manifest.assets[piece.Name]
    assert((piece.Size - roblox.Vector3.new(unpack(original.size))).Magnitude < .01, piece.Name .. " import size")
end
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
    local names = setmetatable({ ResidenceKit=kit, DistrictKit=district, FindFirstChild=function(self,k) return rawget(self,k) end }, {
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
local roles,menus={},{}
for _,obj in ipairs(city.root:GetDescendants()) do
    local role=obj:GetAttribute("Role")
    if role then roles[role]=(roles[role] or 0)+1 end
    local menu=obj:GetAttribute("Menu")
    if menu then menus[menu]=(menus[menu] or 0)+1 end
end
assert(roles.Talent==5 and roles.TalentInteraction==5 and roles.Event==5 and roles.LiveAudio==1)
assert(menus.Studio==2 and menus.Shop==1 and menus.Charts==1)
assert(city.spawn.CFrame.Position.Z==cfg.PLAZA_Z)
assert(city.root.CrownPoolVenue.Basin.CanCollide and city.root.CrownPoolVenue.Crown.CanCollide)
for i,plot in ipairs(city.plots) do
    assert(plot.index==i and plot.cf.Position.X==(i<=4 and -125 or 125))
    assert(plot.cf.Position.Z==((i-1)%4)*100-150 and plot.floor.Size.X==122 and plot.floor.Size.Z==90)
end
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
roblox.implementMethod("Workspace", "GetServerTimeNow", os.clock)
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

-- Rebuild the same player's slots through the actual owner prompts. Never touch a live DataStore.
local kitInfo=use("ResidenceCatalog")
local function checkResidence(s)
    local group=s.house
    local tier=s.residence.Floor
    assert(group.Parent==s.fixtures and #group:GetChildren()==13 and group:GetAttribute("Stage")==tier)
    local parts, triangles=0,0
    for slot,rank in pairs(s.residence) do
        local model=group[slot]
        local mesh=model[slot..rank]
        assert(mesh and mesh.MeshId==kit[mesh.Name].MeshId and mesh.Anchored and not mesh.CanCollide)
        assert(mesh.CFrame.LookVector:Dot(model.WorldPivot.LookVector)<-.999,mesh.Name.." import orientation")
        assert(mesh:FindFirstChildOfClass("SurfaceAppearance").ColorMap~="")
        triangles+=kitInfo.assets[mesh.Name].triangles
        if slot=="Studio" then
            assert(model.Interaction:FindFirstChildOfClass("ProximityPrompt"):GetAttribute("Menu")=="Studio")
        end
        for _,p in ipairs(model:GetChildren()) do
            if p:IsA("BasePart") then
                assert(p.Anchored and not p.CanTouch)
                local v=s.plot.cf:PointToObjectSpace(p.CFrame.Position)
                local basis=s.plot.cf:ToObjectSpace(p.CFrame)
                local extents=basis.RightVector:Abs()*p.Size.X/2+basis.LookVector:Abs()*p.Size.Z/2+basis.UpVector:Abs()*p.Size.Y/2
                assert(math.abs(v.X)+extents.X<47.5 and math.abs(v.Z)+extents.Z<44.6, p.Name.." exceeds plot")
                if p:IsA("MeshPart") then parts+=1 end
            end
        end
    end
    assert(parts==13 and triangles<100000)
    return triangles
end
local resident=session(209)
resident.player.Character=char
resident.profile.cash=cfg.MAX_CASH
resident.push=function() T.refresh(resident) end
T.claim(resident,city.plots[1])
for venue,menu in pairs({Records="Charts",Boutique="Shop",Stage="Studio"}) do
    local anchor=city.root[venue.."Venue"][menu.."Access"]
    T.travel(resident,venue)
    assert((root.CFrame.Position-anchor.CFrame.Position).Magnitude<=anchor.ProximityPrompt.MaxActivationDistance,venue)
end
assert(not resident.gardenPad and not E.purchase(resident,cfg.LANDSCAPE[1].id))
checkResidence(resident)
local variants={}
local function saveState()
    return D.normalize(resident.profile)
end
for i,upgrade in ipairs(cfg.UPGRADES) do
    local before=resident.profile.cash
    local previous=resident.house[upgrade.slot]
    local keep=resident.house[upgrade.slot=="Bed" and "Light" or "Bed"]
    local lastPad=resident.pad
    assert(resident.residence[upgrade.slot]==upgrade.tier-1)
    root.CFrame=lastPad.part.CFrame
    resident.timers.Buy=nil
    press(lastPad,resident.player)
    assert(resident.profile.cash==before-upgrade.price and resident.count==i)
    assert(not lastPad.model.Parent and resident.residence[upgrade.slot]==upgrade.tier)
    assert(previous~=resident.house[upgrade.slot] and resident.profile.owned[upgrade.id])
    if upgrade.slot~="Floor" then assert(keep.Parent==resident.house) end
    assert(not E.purchase(resident,upgrade.id))
    assert(resident.landscape:GetAttribute("Stage")==resident.residence.Floor)
    assert(resident.landscape:GetAttribute("ArtistCapacity")==math.max(resident.residence.Floor-2,0))
    local loaded=cfg.residence(saveState().owned)
    for key,rank in pairs(resident.residence) do assert(loaded[key]==rank) end
    checkResidence(resident)
    if i%12==0 then
        variants[i/12]=saveState()
        for _,rank in pairs(resident.residence) do assert(rank==i/12+1) end
    end
end
assert(not resident.pad and not resident.nextItem)
for i,offer in ipairs(cfg.LANDSCAPE) do
    local pad=resident.gardenPad
    local before,rate=resident.profile.cash,resident.income
    assert(pad and resident.nextGarden==i)
    resident.timers.Garden=nil
    T.travel(resident,"Plaza")
    press(pad,resident.player)
    root.CFrame=pad.cf*roblox.CFrame.new(0,3,0)
    press(pad,author.player)
    assert(resident.profile.cash==before)
    press(pad,resident.player)
    assert(resident.profile.cash==before-offer.price and resident.income==rate and resident.count==48)
    assert(not pad.model.Parent and resident.landscape:FindFirstChild(offer.group))
    assert(not E.purchase(resident,offer.id))
end
variants[4]=saveState()
assert(not resident.gardenPad)
local triangles=checkResidence(resident)
local door=resident.house.Door
local entrance=door.Interaction:FindFirstChildOfClass("ProximityPrompt")
root.CFrame=resident.plot.cf*roblox.CFrame.new(0,4,37)
hooks[entrance].Triggered(resident.player)
assert(door.Door.CanCollide and entrance.ActionText=="Open", "out-of-range door")
local lift={}
for _,obj in ipairs(resident.house.Roof:GetDescendants()) do
    if obj:IsA("ProximityPrompt") then lift[obj.ActionText]=obj end
end
local up,down=lift["Roof terrace"],lift.Gallery
local beforeLift=root.CFrame
hooks[up].Triggered(resident.player)
assert(root.CFrame==beforeLift, "out-of-range lift")
for _,pair in ipairs({{up,down},{down,up}}) do
    root.CFrame=pair[1].Parent.CFrame
    hooks[pair[1]].Triggered(resident.player)
    assert((root.CFrame.Position-pair[2].Parent.CFrame.Position).Magnitude<4, "lift landing")
end
T.release(resident)
local tenants={}
local descendants=0
for i,plot in ipairs(city.plots) do
    local t=session(300+i)
    t.profile=D.normalize(variants[4])
    E.refresh(t)
    T.claim(t,plot)
    assert(not t.gardenPad and t.landscape:GetAttribute("ArtistCapacity")==3)
    for _,offer in ipairs(cfg.LANDSCAPE) do assert(t.landscape:FindFirstChild(offer.group)) end
    assert(t.residence.Floor==5 and not t.pad and t.plot.index==i and checkResidence(t)==triangles)
    descendants+=#t.fixtures:GetDescendants()
    table.insert(tenants,t)
end
for _,t in ipairs(tenants) do T.release(t) end
print("Verified 49 states, 8 simultaneous penthouses,",triangles,"triangles each,",descendants,"fixture instances total")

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
