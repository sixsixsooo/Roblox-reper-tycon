local U = require(script.Parent.UI)
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.GameConfig)
local sounds = require(RS:WaitForChild("SoundLibrary"))
local SoundService = game:GetService("SoundService")
local pattern = {}
local samplePlayers = {}
local playbackToken = 0
local draftTitle = ""
local bpm = 120
local fx = {}
local group = SoundService:WaitForChild("RapMusic")
local bus = U.new("SoundGroup", group, { Name = "BeatLab" })
local effects =
    { { "EQ", "EqualizerSoundEffect" }, { "ROOM", "ReverbSoundEffect" }, { "DELAY", "EchoSoundEffect" } }
for i, entry in ipairs(effects) do
    fx[i] = U.new(entry[2], bus, { Enabled = false })
end
fx[1].LowGain = 4
fx[1].HighGain = 2
fx[2].WetLevel = -16
fx[3].WetLevel = -14
fx[3].Delay = 0.25
for lane = 1, Config.TRACK_LANES do
    pattern[lane] = table.create(Config.TRACK_STEPS, false)
    local sample = Instance.new("Sound")
    sample.Name = sounds[lane].name
    sample.Volume = 0.6
    sample.SoundGroup = bus
    if sounds[lane].id > 0 then
        sample.SoundId = "rbxassetid://" .. sounds[lane].id
    end
    sample.Parent = SoundService
    samplePlayers[lane] = sample
end

local function hit(lane)
    if sounds[lane].id <= 0 then
        return
    end
    local sample = samplePlayers[lane]
    sample.TimePosition = 0
    sample:Play()
end
local function init(a)
    function a.applySettings()
        group.Volume = a.options.music and 1 or 0
    end
    function a.stop()
        playbackToken += 1
        for _, sample in ipairs(samplePlayers) do
            sample:Stop()
        end
        if a.listening then
            a.send("unlisten")
        end
        if a.playingButton then
            if a.playingButton.Parent then
                a.playingButton.Text = "▶  PLAY"
            end
            a.playingButton = nil
        end
        a.listening = nil
        if a.mark then
            a.mark(0)
        end
    end
    function a.play(notes, tempo, id)
        a.stop()
        a.listening = id
        for _, sample in ipairs(samplePlayers) do
            sample.SoundGroup = id and group or bus
        end
        if id then
            a.send("listen", id)
        end
        local token = playbackToken
        task.spawn(function()
            local step = 1
            local deadline = os.clock()
            while token == playbackToken do
                if not id and a.mark then
                    a.mark(step)
                end
                for lane = 1, Config.TRACK_LANES do
                    if notes[lane] and notes[lane][step] then
                        hit(lane)
                    end
                end
                step = step % Config.TRACK_STEPS + 1
                deadline += 60 / (if id then tempo else bpm) / 4
                task.wait(math.max(0, deadline - os.clock()))
            end
        end)
    end
    function a.pages.Studio(_, p, w)
        for _, sample in ipairs(samplePlayers) do
            sample.SoundGroup = bus
        end
        local title = U.new(
            "TextBox",
            p,
            {
                Text = draftTitle,
                PlaceholderText = "Name your track",
                PlaceholderColor3 = U.muted,
                TextColor3 = U.white,
                TextSize = 17,
                Font = Enum.Font.GothamBold,
                ClearTextOnFocus = false,
                BackgroundColor3 = U.card,
                Size = UDim2.fromOffset(w - 191, 45),
                Position = UDim2.fromOffset(1, 1),
            }
        )
        U.round(title)
        title:GetPropertyChangedSignal("Text"):Connect(function()
            draftTitle = title.Text
        end)
        local tempo = U.text(p, bpm .. " BPM", w - 144, 0, 96, 46, 16, U.white, true)
        for _, dir in ipairs({ -1, 1 }) do
            U.button(p, dir < 0 and "−" or "+", dir < 0 and w - 185 or w - 45, 1, 42, 44, U.raised, function()
                bpm = math.clamp(bpm + dir * 2, 70, 180)
                tempo.Text = bpm .. " BPM"
            end)
        end
        U.text(p, "BEAT LAB    /    STEP SEQUENCER", 3, 61, w - 10, 26, 17, U.lime)
        local cols = w < 620 and 8 or 16
        local marks = {}
        local cell = (w - 77) / cols
        for step = 1, Config.TRACK_STEPS do
            local x = 72 + ((step - 1) % cols) * cell
            local y = 91 + math.floor((step - 1) / cols) * 220
            marks[step] = U.text(p, tostring(step), x, y, cell - 4, 23, 14, U.muted, true)
            for lane = 1, Config.TRACK_LANES do
                local cy = y + 25 + (lane - 1) * 46
                if (step - 1) % cols == 0 then
                    U.text(p, sounds[lane].name, 1, cy, 67, 42, 14, sounds[lane].color)
                end
                local off = if math.floor((step - 1) / 4) % 2 == 0 then U.card else U.raised
                local function fill()
                    return pattern[lane][step] and sounds[lane].color or off
                end
                local b
                b = U.button(p, "", x, cy, cell - 4, 40, fill(), function()
                    pattern[lane][step] = not pattern[lane][step]
                    b.BackgroundColor3 = fill()
                    if pattern[lane][step] then
                        hit(lane)
                    end
                end)
            end
        end
        local current = 0
        a.mark = function(step)
            if marks[current] then
                marks[current].TextColor3 = U.muted
            end
            if marks[step] then
                marks[step].TextColor3 = U.lime
            end
            current = step
        end
        local y = 91 + 220 * 16 / cols
        local width = (w - 4) / 3
        U.button(p, "▶  PLAY", 1, y, width - 5, 49, U.lime, function()
            a.play(pattern, bpm)
        end)
        U.button(p, "■  STOP", width + 1, y, width - 5, 49, U.red, a.stop)
        U.button(p, "RELEASE", 2 * width + 1, y, width - 5, 49, U.violet, function()
            a.send("publish", { title = draftTitle, pattern = pattern, bpm = bpm })
        end)
        U.text(p, "MONITOR FX    /    PREVIEW ONLY", 2, y + 61, w - 6, 25, 14, U.muted)
        for i, entry in ipairs(effects) do
            local b
            b = U.button(
                p,
                entry[1],
                1 + (i - 1) * width,
                y + 95,
                width - 5,
                42,
                fx[i].Enabled and U.lime or U.card,
                function()
                    fx[i].Enabled = not fx[i].Enabled
                    b.BackgroundColor3 = fx[i].Enabled and U.lime or U.card
                    b.TextColor3 = fx[i].Enabled and U.ink or U.white
                end
            )
        end
        U.button(p, "MY TRACKS  /  PERFORM LIVE", 1, y + 152, w - 8, 43, U.raised, function()
            a.mode = "mine"
            a.open("Charts")
        end)
    end
end
return init
