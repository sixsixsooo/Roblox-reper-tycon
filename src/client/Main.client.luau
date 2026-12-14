local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local MarketplaceService = game:GetService("MarketplaceService")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("GameConfig"))
local sounds = require(ReplicatedStorage:WaitForChild("SoundLibrary"))
local remotes = ReplicatedStorage:WaitForChild("RapperRemotes")
local action = remotes:WaitForChild("Action")
local stateEvent = remotes:WaitForChild("State")
local noticeEvent = remotes:WaitForChild("Notice")
local query = remotes:WaitForChild("Query")

local currentState = nil
local currentTab = "TYCOON"
local pattern = {}
local bpm = 120
local draftTitle = ""
local playbackToken = 0
local selectedTrack = nil
local samplePlayers = {}
local stopPlayback

for lane = 1, Config.TRACK_LANES do
    pattern[lane] = {}
    for step = 1, Config.TRACK_STEPS do pattern[lane][step] = false end
    local sample = Instance.new("Sound")
    sample.Name = sounds[lane].name
    sample.Volume = 0.6
    if sounds[lane].id > 0 then sample.SoundId = "rbxassetid://" .. sounds[lane].id end
    sample.Parent = SoundService
    samplePlayers[lane] = sample
end

local palette = {
    background = Color3.fromRGB(25, 23, 42), panel = Color3.fromRGB(42, 37, 65),
    card = Color3.fromRGB(61, 53, 89), accent = Color3.fromRGB(180, 95, 255),
    white = Color3.fromRGB(250, 247, 255), muted = Color3.fromRGB(182, 175, 207),
    green = Color3.fromRGB(93, 231, 173), red = Color3.fromRGB(255, 105, 139),
}

local gui = Instance.new("ScreenGui")
gui.Name = "RapperTycoonUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = object
end

local function frame(parent, name, size, position, color)
    local f = Instance.new("Frame")
    f.Name = name
    f.Size = size
    f.Position = position
    f.BackgroundColor3 = color or palette.panel
    f.BorderSizePixel = 0
    f.Parent = parent
    corner(f)
    return f
end

local function text(parent, value, size, position, fontSize, color, alignment)
    local label = Instance.new("TextLabel")
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = value
    label.TextColor3 = color or palette.white
    label.TextSize = fontSize or 18
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = alignment or Enum.TextXAlignment.Left
    label.TextWrapped = true
    label.Parent = parent
    return label
end

local function button(parent, value, size, position, color, callback)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = position
    b.BackgroundColor3 = color or palette.accent
    b.BorderSizePixel = 0
    b.Text = value
    b.TextColor3 = palette.white
    b.TextSize = 16
    b.Font = Enum.Font.GothamBold
    b.TextWrapped = true
    b.Parent = parent
    corner(b, 9)
    if callback then b.MouseButton1Click:Connect(callback) end
    return b
end

local function clearChildren(parent)
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("GuiObject") or child:IsA("UIListLayout") then child:Destroy() end
    end
end

local function shortNumber(number)
    number = math.floor(number or 0)
    if number >= 1000000000 then return string.format("%.1fB", number / 1000000000) end
    if number >= 1000000 then return string.format("%.1fM", number / 1000000) end
    if number >= 10000 then return string.format("%.1fK", number / 1000) end
    return tostring(number)
end

local hud = frame(gui, "HUD", UDim2.new(1, -24, 0, 68), UDim2.fromOffset(12, 58), palette.background)
text(hud, "RAPPER TYCOON", UDim2.new(0, 220, 1, 0), UDim2.fromOffset(18, 0), 22, palette.white)
local cashLabel = text(hud, "$100", UDim2.new(0, 175, 1, 0), UDim2.new(1, -540, 0, 0), 20, palette.green)
local fameLabel = text(hud, "★ 0", UDim2.new(0, 120, 1, 0), UDim2.new(1, -350, 0, 0), 20, palette.white)
local incomeLabel = text(hud, "+$5/s", UDim2.new(0, 180, 1, 0), UDim2.new(1, -210, 0, 0), 18, palette.muted)

local shell = frame(gui, "Menu", UDim2.new(0, 620, 0, 465), UDim2.new(0.5, -310, 0.5, -210), palette.background)
shell.Visible = false
button(gui, "STUDIO MENU", UDim2.fromOffset(170, 42), UDim2.new(0, 22, 1, -70), palette.accent, function()
    shell.Visible = not shell.Visible
    if not shell.Visible then stopPlayback() end
end)
local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MaxSize = Vector2.new(620, 465)
sizeConstraint.MinSize = Vector2.new(350, 320)
sizeConstraint.Parent = shell
local scale = Instance.new("UIScale")
scale.Scale = math.min(1, workspace.CurrentCamera.ViewportSize.X / 690, workspace.CurrentCamera.ViewportSize.Y / 580)
scale.Parent = shell
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    local viewport = workspace.CurrentCamera.ViewportSize
    scale.Scale = math.min(1, viewport.X / 690, viewport.Y / 580)
end)
text(shell, "YOUR RAP CAREER", UDim2.new(1, -40, 0, 44), UDim2.fromOffset(20, 10), 23)
local tabs = frame(shell, "Tabs", UDim2.new(1, -40, 0, 44), UDim2.fromOffset(20, 60), palette.panel)
local body = frame(shell, "Body", UDim2.new(1, -40, 1, -126), UDim2.fromOffset(20, 114), palette.panel)
local noticeLabel = text(gui, "", UDim2.new(0, 450, 0, 40), UDim2.new(0.5, -225, 0, 88), 17, palette.white, Enum.TextXAlignment.Center)
noticeLabel.BackgroundColor3 = palette.card
noticeLabel.BackgroundTransparency = 0.1
noticeLabel.Visible = false
corner(noticeLabel)

local function showNotice(message)
    noticeLabel.Text = tostring(message)
    noticeLabel.Visible = true
    local stamp = os.clock()
    noticeLabel:SetAttribute("Stamp", stamp)
    task.delay(3, function()
        if noticeLabel:GetAttribute("Stamp") == stamp then noticeLabel.Visible = false end
    end)
end

stopPlayback = function()
    playbackToken += 1
    for _, sample in ipairs(samplePlayers) do sample:Stop() end
end

local function playPattern(notes, tempo)
    stopPlayback()
    playbackToken += 1
    local token = playbackToken
    task.spawn(function()
        local step = 1
        while token == playbackToken do
            for lane = 1, Config.TRACK_LANES do
                if notes[lane] and notes[lane][step] and sounds[lane].id > 0 then
                    local sample = samplePlayers[lane]
                    sample.TimePosition = 0
                    sample:Play()
                end
            end
            step = step % Config.TRACK_STEPS + 1
            task.wait(60 / tempo / 4)
        end
    end)
end

local function renderTycoon()
    clearChildren(body)
    text(body, "Build your studio", UDim2.new(1, -30, 0, 35), UDim2.fromOffset(16, 8), 21)
    text(body, "Music making is optional. Your studio earns cash every second.", UDim2.new(1, -30, 0, 38), UDim2.fromOffset(16, 44), 14, palette.muted)
    local list = Instance.new("ScrollingFrame")
    list.Name = "UpgradeList"
    list.Size = UDim2.new(1, -28, 1, -98)
    list.Position = UDim2.fromOffset(14, 88)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 4
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.CanvasSize = UDim2.fromOffset(0, 0)
    list.Parent = body
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list
    for index, upgrade in ipairs(Config.UPGRADES) do
        local row = frame(list, upgrade.id, UDim2.new(1, -7, 0, 60), UDim2.fromOffset(0, 0), palette.card)
        row.LayoutOrder = index
        text(row, upgrade.name, UDim2.new(0.48, 0, 0, 28), UDim2.fromOffset(14, 4), 17)
        text(row, "+$" .. upgrade.income .. "/s  •  +" .. upgrade.fame .. " fame", UDim2.new(0.52, 0, 0, 24), UDim2.fromOffset(14, 31), 13, palette.muted)
        local owned = currentState and currentState.owned[upgrade.id]
        button(row, owned and "OWNED" or "$" .. shortNumber(upgrade.price), UDim2.fromOffset(112, 42), UDim2.new(1, -124, 0, 9), owned and palette.panel or upgrade.color, function()
            if not owned then action:FireServer("buy", upgrade.id) end
        end)
    end
end

local function renderEditor()
    clearChildren(body)
    text(body, "BEAT LAB", UDim2.new(0.5, 0, 0, 35), UDim2.fromOffset(16, 8), 21)
    text(body, "4 tracks • 16 steps", UDim2.new(0.5, 0, 0, 30), UDim2.new(0.5, 0, 0, 11), 14, palette.muted)
    local titleBox = Instance.new("TextBox")
    titleBox.Name = "TrackTitle"
    titleBox.Size = UDim2.new(1, -32, 0, 37)
    titleBox.Position = UDim2.fromOffset(16, 49)
    titleBox.BackgroundColor3 = palette.card
    titleBox.TextColor3 = palette.white
    titleBox.PlaceholderText = "Name your track"
    titleBox.Text = draftTitle
    titleBox.TextSize = 17
    titleBox.Font = Enum.Font.Gotham
    titleBox.ClearTextOnFocus = false
    titleBox.Parent = body
    titleBox:GetPropertyChangedSignal("Text"):Connect(function()
        draftTitle = titleBox.Text
    end)
    corner(titleBox)
    local grid = frame(body, "Grid", UDim2.new(1, -32, 0, 188), UDim2.fromOffset(16, 96), palette.background)
    for lane = 1, Config.TRACK_LANES do
        text(grid, sounds[lane].name, UDim2.fromOffset(65, 34), UDim2.fromOffset(5, 5 + (lane - 1) * 44), 12, sounds[lane].color)
        for step = 1, Config.TRACK_STEPS do
            local x = 70 + (step - 1) * 31
            local y = 6 + (lane - 1) * 44
            local cell = button(grid, "", UDim2.fromOffset(27, 34), UDim2.fromOffset(x, y), pattern[lane][step] and sounds[lane].color or palette.card, nil)
            cell.MouseButton1Click:Connect(function()
                pattern[lane][step] = not pattern[lane][step]
                cell.BackgroundColor3 = pattern[lane][step] and sounds[lane].color or palette.card
                if pattern[lane][step] and sounds[lane].id > 0 then
                    samplePlayers[lane].TimePosition = 0
                    samplePlayers[lane]:Play()
                end
            end)
        end
    end
    text(body, "BPM: " .. bpm, UDim2.fromOffset(100, 40), UDim2.fromOffset(18, 293), 17)
    button(body, "−", UDim2.fromOffset(36, 36), UDim2.fromOffset(122, 294), palette.card, function()
        bpm = math.max(70, bpm - 10)
        renderEditor()
    end)
    button(body, "+", UDim2.fromOffset(36, 36), UDim2.fromOffset(164, 294), palette.card, function()
        bpm = math.min(180, bpm + 10)
        renderEditor()
    end)
    button(body, "PLAY", UDim2.fromOffset(84, 36), UDim2.fromOffset(216, 294), palette.green, function() playPattern(pattern, bpm) end)
    button(body, "STOP", UDim2.fromOffset(84, 36), UDim2.fromOffset(307, 294), palette.red, stopPlayback)
    button(body, "PUBLISH", UDim2.fromOffset(156, 36), UDim2.new(1, -172, 0, 294), palette.accent, function()
        action:FireServer("publish", { title = titleBox.Text, pattern = pattern, bpm = bpm })
    end)
end

local function renderTrackList(which)
    clearChildren(body)
    text(body, which == "top" and "TOP TRACKS" or "MY TRACKS", UDim2.new(0.65, 0, 0, 36), UDim2.fromOffset(16, 8), 21)
    if which == "mine" then
        text(body, "Play a beat at your studio. Nearby friends can rap using Roblox voice chat.", UDim2.new(1, -32, 0, 38), UDim2.fromOffset(16, 44), 13, palette.muted)
        button(body, "STOP SHOW", UDim2.fromOffset(115, 34), UDim2.new(1, -131, 0, 9), palette.red, function()
            action:FireServer("stopShow")
            showNotice("Live beat stopped")
        end)
    end
    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -32, 1, which == "mine" and -97 or -110)
    list.Position = UDim2.fromOffset(16, which == "mine" and 88 or 48)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 4
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.CanvasSize = UDim2.fromOffset(0, 0)
    list.Parent = body
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list
    local ok, tracks = pcall(function() return query:InvokeServer(which) end)
    if not ok or type(tracks) ~= "table" then tracks = {} end
    if #tracks == 0 then
        text(list, which == "top" and "No tracks yet. Be the first!" or "Publish a beat in Beat Lab.", UDim2.new(1, -10, 0, 70), UDim2.fromOffset(0, 0), 16, palette.muted)
    end
    for index, track in ipairs(tracks) do
        local row = frame(list, "Track" .. index, UDim2.new(1, -8, 0, which == "mine" and 104 or 74), UDim2.fromOffset(0, 0), palette.card)
        row.LayoutOrder = index
        text(row, track.title or "Untitled", UDim2.new(1, which == "mine" and -24 or -132, 0, 29), UDim2.fromOffset(12, 5), 17)
        text(row, "by " .. (track.authorName or "Artist") .. "  •  " .. (track.voteCount or 0) .. " ratings", UDim2.new(1, which == "mine" and -24 or -132, 0, 24), UDim2.fromOffset(12, 36), 13, palette.muted)
        button(row, "LISTEN", which == "mine" and UDim2.fromOffset(94, 31) or UDim2.fromOffset(105, 42), which == "mine" and UDim2.fromOffset(12, 66) or UDim2.new(1, -117, 0, 16), palette.accent, function()
            selectedTrack = track
            action:FireServer("listen", track.id)
            playPattern(track.pattern, track.bpm)
            showNotice("Now playing: " .. track.title)
        end)
        if which == "mine" then
            local bonusButton = button(row, currentState and currentState.activeTrackId == track.id and "BONUS ON" or "USE BONUS", UDim2.fromOffset(110, 31), UDim2.fromOffset(114, 66), palette.green, function()
                action:FireServer("activate", track.id)
            end)
            bonusButton.Name = "BonusButton"
            bonusButton:SetAttribute("TrackId", track.id)
            local performButton = button(row, currentState and currentState.showTrackId == track.id and "ON AIR" or "PERFORM", UDim2.fromOffset(118, 31), UDim2.fromOffset(232, 66), palette.red, function()
                action:FireServer("perform", track.id)
            end)
            performButton.Name = "PerformButton"
            performButton:SetAttribute("TrackId", track.id)
        end
    end
    if which == "top" then
        local rating = frame(body, "Rating", UDim2.new(1, -32, 0, 45), UDim2.new(0, 16, 1, -52), palette.background)
        text(rating, "RATE PLAYING TRACK", UDim2.fromOffset(180, 40), UDim2.fromOffset(10, 2), 14)
        for stars = 1, 5 do
            button(rating, tostring(stars) .. "★", UDim2.fromOffset(56, 32), UDim2.fromOffset(190 + (stars - 1) * 64, 6), palette.card, function()
                if selectedTrack then action:FireServer("vote", { id = selectedTrack.id, stars = stars })
                else showNotice("Choose a track to listen first") end
            end)
        end
    end
end

local function renderShop()
    clearChildren(body)
    text(body, "ROBUX SHOP", UDim2.new(1, -30, 0, 40), UDim2.fromOffset(16, 8), 21)
    text(body, "Support your studio with optional upgrades.", UDim2.new(1, -30, 0, 32), UDim2.fromOffset(16, 48), 14, palette.muted)
    local vip = frame(body, "VIP", UDim2.new(1, -32, 0, 100), UDim2.fromOffset(16, 91), palette.card)
    text(vip, "VIP STUDIO", UDim2.new(1, -155, 0, 35), UDim2.fromOffset(15, 8), 19)
    text(vip, "+25% cash income • one-time pass", UDim2.new(1, -155, 0, 44), UDim2.fromOffset(15, 43), 14, palette.muted)
    button(vip, currentState and currentState.vip and "ACTIVE" or (Config.VIP_PASS_ID > 0 and "VIEW PRICE" or "UNAVAILABLE"), UDim2.fromOffset(127, 48), UDim2.new(1, -143, 0, 25), palette.accent, function()
        if currentState and currentState.vip then return end
        if Config.VIP_PASS_ID > 0 then
            local ok, err = pcall(function()
                MarketplaceService:PromptGamePassPurchase(player, Config.VIP_PASS_ID)
            end)
            if not ok then showNotice("VIP purchase unavailable; check Output") warn("VIP purchase prompt failed", err) end
        else showNotice("Pass is not configured yet") end
    end)
    local cashPack = frame(body, "CashPack", UDim2.new(1, -32, 0, 100), UDim2.fromOffset(16, 203), palette.card)
    text(cashPack, "$10,000 CASH", UDim2.new(1, -155, 0, 35), UDim2.fromOffset(15, 8), 19)
    text(cashPack, "Instant studio cash • repeatable product", UDim2.new(1, -155, 0, 44), UDim2.fromOffset(15, 43), 14, palette.muted)
    button(cashPack, "VIEW PRICE", UDim2.fromOffset(127, 48), UDim2.new(1, -143, 0, 25), palette.green, function()
        if Config.CASH_PRODUCT_ID > 0 then MarketplaceService:PromptProductPurchase(player, Config.CASH_PRODUCT_ID)
        else showNotice("Product is not configured yet") end
    end)
end

local function render()
    if currentState then
        cashLabel.Text = "$" .. shortNumber(currentState.cash)
        fameLabel.Text = "★ " .. shortNumber(currentState.fame)
        incomeLabel.Text = "+$" .. shortNumber(currentState.income) .. "/s"
    end
    if currentTab == "TYCOON" then renderTycoon()
    elseif currentTab == "BEAT LAB" then renderEditor()
    elseif currentTab == "TOP" then renderTrackList("top")
    elseif currentTab == "MY TRACKS" then renderTrackList("mine")
    elseif currentTab == "SHOP" then renderShop() end
end

local tabNames = { "TYCOON", "BEAT LAB", "TOP", "MY TRACKS", "SHOP" }
for index, name in ipairs(tabNames) do
    button(tabs, name, UDim2.new(0.2, -5, 1, -8), UDim2.new((index - 1) * 0.2, 4, 0, 4), palette.card, function()
        currentTab = name
        render()
    end)
end

stateEvent.OnClientEvent:Connect(function(state)
    local previous = currentState
    currentState = state
    cashLabel.Text = "$" .. shortNumber(state.cash)
    fameLabel.Text = "★ " .. shortNumber(state.fame)
    incomeLabel.Text = "+$" .. shortNumber(state.income) .. "/s"
    if currentTab == "TYCOON" and (not previous or previous.income ~= state.income) then renderTycoon() end
    if currentTab == "MY TRACKS" and previous and (previous.showTrackId ~= state.showTrackId or previous.activeTrackId ~= state.activeTrackId) then
        for _, child in ipairs(body:GetDescendants()) do
            if child:IsA("TextButton") then
                if child.Name == "PerformButton" then
                    child.Text = child:GetAttribute("TrackId") == state.showTrackId and "ON AIR" or "PERFORM"
                elseif child.Name == "BonusButton" then
                    child.Text = child:GetAttribute("TrackId") == state.activeTrackId and "BONUS ON" or "USE BONUS"
                end
            end
        end
    elseif currentTab == "SHOP" and previous and previous.vip ~= state.vip then
        renderShop()
    end
end)
noticeEvent.OnClientEvent:Connect(showNotice)

local ok, state = pcall(function() return query:InvokeServer("state") end)
if ok and state then currentState = state end
render()
