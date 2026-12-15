local U = require(script.Parent.UI)
local C = require(game.ReplicatedStorage.GameConfig)
local Social = {}
local modes = {
    { "top", "Top Tracks" },
    { "trending", "Trending" },
    { "new", "New Releases" },
    { "artists", "Top Artists" },
    { "mine", "My Tracks" },
    { "promoted", "Promoted" },
}
local function cover(row, t)
    local hue = Color3.fromHSV((math.abs(t.authorId) + t.bpm) % 29 / 29, 0.72, 1)
    local art = U.rect(row, 10, 12, 66, 66, hue)
    U.gradient(art, hue, U.ink, 45)
    U.vinyl(art, 10, 10, 46, hue)
    U.text(art, t.bpm .. " BPM", 0, 46, 66, 18, 11, U.white, true)
end

function Social.Charts(a, p, w)
    local columns = if w < 650 then 3 else 6
    local tw = math.floor(w / columns)
    local mode = a.mode or "top"
    for i, tab in ipairs(modes) do
        U.button(
            p,
            tab[2],
            (i - 1) % columns * tw,
            math.floor((i - 1) / columns) * 48,
            tw - 5,
            42,
            tab[1] == mode and U.violet or U.card,
            function()
                a.mode = tab[1]
                a.open("Charts")
            end
        )
    end
    local y = 6 / columns * 48 + 3
    if mode == "mine" then
        U.text(
            p,
            "Perform at your plot or promote for $" .. C.CHART.promoteCost .. " / hour",
            4,
            y,
            w - 146,
            43,
            15,
            U.muted
        )
        U.button(p, "STOP SHOW", w - 134, y, 129, 42, U.red, function()
            a.send("stopShow")
        end)
    else
        local tip = if mode == "promoted"
            then "+$" .. C.CHART.reward .. " for any honest rating after 8 seconds"
            elseif mode == "artists" then "Artists ranked by HYPE across the top 24 tracks"
            else "Listen for 8 seconds to vote   •   4★ +1 HYPE   /   5★ +2"
        U.text(p, tip, 4, y, w - 105, 43, 15, U.muted)
        U.button(p, "STOP", w - 94, y, 89, 42, U.card, function()
            a.stop()
        end)
    end
    y += 55
    local loading = U.text(p, "Loading tracks…", 0, y, w, 60, 18, U.muted, true)
    task.spawn(function()
        while p.Parent and (a.loadingCharts or os.clock() < (a.nextQuery or 0)) do
            task.wait(0.1)
        end
        if not p.Parent then
            return
        end
        a.loadingCharts = true
        a.nextQuery = os.clock() + 0.65
        local ok, tracks = pcall(function()
            return a.query:InvokeServer(mode)
        end)
        a.loadingCharts = false
        if not p.Parent then
            return
        end
        if not ok or not tracks then
            loading.Text = "Chart unavailable"
            U.button(p, "RETRY", w / 2 - 70, y + 65, 140, 44, U.raised, function()
                a.open("Charts")
            end)
            return
        end
        if #tracks == 0 then
            loading.Text = mode == "mine" and "Release your first beat in Studio."
                or "No tracks in this chart yet."
            U.button(p, "OPEN STUDIO", w / 2 - 92, y + 65, 184, 44, U.lime, function()
                a.open("Studio")
            end)
            return
        end
        loading:Destroy()
        local me = game.Players.LocalPlayer.UserId
        for i, t in ipairs(tracks) do
            local row = U.rect(p, 2, y + (i - 1) * 150, w - 6, 139, U.card)
            local mine = t.authorId == me
            local promo = t.promoted > os.time()
            if promo then
                U.line(row, U.gold)
            end
            cover(row, t)
            local title = mode == "artists" and (t.authorName .. "   •   " .. t.artistHype .. " HYPE") or t.title
            U.text(row, "#" .. i .. "   " .. title, 88, 7, w - 114, 25, 18, U.white)
            U.text(row, mode == "artists" and t.title or t.authorName, 88, 33, w - 112, 22, 15, U.muted)
            local rating = t.voteCount > 0 and string.format("%.2f", t.voteSum / t.voteCount) or "—"
            U.text(
                row,
                "★ "
                    .. rating
                    .. "  ("
                    .. t.voteCount
                    .. ")     ▶ "
                    .. t.listens
                    .. "     "
                    .. t.hype
                    .. " HYPE"
                    .. (promo and "    •   AD" or ""),
                88,
                56,
                w - 113,
                23,
                14,
                U.gold
            )
            local play
            play = U.button(row, "▶  PLAY", 10, 88, 94, 41, U.lime, function()
                if a.listening == t.id then
                    a.stop()
                    return
                end
                a.play(t.pattern, t.bpm, t.id)
                a.playingButton = play
                play.Text = "■  STOP"
                a.notice("Playing   •   " .. t.title)
            end)
            play.Name = "Listen"
            if mine then
                local bw = (w - 139) / 2
                U.button(
                    row,
                    a.state.showTrackId == t.id and "ON AIR" or "PERFORM",
                    113,
                    88,
                    bw,
                    41,
                    U.pink,
                    function()
                        a.stop()
                        a.send("perform", t.id)
                    end
                )
                U.button(
                    row,
                    promo and "PROMOTED" or "$" .. C.CHART.promoteCost .. " BOOST",
                    121 + bw,
                    88,
                    bw,
                    41,
                    promo and U.card or U.gold,
                    not promo and function()
                            a.send("promote", t.id)
                        end or nil
                )
            else
                local step = (w - 125) / 5
                for stars = 1, 5 do
                    U.button(row, stars .. "★", 112 + (stars - 1) * step, 88, step - 4, 41, U.gold, function()
                        if a.listening ~= t.id then
                            a.notice("Play this track first")
                            return
                        end
                        a.send("vote", { id = t.id, stars = stars })
                    end)
                end
            end
        end
    end)
end

function Social.Inventory(a, p, w)
    local s = a.state
    U.text(
        p,
        s.gearCount .. " ITEMS    •    EQUIPPED  +" .. math.round(100 * s.gearBonus) .. "% INCOME",
        4,
        2,
        w - 8,
        31,
        20,
        U.lime
    )
    U.text(
        p,
        ("Free drop odds   •   Rare+ %.2f%%   →   %.2f%% with HYPE"):format(s.baseRare, s.rare),
        4,
        36,
        w - 8,
        28,
        15,
        U.muted
    )
    local cols = w > 640 and 3 or 2
    local width = math.floor((w - 10 * cols) / cols)
    local grid = U.rect(p, 3, 80, w - 6, math.ceil(#s.inventory / cols) * 184, U.ink, 0)
    U.grid(grid, width, 171, 10)
    for i, item in ipairs(s.inventory) do
        local c = Color3.fromHex(item.color)
        local card = U.rect(grid, 0, 0, width, 171, U.card)
        card.LayoutOrder = i
        local line = U.line(card, c, 2)
        if item.rarity == "Secret" then
            local grad = U.new(
                "UIGradient",
                line,
                {
                    Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, U.red),
                        ColorSequenceKeypoint.new(0.3, U.gold),
                        ColorSequenceKeypoint.new(0.55, U.lime),
                        ColorSequenceKeypoint.new(0.8, U.blue),
                        ColorSequenceKeypoint.new(1, U.pink),
                    }),
                }
            )
            game:GetService("TweenService")
                :Create(
                    grad,
                    TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
                    { Rotation = 360 }
                )
                :Play()
        end
        U.vinyl(card, 12, 15, 37, c)
        U.text(card, string.upper(item.rarity), 58, 10, width - 65, 22, 14, c)
        U.text(
            card,
            "×" .. item.count .. "   /   " .. string.format("%.3f%%", item.chance),
            58,
            33,
            width - 65,
            21,
            13
        )
        U.text(card, item.name, 8, 62, width - 16, 27, 17, U.white, true)
        U.text(card, "+" .. math.round(item.bonus * 100) .. "% income", 8, 91, width - 16, 22, 14, c, true)
        local active = i == s.equipped
        U.button(
            card,
            active and "EQUIPPED" or (item.count > 0 and "EQUIP" or "LOCKED"),
            10,
            120,
            width - 20,
            40,
            active and U.lime or item.count > 0 and U.violet or U.panel,
            item.count > 0 and not active and function()
                a.send("equip", i)
            end or nil
        )
    end
end

function Social.Rewards(a, p, w)
    local f = U.rect(p, 3, 5, w - 7, 182, U.card)
    U.line(f, U.gold, 2)
    U.crown(f, 24, 28, 23, U.gold)
    U.text(f, "FREE GEAR DROP", 101, 15, w - 123, 34, 22, U.gold)
    U.text(f, "Every " .. (C.DROP_SECONDS / 60) .. " minutes played", 101, 49, w - 123, 24, 16, U.muted)
    local progress = U.bar(f, 17, 89, w - 44, 0, U.gold)
    local btn = U.button(f, "", 17, 115, w - 43, 48, U.lime, function()
        if a.state.waitSeconds == 0 then
            a.send("claim", "time")
        end
    end)
    a.update = function()
        local left = a.state.waitSeconds
        progress.Size = UDim2.fromOffset((w - 44) * (1 - left / C.DROP_SECONDS), 7)
        btn.BackgroundColor3 = left == 0 and U.lime or U.raised
        btn.Text = left == 0 and "CLAIM FREE DROP"
            or ("NEXT DROP   •   %02d:%02d"):format(math.floor(left / 60), left % 60)
    end
    a.update()
    U.text(p, "STUDIO MILESTONES", 6, 216, w - 15, 35, 20)
    local reward = a.state.buildReward
    local name = reward and a.state.inventory[math.min(5, math.ceil(reward / 2) + 1)].name
    U.text(
        p,
        reward and C.STAGES[reward] .. "   •   " .. name or "Complete a stage to earn its equipment.",
        6,
        257,
        w - 15,
        35,
        16,
        U.muted
    )
    U.button(p, reward and "CLAIM GEAR" or "MY STUDIO", 6, 310, w - 16, 48, U.violet, function()
        if reward then
            a.send("claim", "build")
        else
            a.open("Tycoon")
        end
    end)
    U.button(p, "INVENTORY   /   DROP ODDS", 6, 380, w - 16, 49, U.raised, function()
        a.open("Inventory")
    end)
end
return Social
