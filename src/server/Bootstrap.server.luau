local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local TextService = game:GetService("TextService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.GameConfig)
local SoundLibrary = require(ReplicatedStorage.SoundLibrary)
local World = require(script.Parent.World)

local profilesStore = DataStoreService:GetDataStore("RapperProfiles_v1")
local tracksStore = DataStoreService:GetDataStore("RapperTracks_v1")
local votesStore = DataStoreService:GetDataStore("RapperVotes_v1")
local rankingStore = DataStoreService:GetOrderedDataStore("RapperTrackRanking_v1")

local remotes = Instance.new("Folder")
remotes.Name = "RapperRemotes"
remotes.Parent = ReplicatedStorage
local action = Instance.new("RemoteEvent")
action.Name = "Action"
action.Parent = remotes
local stateEvent = Instance.new("RemoteEvent")
stateEvent.Name = "State"
stateEvent.Parent = remotes
local noticeEvent = Instance.new("RemoteEvent")
noticeEvent.Name = "Notice"
noticeEvent.Parent = remotes
local query = Instance.new("RemoteFunction")
query.Name = "Query"
query.Parent = remotes

local sessions = {}
local listenStarted = {}
local stageSounds = {}
local showTokens = {}
local studioTracks = {}
local studioVotes = {}
local queryTimes = {}
local studioOffline = false

local function notice(player, message)
    noticeEvent:FireClient(player, message)
end

local function newProfile()
    return { cash = 100, fame = 0, owned = {}, trackIds = {}, activeTrackId = nil, receipts = {} }
end

local function normalizeProfile(data)
    if type(data) ~= "table" then return newProfile() end
    local profile = newProfile()
    profile.cash = math.clamp(tonumber(data.cash) or 100, 0, 1e15)
    profile.fame = math.clamp(tonumber(data.fame) or 0, 0, 1e12)
    if type(data.owned) == "table" then
        for _, upgrade in ipairs(Config.UPGRADES) do
            profile.owned[upgrade.id] = data.owned[upgrade.id] == true
        end
    end
    if type(data.trackIds) == "table" then
        for _, id in ipairs(data.trackIds) do
            if type(id) == "string" and #id < 80 and #profile.trackIds < Config.MAX_TRACKS then
                table.insert(profile.trackIds, id)
            end
        end
    end
    if type(data.activeTrackId) == "string" and table.find(profile.trackIds, data.activeTrackId) then
        profile.activeTrackId = data.activeTrackId
    end
    if type(data.receipts) == "table" then
        for _, receiptId in ipairs(data.receipts) do
            if type(receiptId) == "string" and #receiptId < 100 and #profile.receipts < 100 then
                table.insert(profile.receipts, receiptId)
            end
        end
    end
    return profile
end

local function income(profile)
    local total = Config.BASE_INCOME
    for _, upgrade in ipairs(Config.UPGRADES) do
        if profile.owned[upgrade.id] then total += upgrade.income end
    end
    return total
end

local function safeTrack(track)
    if type(track) ~= "table" then return nil end
    return {
        id = track.id,
        authorId = track.authorId,
        authorName = track.authorName,
        title = track.title,
        pattern = track.pattern,
        bpm = track.bpm,
        voteCount = track.voteCount or 0,
        voteSum = track.voteSum or 0,
        score = track.score or 0,
    }
end

local function getTrack(id)
    if type(id) ~= "string" or #id > 80 then return nil end
    if studioTracks[id] then return safeTrack(studioTracks[id]) end
    local ok, track = pcall(function() return tracksStore:GetAsync(id) end)
    if ok then return safeTrack(track) end
    warn("Track load failed", id, track)
    return nil
end

local function trackBonus(track)
    if not track or track.voteCount < 3 then return 0 end
    return math.min(Config.TRACK_BONUS_CAP, math.max(0, track.score - 2) * 0.18)
end

local function refreshBonus(player)
    local session = sessions[player]
    if not session then return end
    local id = session.profile.activeTrackId
    session.bonus = id and trackBonus(getTrack(id)) or 0
end

local function pushState(player)
    local session = sessions[player]
    if not session then return end
    local profile = session.profile
    player:SetAttribute("Cash", math.floor(profile.cash))
    player:SetAttribute("Fame", math.floor(profile.fame))
    local effectiveIncome = income(profile) * (1 + session.bonus) * (session.vip and Config.VIP_INCOME_MULTIPLIER or 1)
    player:SetAttribute("Income", effectiveIncome)
    player:SetAttribute("TrackBonus", session.bonus)
    stateEvent:FireClient(player, {
        cash = math.floor(profile.cash), fame = math.floor(profile.fame),
        income = effectiveIncome, trackBonus = session.bonus, vip = session.vip,
        owned = profile.owned, trackIds = profile.trackIds,
        activeTrackId = profile.activeTrackId, plotIndex = session.plotIndex,
        showTrackId = session.showTrackId,
    })
end

local function saveProfile(player)
    local session = sessions[player]
    if not session or not session.loaded or session.volatile then return end
    while session.persistBusy do task.wait() end
    session.persistBusy = true
    local profile = session.profile
    local data = {
        cash = math.floor(profile.cash), fame = math.floor(profile.fame),
        owned = profile.owned, trackIds = profile.trackIds,
        activeTrackId = profile.activeTrackId, receipts = profile.receipts,
    }
    local ok, err = pcall(function()
        profilesStore:UpdateAsync(tostring(player.UserId), function() return data end)
    end)
    session.persistBusy = false
    if not ok then warn("Profile save failed", player.UserId, err) end
end

local function buyUpgrade(player, upgradeId, plotIndex)
    local session = sessions[player]
    if not session or not plotIndex or session.plotIndex ~= plotIndex then return end
    local profile = session.profile
    for _, upgrade in ipairs(Config.UPGRADES) do
        if upgrade.id == upgradeId then
            if profile.owned[upgradeId] then notice(player, "Already owned") return end
            if profile.cash < upgrade.price then notice(player, "Need more cash") return end
            profile.cash -= upgrade.price
            profile.fame += upgrade.fame
            profile.owned[upgradeId] = true
            World.SetUpgrades(plotIndex, profile.owned)
            notice(player, "Unlocked " .. upgrade.name .. "!")
            pushState(player)
            return
        end
    end
end

World.Build(function(player, plotIndex, upgradeId)
    buyUpgrade(player, upgradeId, plotIndex)
end)

for index, plot in ipairs(World.GetPlots()) do
    local source = Instance.new("Part")
    source.Name = "LiveBeatSource"
    source.Size = Vector3.new(1, 1, 1)
    source.Position = plot.origin + Vector3.new(0, 5, 0)
    source.Anchored = true
    source.Transparency = 1
    source.CanCollide = false
    source.Parent = plot.model
    stageSounds[index] = {}
    for lane, sample in ipairs(SoundLibrary) do
        local sound = Instance.new("Sound")
        sound.Name = sample.name
        sound.SoundId = sample.id > 0 and ("rbxassetid://" .. sample.id) or ""
        sound.Volume = 0.55
        sound.RollOffMinDistance = 8
        sound.RollOffMaxDistance = 75
        sound.RollOffMode = Enum.RollOffMode.InverseTapered
        sound.Parent = source
        stageSounds[index][lane] = sound
    end
end

local function stopShow(player)
    local session = sessions[player]
    if not session or not session.plotIndex then return end
    local plotIndex = session.plotIndex
    showTokens[plotIndex] = (showTokens[plotIndex] or 0) + 1
    for _, sound in ipairs(stageSounds[plotIndex]) do sound:Stop() end
    session.showTrackId = nil
    pushState(player)
end

local function startShow(player, trackId)
    local session = sessions[player]
    if not session or not session.plotIndex then return end
    if not table.find(session.profile.trackIds, trackId) then return end
    if session.lastShowAt and os.clock() - session.lastShowAt < 3 then return end
    local track = getTrack(trackId)
    if not track or track.authorId ~= player.UserId then return end
    local plotIndex = session.plotIndex
    stopShow(player)
    session.lastShowAt = os.clock()
    session.showTrackId = trackId
    showTokens[plotIndex] = (showTokens[plotIndex] or 0) + 1
    local token = showTokens[plotIndex]
    pushState(player)
    notice(player, "Your beat is live. Invite friends to your studio!")
    task.spawn(function()
        local step = 1
        while showTokens[plotIndex] == token and sessions[player] == session do
            for lane = 1, Config.TRACK_LANES do
                if track.pattern[lane] and track.pattern[lane][step] and SoundLibrary[lane].id > 0 then
                    local sound = stageSounds[plotIndex][lane]
                    sound.TimePosition = 0
                    sound:Play()
                end
            end
            step = step % Config.TRACK_STEPS + 1
            task.wait(60 / track.bpm / 4)
        end
    end)
end

local function validPattern(pattern)
    if type(pattern) ~= "table" or #pattern ~= Config.TRACK_LANES then return false end
    local hits = 0
    for lane = 1, Config.TRACK_LANES do
        if type(pattern[lane]) ~= "table" or #pattern[lane] ~= Config.TRACK_STEPS then return false end
        for step = 1, Config.TRACK_STEPS do
            if type(pattern[lane][step]) ~= "boolean" then return false end
            if pattern[lane][step] then hits += 1 end
        end
    end
    return hits >= 4 and hits <= 48
end

local function submitTrack(player, data)
    local session = sessions[player]
    if not session or not session.loaded then notice(player, "Saving is unavailable right now") return end
    if session.lastPublishAt and os.clock() - session.lastPublishAt < 30 then
        notice(player, "Wait before publishing another track")
        return
    end
    local profile = session.profile
    if #profile.trackIds >= Config.MAX_TRACKS then notice(player, "Track slots are full") return end
    if type(data) ~= "table" or not validPattern(data.pattern) then notice(player, "Add at least 4 notes") return end
    local bpm = math.floor(tonumber(data.bpm) or 0)
    if bpm < 70 or bpm > 180 then notice(player, "Invalid tempo") return end
    local rawTitle = type(data.title) == "string" and data.title:sub(1, 40) or ""
    if rawTitle:match("^%s*$") then rawTitle = "Untitled Beat" end
    local filteredTitle
    local filterOk = pcall(function()
        filteredTitle = TextService:FilterStringAsync(rawTitle, player.UserId):GetNonChatStringForBroadcastAsync()
    end)
    if not filterOk and RunService:IsStudio() then
        filteredTitle = "Studio Beat"
        filterOk = true
    end
    if not filterOk or not filteredTitle or filteredTitle:match("^%s*$") then
        notice(player, "Title could not be approved")
        return
    end
    local id = tostring(player.UserId) .. "_" .. tostring(DateTime.now().UnixTimestampMillis) .. "_" .. tostring(math.random(1000, 9999))
    local track = {
        id = id, authorId = player.UserId, authorName = player.DisplayName,
        title = filteredTitle, pattern = data.pattern, bpm = bpm,
        voteCount = 0, voteSum = 0, score = 0,
    }
    local ok, err = true, nil
    if session.volatile then
        studioTracks[id] = track
    else
        ok, err = pcall(function()
            tracksStore:SetAsync(id, track)
            rankingStore:SetAsync(id, 0)
        end)
    end
    if not ok then warn("Track publish failed", err) notice(player, "Could not publish track") return end
    table.insert(profile.trackIds, id)
    session.lastPublishAt = os.clock()
    profile.activeTrackId = id
    session.bonus = 0
    pushState(player)
    notice(player, "Track published!")
end

local function listenToTrack(player, id)
    local track = getTrack(id)
    if not track then return end
    listenStarted[player] = { id = id, at = os.clock() }
end

local function voteTrack(player, id, stars)
    local listening = listenStarted[player]
    if not listening or listening.id ~= id or os.clock() - listening.at < 8 then
        notice(player, "Listen for 8 seconds before rating")
        return
    end
    if type(stars) ~= "number" or stars % 1 ~= 0 or stars < 1 or stars > 5 then return end
    local track = getTrack(id)
    if not track or track.authorId == player.UserId then notice(player, "You cannot rate your own track") return end
    local voteKey = id .. ":" .. player.UserId
    local alreadyVoted = false
    local voteOk = true
    if studioTracks[id] then
        alreadyVoted = studioVotes[voteKey] ~= nil
        if not alreadyVoted then studioVotes[voteKey] = stars end
    else
        voteOk = pcall(function()
            votesStore:UpdateAsync(voteKey, function(old)
                if old then alreadyVoted = true return old end
                return stars
            end)
        end)
    end
    if not voteOk then notice(player, "Rating is unavailable right now") return end
    if alreadyVoted then notice(player, "You already rated this track") return end
    local updated
    local function applyVote(old)
        if type(old) ~= "table" then return nil end
        old.voteCount = (old.voteCount or 0) + 1
        old.voteSum = (old.voteSum or 0) + stars
        local average = (old.voteSum + 15) / (old.voteCount + 5)
        old.score = average * math.min(1, old.voteCount / 10)
        return old
    end
    local updateOk, updateErr = true, nil
    if studioTracks[id] then
        updated = applyVote(studioTracks[id])
    else
        updateOk, updateErr = pcall(function()
            updated = tracksStore:UpdateAsync(id, applyVote)
            if updated then rankingStore:SetAsync(id, math.floor(updated.score * 100000)) end
        end)
    end
    if not updateOk then warn("Vote update failed", updateErr) notice(player, "Rating could not be saved") return end
    listenStarted[player] = nil
    notice(player, "Rating saved!")
    for activePlayer, session in pairs(sessions) do
        if session.profile.activeTrackId == id then
            session.bonus = trackBonus(updated)
            pushState(activePlayer)
        end
    end
end

query.OnServerInvoke = function(player, request, id)
    if request ~= "state" then
        local now = os.clock()
        if queryTimes[player] and now - queryTimes[player] < 1 then return nil end
        queryTimes[player] = now
    end
    if request == "state" then
        local session = sessions[player]
        if not session then return nil end
        return {
            cash = math.floor(session.profile.cash), fame = math.floor(session.profile.fame),
            income = income(session.profile) * (1 + session.bonus) * (session.vip and Config.VIP_INCOME_MULTIPLIER or 1), trackBonus = session.bonus, vip = session.vip,
            owned = session.profile.owned, trackIds = session.profile.trackIds,
            activeTrackId = session.profile.activeTrackId, plotIndex = session.plotIndex,
            showTrackId = session.showTrackId,
        }
    elseif request == "track" then
        return getTrack(id)
    elseif request == "top" then
        local result = {}
        if studioOffline then
            for _, track in pairs(studioTracks) do table.insert(result, safeTrack(track)) end
            table.sort(result, function(a, b) return a.score > b.score end)
            return result
        end
        local ok, pages = pcall(function() return rankingStore:GetSortedAsync(false, 20) end)
        if not ok and RunService:IsStudio() then
            for _, track in pairs(studioTracks) do table.insert(result, safeTrack(track)) end
            table.sort(result, function(a, b) return a.score > b.score end)
            return result
        elseif not ok then return result end
        for _, item in ipairs(pages:GetCurrentPage()) do
            local track = getTrack(item.key)
            if track then table.insert(result, track) end
        end
        return result
    elseif request == "mine" then
        local result = {}
        local session = sessions[player]
        if not session then return result end
        for _, trackId in ipairs(session.profile.trackIds) do
            local track = getTrack(trackId)
            if track then table.insert(result, track) end
        end
        return result
    end
    return nil
end

action.OnServerEvent:Connect(function(player, request, data)
    if request == "buy" and type(data) == "string" then
        local session = sessions[player]
        if session then buyUpgrade(player, data, session.plotIndex) end
    elseif request == "publish" then
        submitTrack(player, data)
    elseif request == "listen" and type(data) == "string" then
        listenToTrack(player, data)
    elseif request == "vote" and type(data) == "table" then
        voteTrack(player, data.id, data.stars)
    elseif request == "activate" and type(data) == "string" then
        local session = sessions[player]
        if session and table.find(session.profile.trackIds, data) then
            session.profile.activeTrackId = data
            refreshBonus(player)
            pushState(player)
        end
    elseif request == "perform" and type(data) == "string" then
        startShow(player, data)
    elseif request == "stopShow" then
        stopShow(player)
    end
end)

local function onPlayerAdded(player)
    local ok, data = pcall(function() return profilesStore:GetAsync(tostring(player.UserId)) end)
    if not ok then warn("Profile load failed", player.UserId, data) end
    local plotIndex
    for index, plot in ipairs(World.GetPlots()) do
        if not plot.ownerId then plotIndex = index break end
    end
    local volatile = not ok and RunService:IsStudio()
    if volatile and string.find(tostring(data), "Studio access to APIs is not allowed", 1, true) then
        studioOffline = true
    end
    sessions[player] = { profile = normalizeProfile(ok and data or nil), plotIndex = plotIndex, bonus = 0, vip = false, loaded = ok or volatile, volatile = volatile, showTrackId = nil }
    if volatile then notice(player, "Studio test data resets when Play stops") end
    if Config.VIP_PASS_ID > 0 then
        local passOk, ownsPass = pcall(function()
            return MarketplaceService:UserOwnsGamePassAsync(player.UserId, Config.VIP_PASS_ID)
        end)
        if not passOk then warn("VIP ownership check failed", player.UserId, ownsPass) end
        sessions[player].vip = passOk and ownsPass or false
    end
    if plotIndex then
        World.SetOwner(plotIndex, player)
        World.SetUpgrades(plotIndex, sessions[player].profile.owned)
        player.RespawnLocation = World.GetPlots()[plotIndex].spawn
        if player.Character then player.Character:PivotTo(CFrame.new(World.GetPlots()[plotIndex].origin + Vector3.new(0, 5, 19))) end
    else
        notice(player, "All studios are occupied on this server")
    end
    refreshBonus(player)
    pushState(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do task.spawn(onPlayerAdded, player) end
Players.PlayerRemoving:Connect(function(player)
    stopShow(player)
    saveProfile(player)
    local session = sessions[player]
    if session and session.plotIndex then
        World.SetOwner(session.plotIndex, nil)
        World.SetUpgrades(session.plotIndex, {})
    end
    sessions[player] = nil
    listenStarted[player] = nil
    queryTimes[player] = nil
end)

task.spawn(function()
    while task.wait(1) do
        for player, session in pairs(sessions) do
            local profile = session.profile
            profile.cash = math.min(1e15, profile.cash + income(profile) * (1 + session.bonus) * (session.vip and Config.VIP_INCOME_MULTIPLIER or 1))
            pushState(player)
        end
    end
end)

task.spawn(function()
    while task.wait(60) do
        for player in pairs(sessions) do
            refreshBonus(player)
            saveProfile(player)
        end
    end
end)

game:BindToClose(function()
    for player in pairs(sessions) do saveProfile(player) end
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchaseSuccess)
    if passId ~= Config.VIP_PASS_ID or Config.VIP_PASS_ID == 0 then return end
    local session = sessions[player]
    if not session then return end
    if not purchaseSuccess then return end
    if RunService:IsStudio() then
        session.vip = true
        pushState(player)
        notice(player, "VIP active for this Studio test!")
        return
    end
    local ok, owns = pcall(function()
        return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
    end)
    if not ok then warn("VIP ownership check failed after purchase", player.UserId, owns) end
    session.vip = ok and owns or false
    pushState(player)
end)

MarketplaceService.ProcessReceipt = function(receipt)
    if receipt.ProductId ~= Config.CASH_PRODUCT_ID or Config.CASH_PRODUCT_ID == 0 then
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end
    local player = Players:GetPlayerByUserId(receipt.PlayerId)
    local session = player and sessions[player]
    if not session or not session.loaded then return Enum.ProductPurchaseDecision.NotProcessedYet end
    if session.volatile and RunService:IsStudio() then
        if not table.find(session.profile.receipts, receipt.PurchaseId) then
            session.profile.cash = math.min(1e15, session.profile.cash + Config.CASH_PRODUCT_AMOUNT)
            table.insert(session.profile.receipts, receipt.PurchaseId)
            pushState(player)
            notice(player, "$" .. Config.CASH_PRODUCT_AMOUNT .. " added for this Studio test!")
        end
        return Enum.ProductPurchaseDecision.PurchaseGranted
    end
    while session.persistBusy do task.wait() end
    session.persistBusy = true
    local added = false
    local ok, updated = pcall(function()
        return profilesStore:UpdateAsync(tostring(receipt.PlayerId), function(old)
            added = false
            local profile = normalizeProfile(old)
            if table.find(profile.receipts, receipt.PurchaseId) then return profile end
            profile.cash = math.min(1e15, profile.cash + Config.CASH_PRODUCT_AMOUNT)
            table.insert(profile.receipts, receipt.PurchaseId)
            if #profile.receipts > 100 then table.remove(profile.receipts, 1) end
            added = true
            return profile
        end)
    end)
    if not ok or not updated then
        session.persistBusy = false
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end
    session.profile.receipts = updated.receipts
    session.profile.cash = math.max(session.profile.cash + (added and Config.CASH_PRODUCT_AMOUNT or 0), updated.cash)
    session.persistBusy = false
    pushState(player)
    if added then notice(player, "$" .. Config.CASH_PRODUCT_AMOUNT .. " added to your studio!") end
    return Enum.ProductPurchaseDecision.PurchaseGranted
end
