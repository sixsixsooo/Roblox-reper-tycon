local C = require(game.ReplicatedStorage.GameConfig)
local Run = game:GetService("RunService")
local Http = game:GetService("HttpService")
local Data = {}
local store
local studio = Run:IsStudio()
Data.localOnly = studio and not C.IS_STAGING
if not Data.localOnly then
    local ok, result = pcall(function()
        return game:GetService("DataStoreService"):GetDataStore("RapperProfiles_v1")
    end)
    if ok then
        store = result
    elseif studio then
        Data.localOnly = true
    end
end

local function number(n, default, max)
    n = tonumber(n)
    return if n and n == n then math.clamp(n, 0, max) else default
end
local function normalize(old)
    local p = table.clone(old or {})
    p.version = 2
    p.cash = number(p.cash, 100, C.MAX_CASH)
    p.pending = number(p.pending, 0, C.MAX_CASH)
    p.fame = number(p.fame, 0, 1e12)
    p.playSeconds = number(p.playSeconds, 0, 1e12)
    p.claims = number(p.claims, 0, 1e10)
    for _, k in ipairs({ "owned", "receipts", "trackIds", "items", "milestones" }) do
        p[k] = if type(p[k]) == "table" then table.clone(p[k]) else {}
    end
    return p
end
Data.normalize = normalize

local function update(key, transform)
    if not store then
        return nil, "Store unavailable"
    end
    local err
    for attempt = 1, 3 do
        local ok, value = pcall(function()
            return store:UpdateAsync(key, transform)
        end)
        if ok then
            return value
        end
        err = value
        if attempt < 3 then
            task.wait(attempt)
        end
    end
    warn("Profile write failed", key, err)
    return nil, err
end

function Data.open(player)
    local token = Http:GenerateGUID(false)
    local key = tostring(player.UserId)
    local p, err
    if not Data.localOnly then
        p, err = update(key, function(old)
            if old ~= nil and (type(old) ~= "table" or (old.version or 1) > 2) then
                return nil
            end
            if old and old.lease and old.lease ~= token and (old.expires or 0) > os.time() then
                return nil
            end
            local profile = normalize(old)
            profile.lease = token
            profile.expires = os.time() + 180
            return profile
        end)
        if not p and not (err and studio) then
            return nil
        end
    end
    return {
        key = key,
        token = token,
        profile = p or normalize(),
        volatile = not p,
        player = player,
        hype = 0,
        ratings = 0,
        gearBonus = 0,
        vip = false,
        timers = {},
        busy = false,
        closing = false,
    }
end

-- Serialize saves, receipts and lease release. Snapshot all mutable tables before yielding.
function Data.save(s, release)
    if s.volatile then
        return true
    end
    while s.saving do
        task.wait()
    end
    if s.released then
        return false
    end
    s.saving = true
    local snapshot = normalize(s.profile)
    local saved, err = update(s.key, function(old)
        if not old or old.lease ~= s.token then
            return nil
        end
        if release then
            snapshot.lease = nil
            snapshot.expires = nil
        else
            snapshot.expires = os.time() + 180
        end
        return snapshot
    end)
    if saved and release then
        s.released = true
    end
    s.saving = false
    if not saved and not release and not s.closing and (not err or os.time() >= (s.profile.expires or 0) - 20) then
        s.player:Kick("Could not renew your save session. Please rejoin.")
    end
    if saved then
        s.profile.expires = snapshot.expires
    end
    return saved ~= nil
end

function Data.receipt(s, id)
    if s.closing or s.volatile or type(id) ~= "string" then
        return false
    end
    local p = s.profile
    if not table.find(p.receipts, id) then
        p.cash = math.min(C.MAX_CASH, p.cash + C.CASH_PRODUCT_AMOUNT)
        table.insert(p.receipts, id)
    end
    -- A retry persists the same in-memory grant if the previous write timed out.
    return Data.save(s, false)
end
return Data
