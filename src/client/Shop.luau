local U = require(script.Parent.UI)
local C = require(game.ReplicatedStorage.GameConfig)
local Market = game:GetService("MarketplaceService")
local player = game.Players.LocalPlayer

local function shimmer(parent)
    local f = U.rect(parent, 0, 0, parent.Size.X.Offset, parent.Size.Y.Offset, U.white, 15)
    f.BackgroundTransparency = 0.76
    local gloss = U.new(
        "UIGradient",
        f,
        {
            Offset = Vector2.new(-1, 0),
            Rotation = 22,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.39, 1),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(0.61, 1),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }
    )
    game:GetService("TweenService")
        :Create(
            gloss,
            TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 2),
            { Offset = Vector2.new(1, 0) }
        )
        :Play()
end
return function(a, p, w)
    local banner = U.rect(p, 3, 4, w - 7, 91, U.card, 15)
    U.gradient(banner, Color3.fromHex("76368E"), Color3.fromHex("361F36"), 24)
    U.line(banner, U.gold, 2)
    if a.options.effects then
        shimmer(banner)
    end
    U.crown(banner, 24, 31, 25, U.gold)
    U.text(banner, "VIP   /   STUDIO", 103, 12, w - 126, 34, 25, U.gold)
    U.text(banner, "Earn 25% more studio cash", 103, 49, w - 126, 26, 16)
    local cols = w >= 680 and 3 or 2
    local width = math.floor((w - cols * 12) / cols)
    local grid = U.rect(p, 4, 112, w - 8, math.ceil(#C.OFFERS / cols) * 175, U.ink, 0)
    U.grid(grid, width, 162, 12)
    for i, offer in ipairs(C.OFFERS) do
        local name, desc, kind, id = unpack(offer)
        local card = U.rect(grid, 0, 0, width, 162, U.panel, 15)
        card.LayoutOrder = i
        local vip = kind == "VIP"
        local promote = kind == "Promote"
        local c = if vip then U.gold elseif promote then U.blue elseif kind == "Cash" then U.lime else U.violet
        U.gradient(card, U.card, U.ink, 68)
        U.line(card, c, vip and 2 or 1)
        if vip then
            U.crown(card, width / 2 - 13, 15, 13, c)
        else
            U.vinyl(card, width / 2 - 15, 9, 30, c)
        end
        U.text(card, name, 7, 44, width - 14, 26, 19, U.white, true)
        U.text(card, desc, 7, 70, width - 14, 30, 14, U.muted, true)
        local owned = vip and a.state.vip
        local enabled = promote or (id > 0 and not owned and not a.state.volatile)
        local label = if owned
            then "ACTIVE"
            elseif promote then "MY TRACKS"
            elseif enabled then "VIEW PRICE"
            else "UNAVAILABLE"
        U.button(card, label, 10, 106, width - 20, 44, enabled and c or U.card, enabled and function()
            if promote then
                a.mode = "mine"
                a.open("Charts")
                return
            end
            local ok = pcall(function()
                if vip then
                    Market:PromptGamePassPurchase(player, id)
                elseif kind == "Cash" then
                    Market:PromptProductPurchase(player, id)
                end
            end)
            if not ok then
                a.notice("Store unavailable. Try again later.")
            end
        end or nil)
    end
end
