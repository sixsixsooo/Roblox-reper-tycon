local C = require(game.ReplicatedStorage.GameConfig)
local R = {}
function R.allowed(listener, track, stars, now)
    local played = listener.listening
    if type(stars) ~= "number" or stars % 1 ~= 0 or stars < 1 or stars > 5 then
        return false, "Invalid rating"
    end
    if track.authorId == listener.player.UserId then
        return false, "You cannot rate your own track"
    end
    if not played or played.id ~= track.id or now - played.at < C.CHART.listen or now - played.at > 600 then
        return false, "Listen for " .. C.CHART.listen .. " seconds before rating"
    end
    return true
end
-- Each pair reserves at most three distinct titles across servers, even after rejoining.
function R.reserve(ids, id)
    ids = ids or {}
    if table.find(ids, id) then
        return ids
    end
    if #ids >= C.CHART.pairCap then
        return nil
    end
    table.insert(ids, id)
    return ids
end
function R.apply(track, voter, stars)
    if not track then
        return nil
    end
    track.voters = track.voters or {}
    if track.voters[voter] then
        return nil
    end
    track.voters[voter] = stars
    track.voteCount = (track.voteCount or 0) + 1
    track.voteSum = (track.voteSum or 0) + stars
    track.hype = (track.hype or 0) + C.HYPE.stars[stars]
    track.score = (track.voteSum + 15) / (track.voteCount + 5) * math.min(1, track.voteCount / 10)
    return track
end
return R
