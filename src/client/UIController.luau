local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local U = require(script.Parent.UI)
local C = require(RS:WaitForChild("GameConfig"))
local player = Players.LocalPlayer
local ui = {}
local tabs = { "Tycoon", "Studio", "Charts", "Inventory", "Shop", "Rewards", "Settings" }
local colors = { U.lime, U.pink, U.blue, U.violet, U.gold, U.red, U.muted }

local function tycoon(a, p, w)
    local s = a.state
    local item = C.UPGRADES[s.nextIndex]
    local f = U.rect(p, 3, 4, w - 6, 156, U.card)
    U.gradient(f, U.card, U.ink, 28)
    U.line(f, U.violet, 2)
    U.text(f, "P" .. s.plotIndex .. "   /   " .. string.upper(C.RESIDENCES[s.homeTier or 1]), 18, 10, w - 47, 32, 23)
    U.text(
        f,
        s.count .. " / " .. #C.UPGRADES .. " upgrades   •   " .. s.fame .. " fans",
        18,
        46,
        w - 46,
        23,
        16,
        U.muted
    )
    U.bar(f, 18, 77, w - 42, s.count / #C.UPGRADES, U.pink)
    local amount = U.text(f, "", 18, 95, w - 202, 45, 20, U.gold)
    a.update = function()
        amount.Text = "Vault   $" .. U.money(a.state.pending)
    end
    a.update()
    U.button(f, "GO TO VAULT", w - 172, 95, 148, 45, U.gold, function()
        a.travel("Vault")
    end)
    U.text(p, item and ("NEXT   /   " .. (item.slot=="Floor" and "RESIDENCE" or string.upper(item.slot)) .. "    L" .. (item.tier-1) .. "  →  L" .. item.tier) or "SKY PENTHOUSE", 5, 178, w, 24, 16, U.gold)
    local b = U.rect(p, 3, 211, w - 6, 105, U.card)
    U.text(b, item and item.name or "Music Empire complete", 15, 10, w - 187, 34, 21)
    U.text(
        b,
        item and ("$" .. U.money(item.price) .. "    •    +$" .. U.money(item.income) .. "/s") or "All 48 upgrades owned",
        15,
        52,
        w - 187,
        32,
        16,
        U.lime
    )
    U.button(b, item and "FIND PAD" or "HOME", w - 164, 31, 141, 45, U.lime, function()
        a.travel(item and "Build" or "Home")
    end)
    U.text(p, item and "Step on the sage pad to upgrade. Collect cash if the pad is rose." or "All rooms complete. Use the private lift upstairs to reach the roof.", 6, 322, w - 15, 44, 15, U.muted)
    U.button(p, "MY STUDIO", 6, 382, w / 3 - 13, 45, U.raised, function()
        a.travel("Home")
    end)
    U.button(p, "SPAWN PLAZA", w / 3 + 6, 382, w / 3 - 13, 45, U.raised, function()
        a.travel("Plaza")
    end)
    U.button(p, "DISTRICT  ↓", 2*w / 3 + 6, 382, w / 3 - 13, 45, U.blue, function()
        p.CanvasPosition=Vector2.new(0,p.AbsoluteCanvasSize.Y)
    end)
    U.text(
        p,
        ("HYPE %d    •    +%g%% income    •    %d ratings"):format(s.hype, s.bonus * 100, s.ratings),
        6,
        441,
        w - 12,
        32,
        17,
        U.pink
    )
    U.text(
        p,
        ("Rare+   %.2f%%   →   %.2f%%   •   +%g%% fans  +%d"):format(
            s.baseRare,
            s.rare,
            s.fanBonus * 100,
            s.hype * C.HYPE.fansPerPoint
        ),
        6,
        478,
        w - 12,
        32,
        16,
        U.blue
    )
    local offer=C.LANDSCAPE[s.nextGarden]
    if offer then
        U.button(p,"GARDEN    /    "..string.upper(offer.name).."    •    $"..U.money(offer.price),6,520,w-13,43,U.gold,function()
            a.travel("Garden")
        end)
    else
        U.text(p,"Artist spaces   •   "..math.max(0,(s.homeTier or 1)-2),6,520,w-13,43,17,U.gold)
    end
    U.text(p,"SUNSET RECORDS DISTRICT",6,577,w-13,28,16,U.muted)
    for i,link in ipairs({{"TALENT HUB","TalentHub"},{"RECORDS","Records"},{"EVENT STAGE","Stage"},{"SHOP","Boutique"}}) do
        U.button(p,link[1],6+(i-1)%2*w/2,613+math.floor((i-1)/2)*54,w/2-13,45,U.raised,function()
            a.travel(link[2])
        end)
    end
end

local function settings(a, p, w)
    for i, entry in ipairs({
        { "Samples & live beats", "music" },
        { "District effects & shop shimmer", "effects" },
        { "Smooth counters", "smooth" },
    }) do
        local y = (i - 1) * 76
        local key = entry[2]
        U.text(p, entry[1], 10, y, w - 150, 56, 19)
        U.button(
            p,
            a.options[key] and "ON" or "OFF",
            w - 115,
            y + 7,
            105,
            42,
            a.options[key] and U.lime or U.raised,
            function()
                a.options[key] = not a.options[key]
                a.applySettings()
                a.open("Settings")
            end
        )
    end
    U.text(p, "Settings apply to this session.", 10, 242, w - 20, 28, 16, U.muted)
end

function ui.start(a)
    local gui = U.new(
        "ScreenGui",
        player:WaitForChild("PlayerGui"),
        {
            Name = "RapperTycoonUI",
            ResetOnSpawn = false,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            DisplayOrder = 4,
        }
    )
    local root = U.rect(gui, 0, 0, 1, 1, U.ink, 0)
    root.BackgroundTransparency = 1
    local scale = U.new("UIScale", root, {})
    local pages = a.pages
    pages.Tycoon = tycoon
    pages.Settings = settings
    local W, H, panelW, panelH, hud, menu, dock, stats, progress, toast, intro, shortcut, guide
    local playing = false
    local rendered = {}
    local camera = workspace.CurrentCamera
    local function introCamera()
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = CFrame.lookAt(Vector3.new(22, 30, 70), Vector3.new(57, 10, -55))
        camera.Focus = CFrame.new(0, 14, 22)
    end
    Run:BindToRenderStep("RapperIntro", Enum.RenderPriority.Camera.Value + 1, introCamera)
    local function close()
        a.page = nil
        a.update = nil
        a.stop()
        if menu then
            menu:Destroy()
            menu = nil
        end
        if dock then
            for _, b in ipairs(dock:GetChildren()) do
                if b:IsA("TextButton") then
                    b.BackgroundColor3 = U.panel
                    b.TextColor3 = colors[table.find(tabs, b.Name)] or U.white
                end
            end
        end
        if shortcut then
            shortcut.Visible = playing
        end
    end
    function a.travel(where)
        close()
        a.send("travel", where)
    end
    function a.open(name, keep)
        if not playing or not pages[name] then
            return
        end
        local previous = menu and menu:FindFirstChild("Content")
        local scroll = if keep and previous then previous.CanvasPosition else Vector2.zero
        close()
        a.page = name
        shortcut.Visible = false
        for _, b in ipairs(dock:GetChildren()) do
            if b:IsA("TextButton") then
                b.BackgroundColor3 = b.Name == name and U.violet or U.panel
                if b.Name == name then
                    b.TextColor3 = U.white
                end
            end
        end
        local x, y = (W - panelW) / 2, (H - panelH) / 2
        menu = U.rect(root, x, y, panelW, panelH, U.ink, 19)
        menu.ZIndex = 4
        U.line(menu, name == "Shop" and U.gold or U.violet, 2)
        local head = U.rect(menu, 3, 3, panelW - 6, 55, U.panel, 16)
        U.gradient(head, U.raised, U.ink, 12)
        U.crown(head, 19, 17, 14, name == "Shop" and U.gold or U.lime)
        U.text(head, name == "Shop" and "PREMIUM SHOP" or string.upper(name), 67, 5, panelW - 154, 43, 24)
        U.button(head, "×", panelW - 60, 6, 42, 42, U.raised, close)
        local body = U.scroll(menu, 12, 68, panelW - 24, panelH - 80)
        body.Name = "Content"
        pages[name](a, body, panelW - 33)
        if keep then
            task.defer(function()
                if body.Parent then
                    body.CanvasPosition = scroll
                end
            end)
        else
            local anim = U.new("UIScale", menu, { Scale = 0.97 })
            U.tween(anim, 0.17, { Scale = 1 })
        end
    end
    function a.notice(msg)
        if not toast then
            return
        end
        toast.Text = msg
        toast.Visible = true
        toast.Position = UDim2.fromOffset((W - toast.Size.X.Offset) / 2, 61)
        U.tween(toast, 0.18, { Position = UDim2.fromOffset((W - toast.Size.X.Offset) / 2, 77) })
        local ref = toast
        local stamp = os.clock()
        ref:SetAttribute("At", stamp)
        task.delay(3, function()
            if ref.Parent and ref:GetAttribute("At") == stamp then
                ref.Visible = false
            end
        end)
    end
    local function draw(s, immediate)
        if not stats then
            return
        end
        local item = C.UPGRADES[s.nextIndex]
        local data = { s.cash, s.income, s.fame, s.level, s.hype, s.tracks }
        for i, n in ipairs(data) do
            if immediate or rendered[i] ~= n then
                rendered[i] = n
                if immediate or not a.options.smooth then
                    stats[i].Value = n
                else
                    U.tween(stats[i], 0.32, { Value = n })
                end
            end
        end
        progress.Size = UDim2.fromOffset((hud.Size.X.Offset - 12) * s.count / #C.UPGRADES, 5)
        guide.Text = if item
            then (
                s.cash >= item.price and "BUILD   •   " .. item.name .. "   $" .. U.money(item.price)
                or "COLLECT   •   $" .. U.money(s.pending) .. "   /   NEED $" .. U.money(item.price)
            )
            else "VAULT   •   $" .. U.money(s.pending)
        guide.BackgroundColor3 = item and s.cash >= item.price and U.lime or U.gold
        if a.update then
            a.update()
        end
    end
    function a.onState(s)
        local old = a.state
        a.state = s
        draw(s)
        if not a.page then
            return
        end
        if
            (a.page == "Tycoon" and (old.count ~= s.count or old.ratings ~= s.ratings or old.nextGarden~=s.nextGarden))
            or (a.page == "Shop" and old.vip ~= s.vip)
            or (a.page == "Rewards" and (old.claims ~= s.claims or old.count ~= s.count or old.gearCount ~= s.gearCount))
            or (a.page == "Inventory" and (old.gearCount ~= s.gearCount or old.equipped ~= s.equipped or old.hype ~= s.hype))
            or (
                a.page == "Charts"
                and (old.showTrackId ~= s.showTrackId or old.tracks ~= s.tracks or old.promoted ~= s.promoted)
            )
        then
            a.open(a.page, true)
        end
    end

    local function layout()
        local size = gui.AbsoluteSize
        if size.X < 100 or size.Y < 100 then
            return
        end
        local current = a.page
        close()
        for _, o in ipairs(root:GetChildren()) do
            if o ~= scale then
                o:Destroy()
            end
        end
        local portrait = size.X < size.Y
        local k = math.min(1.15, size.X / (portrait and 443 or 780), size.Y / 450)
        scale.Scale = k
        W, H = math.floor(size.X / k), math.floor(size.Y / k)
        root.Size = UDim2.fromOffset(W, H)
        panelW, panelH = math.min(W - 20, 894), math.min(H - 25, 628)
        if H > 620 then
            panelH = math.min(H - 158, 628)
        end
        local width = math.min(W - 14, 989)
        hud = U.rect(root, (W - width) / 2, 5, width, 65, U.ink, 15)
        hud.BackgroundTransparency = 0.1
        U.line(hud, U.edge)
        stats = {}
        local names = { "CASH", "PER SEC", "FANS", "LEVEL", "HYPE", "TRACKS" }
        local hues = { U.lime, U.gold, U.pink, U.blue, U.violet, U.white }
        for i, name in ipairs(names) do
            local x = (i - 1) * width / 6
            U.text(hud, name, x, 5, width / 6, 17, 13, hues[i], true)
            local number = U.text(hud, "0", x + 3, 22, width / 6 - 6, 29, 21, U.white, true)
            local val = U.new("NumberValue", number, {})
            val.Changed:Connect(function(n)
                number.Text = (i <= 2 and "$" or "")
                    .. (i == 2 and n < 100 and string.format("%.1f", n) or U.money(n))
            end)
            stats[i] = val
            if i > 1 then
                U.rect(hud, x, 12, 1, 34, U.raised, 0)
            end
        end
        progress = U.rect(hud, 6, 54, 1, 5, U.pink, 5)
        local dw = math.min(W - 16, 840)
        local mobile = W < 670 or (game:GetService("UserInputService").TouchEnabled and H < 620)
        dock = U.rect(root, (W - dw) / 2, mobile and 77 or H - 68, dw, 59, U.ink)
        U.line(dock, U.edge)
        for i, name in ipairs(tabs) do
            local tw = (dw - 8) / #tabs
            local b = U.button(dock, name, 6 + (i - 1) * tw, 5, tw - 4, 48, U.panel, function()
                if a.page == name then
                    close()
                else
                    a.open(name)
                end
            end)
            b.Name = name
            b.TextColor3 = colors[i]
        end
        local gw = math.min(W - 50, 350)
        shortcut = U.rect(root, (W - gw) / 2, mobile and 146 or 80, gw, 44, U.ink)
        guide = U.button(shortcut, "", 0, 0, gw, 44, U.lime, function()
            local item = C.UPGRADES[a.state.nextIndex]
            a.travel(item and a.state.cash >= item.price and "Build" or "Vault")
        end)
        draw(a.state, true)
        hud.Visible = playing
        shortcut.Visible = playing
        dock.Visible = playing
        if not playing then
            intro = U.rect(root, 0, 0, W, H, U.ink, 0)
            intro.BackgroundTransparency = 0.73
            local x = (W - 390) / 2
            local y = (H - 350) / 2
            U.logo(intro, x, y)
            U.text(intro, "BUILD  YOUR  MUSIC  EMPIRE", x, y + 192, 390, 32, 20, U.white, true).TextStrokeTransparency =
                0.25
            local play = U.button(intro, "▶   PLAY", x + 53, y + 245, 284, 72, U.lime, function()
                playing = true
                Run:UnbindFromRenderStep("RapperIntro")
                camera.CameraType = Enum.CameraType.Custom
                if player.Character then
                    camera.CameraSubject = player.Character:FindFirstChildOfClass("Humanoid")
                    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local home = hrp.CFrame
                        camera.CFrame = CFrame.lookAt(home * Vector3.new(0, 6.7, 17), home * Vector3.new(0, 0.7, -18))
                    end
                end
                intro:Destroy()
                hud.Visible = true
                shortcut.Visible = true
                dock.Visible = true
                a.travel("Plaza")
                if a.state.volatile then
                    a.notice("Practice session • progress stays here until exit")
                end
            end)
            play:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = 32
            U.gradient(play, U.lime, Color3.fromHex("62CE19"))
            U.line(play, U.white, 3)
        end
        toast = U.text(root, "", 0, 0, math.min(W - 22, 510), 52, 17, U.white, true)
        toast.ZIndex = 10
        toast.BackgroundColor3 = U.panel
        toast.BackgroundTransparency = 0.03
        toast.Visible = false
        U.round(toast)
        U.line(toast, U.pink, 2)
        if current then
            a.open(current)
        end
    end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    layout()
    game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt, who)
        local name = prompt:GetAttribute("Menu")
        if who == player and name then
            a.open(name)
        end
    end)
    game:GetService("UserInputService").InputBegan:Connect(function(input, used)
        if not used and input.KeyCode == Enum.KeyCode.B and playing then
            if a.page then
                close()
            else
                a.open("Tycoon")
            end
        end
    end)
end
return ui
