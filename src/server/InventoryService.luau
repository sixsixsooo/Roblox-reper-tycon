local C = require(game.ReplicatedStorage.GameConfig)
local I = {}
local items = {
    { "Common", "Tape Deck", "A3A6B5", 5400, 0.02 },
    { "Uncommon", "Lime Cable", "75E15A", 2600, 0.04 },
    { "Rare", "Ice Headphones", "38BDF8", 1250, 0.07 },
    { "Epic", "Galaxy Mixer", "A855F7", 520, 0.11 },
    { "Legendary", "Royal Mic", "FFC83D", 180, 0.16 },
    { "Mythic", "Crimson Synth", "FF386F", 45, 0.23 },
    { "Secret", "Prism 808", "FFFFFF", 5, 0.35 },
}
function I.odds(hype)
    local extra = math.min(C.HYPE.luckCap, hype * C.HYPE.luck)
    local weights, total, rare = {}, 0, 0
    for i, item in ipairs(items) do
        weights[i] = item[4] * (if i >= 3 then 1 + extra else 1)
        total += weights[i]
        if i >= 3 then
            rare += weights[i]
        end
    end
    for i, w in ipairs(weights) do
        weights[i] = 100 * w / total
    end
    return weights, 100 * rare / total
end

function I.refresh(s)
    local p = s.profile
    local weights, rare = I.odds(s.hype)
    local _, baseRare = I.odds(0)
    s.rare = rare
    s.baseRare = baseRare
    s.inventory = {}
    s.gearCount = 0
    s.gearBonus = 0
    for i, item in ipairs(items) do
        local count = p.items[item[1]] or 0
        s.inventory[i] =
            { rarity = item[1], name = item[2], color = item[3], chance = weights[i], bonus = item[5], count = count }
        s.gearCount += count
        if p.equipped == i and count > 0 then
            s.gearBonus = item[5]
        end
    end
end

function I.equip(s, i)
    if type(i) ~= "number" or i % 1 ~= 0 or not items[i] then
        return
    end
    if (s.profile.items[items[i][1]] or 0) > 0 then
        s.profile.equipped = i
    end
end

function I.claim(s, mode)
    local p = s.profile
    if mode == "time" then
        if p.playSeconds < (p.claims + 1) * C.DROP_SECONDS then
            return
        end
        p.claims += 1
    elseif mode == "build" then
        -- Fixed milestones. Spending Robux or buying cash never rolls a random item.
        for _, item in ipairs(C.UPGRADES) do
            local key = tostring(item.stage)
            if item.complete and p.owned[item.id] and not p.milestones[key] then
                p.milestones[key] = true
                local reward = items[math.min(5, math.ceil(item.stage / 2) + 1)]
                p.items[reward[1]] = (p.items[reward[1]] or 0) + 1
                s.notify(reward[1] .. "  •  " .. reward[2] .. " added to inventory")
                return
            end
        end
        return
    else
        return
    end
    local roll = math.random() * 100
    local weights = I.odds(s.hype)
    for i, item in ipairs(items) do
        roll -= weights[i]
        if roll < 0 or i == #items then
            p.items[item[1]] = (p.items[item[1]] or 0) + 1
            s.notify(item[1] .. "  •  " .. item[2] .. " added to inventory")
            return
        end
    end
end
return I
