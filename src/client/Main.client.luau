local RS = game:GetService("ReplicatedStorage")
local remotes = RS:WaitForChild("RapperRemotes")
local query = remotes:WaitForChild("Query")
local action = remotes:WaitForChild("Action")
local app = {
    options = { music = true, smooth = true, effects = true },
    query = query,
    pages = table.clone(require(script.Parent:WaitForChild("Social"))),
    send = function(name, value)
        action:FireServer(name, value)
    end,
}
app.pages.Shop = require(script.Parent:WaitForChild("Shop"))
require(script.Parent:WaitForChild("ResidenceFX"))(app)
require(script.Parent:WaitForChild("DistrictFX"))(app)
local initLab = require(script.Parent:WaitForChild("BeatLab"))
initLab(app)
local controller = require(script.Parent:WaitForChild("UIController"))
remotes:WaitForChild("State").OnClientEvent:Connect(function(update)
    if not update.plotIndex then
        if not app.state then
            return
        end
        local full = table.clone(app.state)
        full.pending = update.pending
        full.waitSeconds = update.waitSeconds
        update = full
    end
    if app.onState then
        app.onState(update)
    else
        app.state = update
    end
end)
remotes:WaitForChild("Notice").OnClientEvent:Connect(function(msg)
    if app.notice then
        app.notice(msg)
    end
end)
while not app.state do
    local ok, s = pcall(function()
        return query:InvokeServer("state")
    end)
    if ok and s and not app.state then
        app.state = s
    end
    if not app.state then
        task.wait(0.7)
    end
end
controller.start(app)
