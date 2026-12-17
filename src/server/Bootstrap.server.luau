local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Market = game:GetService("MarketplaceService")
local C = require(RS.GameConfig)
local Map = require(script.Parent.MapBuilder)
local T = require(script.Parent.TycoonService)
local E = require(script.Parent.EconomyService)
local Data = require(script.Parent.DataService)
local Chart = require(script.Parent.ChartService)
local Inventory = require(script.Parent.InventoryService)
local Live = require(script.Parent.LiveService)

local function make(class, name, parent)
    local obj = Instance.new(class)
    obj.Name = name
    obj.Parent = parent
    return obj
end
local remotes = make("Folder", "RapperRemotes", nil)
local action = make("RemoteEvent", "Action", remotes)
local state = make("RemoteEvent", "State", remotes)
local notice = make("RemoteEvent", "Notice", remotes)
local query = make("RemoteFunction", "Query", remotes)
make("SoundGroup", "RapMusic", game:GetService("SoundService"))
local city = Map.build(workspace, game:GetService("Lighting"))
Live.setup(city.plots)
local sessions, joining = {}, {}
local shutdown = false
local boardInitialised=false
local function displayTracks(list)
    for i,row in ipairs(city.tracks) do
        local t=list[i]
        row.Text="#"..i.."   "..(t and (t.title.."   /   "..t.authorName) or "—")
    end
end

local function snapshot(s)
    local p = s.profile
    local buildReward
    for i, item in ipairs(C.UPGRADES) do
        if item == s.nextItem then
            s.nextIndex = i
        end
        if not buildReward and item.complete and p.owned[item.id] and not p.milestones[tostring(item.stage)] then
            buildReward = item.stage
        end
    end
    return {
        cash = math.floor(p.cash),
        pending = math.floor(p.pending),
        income = s.income,
        fame = s.fans,
        count = s.count,
        level = s.level,
        homeTier = s.residence.Floor,
        nextGarden = s.nextGarden,
        nextIndex = s.nextItem and s.nextIndex or 0,
        tracks = #p.trackIds,
        plotIndex = s.plot.index,
        vip = s.vip,
        showTrackId = s.showTrackId,
        volatile = s.volatile,
        hype = s.hype,
        ratings = s.ratings,
        bonus = s.bonus,
        fanBonus = s.fanBonus,
        promoted = s.promoted,
        inventory = s.inventory,
        equipped = p.equipped,
        gearCount = s.gearCount,
        rare = s.rare,
        baseRare = s.baseRare,
        gearBonus = s.gearBonus,
        claims = p.claims,
        buildReward = buildReward,
        waitSeconds = math.max(0, math.ceil(C.DROP_SECONDS * (p.claims + 1) - p.playSeconds)),
    }
end
local function push(s, tickOnly)
    if s.closing then
        return
    end
    if not tickOnly then
        Inventory.refresh(s)
        E.refresh(s)
        s.player:SetAttribute("Cash", math.floor(s.profile.cash))
        s.player:SetAttribute("Income", s.income)
        s.player:SetAttribute("Fame", s.fans)
        s.player:SetAttribute("Hype", s.hype)
    end
    T.refresh(s)
    if tickOnly then
        state:FireClient(
            s.player,
            {
                pending = math.floor(s.profile.pending),
                waitSeconds = math.max(
                    0,
                    math.ceil(C.DROP_SECONDS * (s.profile.claims + 1) - s.profile.playSeconds)
                ),
            }
        )
    else
        state:FireClient(s.player, snapshot(s))
    end
end

local function updateHype(s)
    local ok, err = pcall(Chart.refresh, s)
    if not ok then
        warn("HYPE refresh failed", err)
    end
    if not s.closing then
        push(s)
    end
end
local function vip(s)
    if C.VIP_PASS_ID <= 0 then
        return
    end
    local ok, owns = pcall(Market.UserOwnsGamePassAsync, Market, s.player.UserId, C.VIP_PASS_ID)
    if ok and not s.closing then
        s.vip = owns or s.studioVIP == true
        push(s)
    elseif not ok then
        warn("VIP ownership unavailable", owns)
    end
end

local function join(player)
    if shutdown or joining[player] or sessions[player] then
        return
    end
    local plot
    for _, candidate in ipairs(city.plots) do
        if not candidate.owner and not candidate.reserved then
            plot = candidate
            break
        end
    end
    if not plot then
        player:Kick("All eight studios are occupied. Please join another server.")
        return
    end
    joining[player] = true
    plot.reserved = true
    player.RespawnLocation = city.spawn
    local s = Data.open(player)
    plot.reserved = nil
    if not s or player.Parent ~= Players or shutdown then
        if s then
            Data.save(s, true)
        elseif player.Parent == Players then
            player:Kick("Your save is unavailable or still open. Rejoin shortly.")
        end
        joining[player] = nil
        return
    end
    joining[player] = nil
    sessions[player] = s
    s.heard = {}
    s.offered = {}
    s.notify = function(message)
        if not s.closing then
            notice:FireClient(player, message)
        end
    end
    s.push = function()
        push(s)
    end
    Inventory.refresh(s)
    E.refresh(s)
    T.claim(s, plot)
    push(s)
    task.spawn(updateHype, s)
    task.spawn(vip, s)
    if not boardInitialised and not s.volatile then
        boardInitialised=true
        task.spawn(function()
            local ok,headlines=pcall(Chart.headlines,#city.tracks)
            if ok then displayTracks(headlines) else boardInitialised=false end
        end)
    end
    local function sendHome(char)
        if char:WaitForChild("HumanoidRootPart", 8) and not s.closing and player.Character == char then
            T.travel(s, "Plaza")
        end
    end
    player.CharacterAdded:Connect(sendHome)
    -- The avatar may already have spawned while the profile lease was loading.
    if player.Character then task.defer(sendHome,player.Character) end
end
local function leave(player)
    local s = sessions[player]
    if not s or s.closing then
        return
    end
    s.closing = true
    Live.stop(s)
    while s.busy or s.receiving do
        task.wait()
    end
    T.release(s)
    if not Data.save(s, true) then
        warn("Final save failed", s.key)
    end
    sessions[player] = nil
end

local handlers = {
    travel = function(s, target)
        if type(target)=="string" and table.find({"Home","Vault","Plaza","Build","Garden","TalentHub","Records","Stage","Boutique"},target) then
            T.travel(s, target)
        end
    end,
    publish = Chart.publish,
    listen = Chart.listen,
    promote = Chart.promote,
    unlisten = function(s)
        s.listening = nil
    end,
    vote = function(s, data)
        local author = Chart.vote(s, data)
        if author then
            local a = sessions[Players:GetPlayerByUserId(author)]
            if a and a.volatile == s.volatile then
                task.spawn(updateHype, a)
            end
            return true
        end
        return false
    end,
    perform = function(s, id)
        if Chart.valid(id) then
            Live.start(s, id)
        end
    end,
    stopShow = Live.stop,
    claim = Inventory.claim,
    equip = Inventory.equip,
}
local cooldown = { publish = 3, promote = 2, listen = 0.55, unlisten = 0.1, travel = 0.6, vote = 1.5, perform = 2 }
local function ready(s, key, delay)
    local now = os.clock()
    if not s or s.closing or (s.timers[key] or 0) > now then
        return false
    end
    s.timers[key] = now + delay
    return true
end
action.OnServerEvent:Connect(function(player, op, value)
    local s = sessions[player]
    if type(op) ~= "string" or not handlers[op] or not s or s.busy or not ready(s, op, cooldown[op] or 0.4) then
        return
    end
    s.busy = true
    local ok, changed = pcall(handlers[op], s, value)
    s.busy = false
    if not ok then
        warn("Action failed", op, changed)
        s.notify("Service unavailable. Try again shortly.")
    end
    if op ~= "listen" and op ~= "unlisten" then
        push(s)
    end
    if ok and changed == true and not s.closing then
        Data.save(s, false)
    end
end)
query.OnServerInvoke = function(player, op)
    local s = sessions[player]
    if not s or s.closing then
        return nil
    end
    if op == "state" then
        return if ready(s, "state", 0.35) then snapshot(s) else nil
    end
    if s.querying or not ready(s, "query", 0.48) then
        return nil
    end
    s.querying = true
    local ok, result = pcall(Chart.list, s, op)
    s.querying = false
    if ok then
        if op=="top" and result and not s.volatile then
            displayTracks(result)
        end
        return result
    end
    warn("Chart lookup failed", result)
    return nil
end

Market.PromptGamePassPurchaseFinished:Connect(function(player, id, success)
    local s = sessions[player]
    if not s or not success or id ~= C.VIP_PASS_ID or id == 0 then
        return
    end
    if Run:IsStudio() then
        s.studioVIP = true
        s.vip = true
        push(s)
    else
        vip(s)
    end
end)
Market.ProcessReceipt = function(receipt)
    local retry = Enum.ProductPurchaseDecision.NotProcessedYet
    if C.CASH_PRODUCT_ID == 0 or receipt.ProductId ~= C.CASH_PRODUCT_ID then
        return retry
    end
    local player = Players:GetPlayerByUserId(receipt.PlayerId)
    local s = sessions[player]
    if not s or s.closing or s.receiving then
        return retry
    end
    s.receiving = true
    local previous = table.find(s.profile.receipts, receipt.PurchaseId)
    local ok, saved = pcall(Data.receipt, s, receipt.PurchaseId)
    s.receiving = false
    if not ok or not saved then
        return retry
    end
    push(s)
    if not previous then
        s.notify("$" .. C.CASH_PRODUCT_AMOUNT .. " added!")
    end
    return Enum.ProductPurchaseDecision.PurchaseGranted
end

Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(leave)
for _, p in ipairs(Players:GetPlayers()) do
    task.spawn(join, p)
end
remotes.Parent = RS

local last = os.clock()
task.spawn(function()
    local tickCount = 0
    while not shutdown do
        task.wait(1)
        local now = os.clock()
        local dt = math.min(5, now - last)
        last = now
        tickCount += 1
        local leaders = {}
        for _, s in pairs(sessions) do
            if not s.closing then
                E.tick(s, dt)
                push(s, true)
                table.insert(leaders, s)
                if (tickCount + s.plot.index * 5) % 60 == 0 then
                    task.spawn(Data.save, s, false)
                    task.spawn(updateHype, s)
                    task.spawn(vip, s)
                end
            end
        end
        table.sort(leaders, function(a, b)
            return a.fans > b.fans
        end)
        for i, row in ipairs(city.rows) do
            local s = leaders[i]
            row.Text = "#" .. i .. "   " .. (s and (s.player.DisplayName .. "     " .. s.fans .. " FANS") or "—")
        end
    end
end)
game:BindToClose(function()
    shutdown = true
    for p in pairs(sessions) do
        task.spawn(leave, p)
    end
    while next(sessions) or next(joining) do
        task.wait(0.1)
    end
end)
