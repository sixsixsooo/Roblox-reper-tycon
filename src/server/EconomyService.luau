local C = require(game.ReplicatedStorage.GameConfig)
local E = {}
function E.progress(profile)
    local nextItem, count, base = nil, 0, C.BASE_INCOME
    for _, item in ipairs(C.UPGRADES) do
        if profile.owned[item.id] then
            base += item.income
            count += 1
        elseif not nextItem and (not item.requires or profile.owned[item.requires]) then
            nextItem = item
        end
    end
    return nextItem, count, base
end

function E.refresh(s)
    local h = C.HYPE
    s.nextItem, s.count, s.base = E.progress(s.profile)
    s.residence = C.residence(s.profile.owned)
    s.nextGarden = nil
    for i, offer in ipairs(C.LANDSCAPE) do
        if offer.tier <= s.residence.Floor and not s.profile.owned[offer.id] then
            s.nextGarden = i
            break
        end
    end
    s.level = s.nextItem and s.nextItem.stage or #C.STAGES
    s.bonus = math.min(s.hype * h.income, h.cap)
    s.fanBonus = math.min(s.hype * h.fans, h.fanCap)
    s.fans = math.floor(s.profile.fame * (1 + s.fanBonus)) + s.hype * h.fansPerPoint
    s.income = s.base * (1 + s.bonus) * (s.vip and C.VIP_INCOME_MULTIPLIER or 1) * (1 + s.gearBonus)
end

function E.purchase(s, id)
    local p = s.profile
    local garden = C.LANDSCAPE[s.nextGarden]
    local item = if garden and garden.id == id then garden else s.nextItem
    if not item or item.id ~= id or p.owned[id] or (item.requires and not p.owned[item.requires]) then
        return false
    end
    if p.cash < item.price then
        return false
    end
    p.cash -= item.price
    p.owned[id] = true
    p.fame += item.fame or 0
    E.refresh(s)
    return true
end

function E.tick(s, dt)
    local p = s.profile
    p.pending = math.min(C.MAX_CASH, p.pending + dt * s.income)
    p.playSeconds += dt
end
function E.collect(s)
    local p = s.profile
    local amount = math.min(math.floor(p.pending), C.MAX_CASH - p.cash)
    p.cash += amount
    p.pending -= amount
    return amount
end
return E
