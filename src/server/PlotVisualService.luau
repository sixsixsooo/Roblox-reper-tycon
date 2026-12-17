local Registry = require(script.Parent.AssetRegistry)
local G = require(script.Parent.Geometry)
local layout = require(script.Parent.MapConfig)
local config = require(game.ReplicatedStorage.GameConfig)
local PlotVisual = {}
local function reveal(group)
    group:SetAttribute("UpgradeTime", workspace:GetServerTimeNow())
    group:SetAttribute("Effect", "Item")
    group:AddTag("ResidenceReveal")
end
local function newLayer(parent, cf, key)
    local g = G.new(nil, key, cf)
    Registry.group(g, layout.groups[key])
    g.model.Parent = parent
    return g
end
function PlotVisual.refresh(s, purchase)
    local level = s.residence.Floor
    local cf = s.plot.cf
    local garden = s.landscape
    if not garden or garden:GetAttribute("Stage") ~= level then
        local g = G.new(nil, "Grounds", cf)
        local m = g.model
        m:SetAttribute("Stage", level)
        local slots = math.max(level - 2, 0)
        m:SetAttribute("ArtistCapacity", slots)
        newLayer(m, cf, "Ground" .. level)
        newLayer(m, cf, "Garden" .. level)
        local studio = newLayer(m, cf, "Production" .. level)
        if slots > 0 then
            Registry.access(studio, "Studio", "Outdoor session", 45, 4, -13)
            for i, x in ipairs({ 45, 38.5, 51.5 }) do
                if i > slots then
                    break
                end
                local point = Registry.socket(studio, "Artist" .. i, x, 1.56, -5, "LabelArtist")
                point:SetAttribute("Index", i)
                point:SetAttribute("Plot", s.plot.index)
            end
        end
        s.plot.floor.Material = if level == 1 then Enum.Material.Ground else Enum.Material.Grass
        s.plot.floor.Color = Color3.fromHex(if level == 1 then "AE7958" else "75A56A")
        if garden then
            garden:Destroy()
        end
        garden = m
        s.landscape = m
        m.Parent = s.fixtures
        if purchase then
            reveal(m)
        end
    end
    for _, offer in ipairs(config.LANDSCAPE) do
        if s.profile.owned[offer.id] and not garden:FindFirstChild(offer.group) then
            local add = newLayer(garden, cf, offer.group)
            if purchase == offer then
                reveal(add.model)
            end
        end
    end
end
return PlotVisual
