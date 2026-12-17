local Config = require(game.ReplicatedStorage.GameConfig)
local Rating = require(script.Parent.RatingService)
local Data = require(script.Parent.DataService)
local DSS = game:GetService("DataStoreService")
local TextService = game:GetService("TextService")
local RunService = game:GetService("RunService")
local Chart = {}
local tracks, legacy, pairsStore
local indexes = {}
local memory, localPairs, cache, lists = {}, {}, {}, {}
if not Data.localOnly then
    tracks = DSS:GetDataStore("RapperTracks_v1")
    legacy = DSS:GetDataStore("RapperVotes_v1")
    pairsStore = DSS:GetDataStore("RapperArtistPairs_v2")
    for mode, name in pairs({
        top = "RapperTrackRanking_v1",
        new = "RapperReleases_v2",
        promoted = "RapperPromotion_v2",
        trending = "RapperTrending_v2",
    }) do
        indexes[mode] = DSS:GetOrderedDataStore(name)
    end
end

local function validPattern(pattern)
    if type(pattern) ~= "table" or #pattern ~= Config.TRACK_LANES then
        return false
    end
    local hits = 0
    for lane = 1, Config.TRACK_LANES do
        if type(pattern[lane]) ~= "table" or #pattern[lane] ~= Config.TRACK_STEPS then
            return false
        end
        for step = 1, Config.TRACK_STEPS do
            if type(pattern[lane][step]) ~= "boolean" then
                return false
            end
            if pattern[lane][step] then
                hits += 1
            end
        end
    end
    return hits >= 4 and hits <= 48
end

local function cleanPattern(input)
    if not validPattern(input) then
        return nil
    end
    local notes = {}
    for lane = 1, Config.TRACK_LANES do
        notes[lane] = {}
        for step = 1, Config.TRACK_STEPS do
            notes[lane][step] = input[lane][step]
        end
    end
    return notes
end
local function expose(t)
    return {
        id = t.id,
        title = t.title,
        authorId = t.authorId,
        authorName = t.authorName,
        bpm = t.bpm,
        pattern = t.pattern,
        voteCount = t.voteCount or 0,
        voteSum = t.voteSum or 0,
        score = t.score or 0,
        hype = t.hype or 0,
        listens = t.listens or 0,
        created = t.created or 0,
        promoted = t.promoted or 0,
        trend = t.trend or 0,
    }
end
function Chart.valid(id)
    return type(id) == "string" and #id <= 45 and id:match("^%-?%d+_%d+_%d+$") ~= nil
end

function Chart.get(s, id)
    if not Chart.valid(id) then
        return nil
    end
    if s.volatile then
        return memory[id] and expose(memory[id])
    end
    local c = cache[id]
    if c and c.expires > os.clock() then
        return c.value
    end
    local t = tracks:GetAsync(id)
    if not t or t.id ~= id then
        return nil
    end
    local safe = expose(t)
    cache[id] = { value = safe, expires = os.clock() + 35 }
    return safe
end
local function change(s, id, fn)
    local result
    if s.volatile then
        result = fn(memory[id])
        if result then
            memory[id] = result
        end
    else
        result = tracks:UpdateAsync(id, fn)
        if result then
            cache[id] = { value = expose(result), expires = os.clock() + 35 }
        end
    end
    return result and expose(result)
end

local function index(s, mode, id, value)
    lists[mode] = nil
    if s.volatile then
        return
    end
    local ok, err = pcall(function()
        indexes[mode]:SetAsync(id, math.floor(value))
    end)
    if not ok then
        warn("Chart index update failed", mode, err)
    end
end

function Chart.refresh(s)
    local hype, count = 0, 0
    for _, id in ipairs(s.profile.trackIds) do
        local t = Chart.get(s, id)
        if t and t.authorId == s.player.UserId then
            hype += t.hype
            count += t.voteCount
        end
    end
    s.hype = hype
    s.ratings = count
end

function Chart.publish(s, data)
    local p = s.profile
    if #p.trackIds >= Config.MAX_TRACKS then
        return s.notify("Track slots are full")
    end
    if
        type(data) ~= "table"
        or type(data.bpm) ~= "number"
        or data.bpm % 1 ~= 0
        or data.bpm < 70
        or data.bpm > 180
    then
        return
    end
    local notes = cleanPattern(data.pattern)
    if not notes then
        return s.notify("Use 4 to 48 notes")
    end
    local rawTitle = data.title
    local length = type(rawTitle) == "string" and #rawTitle <= 160 and utf8.len(rawTitle)
    if not length or length > 40 then
        return s.notify("Use a title of 40 characters or less")
    end
    if os.time() - (p.lastPublish or 0) < Config.CHART.cooldown then
        return s.notify("Please wait between releases")
    end
    local title = string.match(rawTitle, "^%s*$") and "Untitled Beat" or rawTitle
    local ok, filtered = pcall(function()
        return TextService:FilterStringAsync(title, s.player.UserId):GetNonChatStringForBroadcastAsync()
    end)
    if not ok and RunService:IsStudio() then
        ok, filtered = true, "Studio Beat"
    end
    if not ok or not filtered or filtered:match("^%s*$") then
        return s.notify("Title could not be approved")
    end
    local id = s.player.UserId .. "_" .. DateTime.now().UnixTimestampMillis .. "_" .. math.random(1000, 9999)
    local track = {
        id = id,
        authorId = s.player.UserId,
        authorName = s.player.DisplayName,
        title = filtered,
        pattern = notes,
        bpm = data.bpm,
        voteCount = 0,
        voteSum = 0,
        score = 0,
        created = os.time(),
    }
    if s.volatile then
        memory[id] = track
    else
        tracks:SetAsync(id, track)
    end
    table.insert(p.trackIds, id)
    p.activeTrackId = id
    p.lastPublish = os.time()
    index(s, "new", id, track.created)
    index(s, "top", id, 0)
    s.notify("Track released! Open My Tracks to perform.")
    return true
end

function Chart.listen(s, id)
    s.listening = nil
    if not Chart.valid(id) or not s.offered[id] then
        return
    end
    local track = Chart.get(s, id)
    if not track then
        return
    end
    local listen = { id = id, at = os.clock() }
    s.listening = listen
    task.delay(Config.CHART.listen, function()
        if s.closing or listen ~= s.listening or s.heard[id] or track.authorId == s.player.UserId then
            return
        end
        s.heard[id] = true
        local ok, err = pcall(change, s, id, function(old)
            if not old then
                return nil
            end
            old.listens = (old.listens or 0) + 1
            return old
        end)
        if not ok then
            warn("Listen count failed", err)
        end
    end)
end

function Chart.vote(s, data)
    if type(data) ~= "table" or not Chart.valid(data.id) or not s.offered[data.id] then
        return
    end
    local id, stars = data.id, data.stars
    local track = Chart.get(s, id)
    if not track then
        return
    end
    local valid, reason = Rating.allowed(s, track, stars, os.clock())
    if not valid then
        return s.notify(reason)
    end
    local voter = tostring(s.player.UserId)
    local pair = voter .. ":" .. track.authorId
    local allowed
    if s.volatile then
        allowed = Rating.reserve(localPairs[pair], id)
        if allowed then
            localPairs[pair] = allowed
        end
    else
        local key = id .. ":" .. voter
        if #key <= 50 and legacy:GetAsync(key) then
            return s.notify("Already rated")
        end
        allowed = pairsStore:UpdateAsync(pair, function(old)
            return Rating.reserve(old, id)
        end)
    end
    if not allowed then
        return s.notify("Rating limit for this artist reached")
    end
    local t = change(s, id, function(old)
        local updated = Rating.apply(old, voter, stars)
        if updated then
            updated.trend = os.time() + math.floor(updated.score * 1800)
        end
        return updated
    end)
    if not t then
        return s.notify("Already rated")
    end
    s.listening = nil
    local reward = t.promoted > os.time() and Config.CHART.reward or 0
    s.profile.cash = math.min(Config.MAX_CASH, s.profile.cash + reward)
    s.notify(reward > 0 and ("Rating saved  •  +$" .. reward) or "Rating saved!")
    index(s, "top", id, t.score * 100000)
    index(s, "trending", id, t.trend)
    return t.authorId
end

function Chart.promote(s, id)
    local p = s.profile
    local cost = Config.CHART.promoteCost
    if not Chart.valid(id) or not table.find(p.trackIds, id) then
        return
    end
    if p.cash < cost then
        return s.notify("Collect $" .. cost .. " to promote a track")
    end
    local expires = os.time() + Config.CHART.seconds
    local t = change(s, id, function(old)
        if not old or old.authorId ~= s.player.UserId or (old.promoted or 0) > os.time() then
            return nil
        end
        old.promoted = expires
        return old
    end)
    if not t then
        return s.notify("Track already promoted or unavailable")
    end
    p.cash -= cost
    index(s, "promoted", id, expires)
    s.promoted = id
    s.notify("Now featured in Promoted Tracks")
    return true
end

local fields = { top = "score", trending = "trend", new = "created", promoted = "promoted" }
local function idsFor(s, mode)
    if mode == "mine" then
        return s.profile.trackIds
    end
    local ids = {}
    if s.volatile then
        for id in pairs(memory) do
            table.insert(ids, id)
        end
    else
        local entry = lists[mode]
        if entry and entry.expires > os.clock() then
            return entry.ids
        end
        for _, it in ipairs(indexes[mode]:GetSortedAsync(false, 24):GetCurrentPage()) do
            if mode ~= "promoted" or it.value > os.time() then
                table.insert(ids, it.key)
            end
        end
        lists[mode] = { ids = ids, expires = os.clock() + 25 }
    end
    return ids
end
-- The physical board only needs the top three public records. Looking at the
-- board does not offer tracks for voting or touch a player's listening state.
function Chart.headlines(limit)
    local result={}
    if Data.localOnly then return result end
    local reader={volatile=false}
    for _,id in ipairs(idsFor(reader,"top")) do
        local track=Chart.get(reader,id)
        if track then table.insert(result,track) end
        if #result>=limit then break end
    end
    return result
end
function Chart.list(s, mode)
    if type(mode) ~= "string" or not (fields[mode] or mode == "mine" or mode == "artists") then
        return nil
    end
    local artists = mode == "artists"
    if artists then
        mode = "top"
    end
    local result, byAuthor = {}, {}
    local field = fields[mode] or "created"
    for _, id in ipairs(idsFor(s, mode)) do
        local t = Chart.get(s, id)
        if t and (mode ~= "promoted" or t.promoted > os.time()) and (mode ~= "trending" or t.trend > 0) then
            s.offered[id] = true
            if artists then
                local artist = byAuthor[t.authorId]
                if not artist then
                    artist = table.clone(t)
                    artist.artistHype = 0
                    byAuthor[t.authorId] = artist
                    table.insert(result, artist)
                end
                artist.artistHype += t.hype
            else
                table.insert(result, t)
            end
        end
    end
    if artists then
        field = "artistHype"
    end
    table.sort(result, function(a, b)
        if a[field] == b[field] then
            return a.id > b.id
        end
        return a[field] > b[field]
    end)
    while #result > 24 do
        table.remove(result)
    end
    return result
end
return Chart
