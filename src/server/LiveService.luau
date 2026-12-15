local SoundLibrary = require(game.ReplicatedStorage.SoundLibrary)
local Config = require(game.ReplicatedStorage.GameConfig)
local Chart = require(script.Parent.ChartService)
local Live = {}
local stageSounds, showTokens = {}, {}
function Live.setup(plots)
    for index, plot in ipairs(plots) do
        local source = Instance.new("Part")
        source.Name = "LiveBeatSource"
        source.Size = Vector3.new(1, 1, 1)
        source.Position = plot.cf.Position + Vector3.new(0, 5, 0)
        source.Anchored = true
        source.Transparency = 1
        source.CanCollide = false
        source.CanTouch = false
        source.CanQuery = false
        source.Parent = plot.model
        stageSounds[index] = {}
        for lane, sample in ipairs(SoundLibrary) do
            local sound = Instance.new("Sound")
            sound.Name = sample.name
            sound.SoundId = sample.id > 0 and ("rbxassetid://" .. sample.id) or ""
            sound.Volume = 0.55
            sound.SoundGroup = game.SoundService:FindFirstChild("RapMusic")
            sound.RollOffMinDistance = 8
            sound.RollOffMaxDistance = 75
            sound.RollOffMode = Enum.RollOffMode.InverseTapered
            sound.Parent = source
            stageSounds[index][lane] = sound
        end
    end
end
function Live.stop(session)
    local plotIndex = session.plot.index
    showTokens[plotIndex] = (showTokens[plotIndex] or 0) + 1
    for _, sound in ipairs(stageSounds[plotIndex]) do
        sound:Stop()
    end
    session.showTrackId = nil
end

function Live.start(session, trackId)
    local player = session.player
    if not table.find(session.profile.trackIds, trackId) then
        return
    end
    if session.lastShowAt and os.clock() - session.lastShowAt < 3 then
        return
    end
    local track = Chart.get(session, trackId)
    if not track or track.authorId ~= player.UserId then
        return
    end
    local plotIndex = session.plot.index
    Live.stop(session)
    session.lastShowAt = os.clock()
    session.showTrackId = trackId
    showTokens[plotIndex] = (showTokens[plotIndex] or 0) + 1
    local token = showTokens[plotIndex]

    session.notify("Your beat is live. Invite friends to your studio!")
    task.spawn(function()
        local step = 1
        while showTokens[plotIndex] == token and not session.closing do
            for lane = 1, Config.TRACK_LANES do
                if track.pattern[lane] and track.pattern[lane][step] and SoundLibrary[lane].id > 0 then
                    local sound = stageSounds[plotIndex][lane]
                    sound.TimePosition = 0
                    sound:Play()
                end
            end
            step = step % Config.TRACK_STEPS + 1
            task.wait(60 / track.bpm / 4)
        end
    end)
end
return Live
