-- Optional solo test for a saved Sky Penthouse. Sync temporarily as a Studio
-- server Script. Press Play, then use E at each stop. No economy calls.
if not game:GetService("RunService"):IsStudio() or game.PlaceId ~= 129107090284026 then
    return
end
local players = game:GetService("Players")
local player = players:GetPlayers()[1] or players.PlayerAdded:Wait()
local avatar = player.Character or player.CharacterAdded:Wait()
local root = avatar:WaitForChild("HumanoidRootPart")
local action = game.ReplicatedStorage:WaitForChild("RapperRemotes"):WaitForChild("Action")
repeat
    local who, op, where = action.OnServerEvent:Wait()
until who == player and op == "travel" and where == "Home"
local plot = workspace:FindFirstChild("StudioPlot1", true)
if #players:GetPlayers() ~= 1 or not plot or not plot:FindFirstChild("Fixtures") then
    return
end
local house = plot.Fixtures:FindFirstChild("Residence")
if not house or house:GetAttribute("Stage") ~= 5 then
    return
end
local origin = house:GetPivot()
local function gotoSpot(frame)
    assert(player.Character == avatar and #players:GetPlayers() == 1 and house.Parent)
    avatar:PivotTo(frame)
end
task.wait(0.75)
local door = house.Door
gotoSpot(door:GetPivot() * CFrame.new(0, 3.8, 5.5))
local handle = door.Interaction.ProximityPrompt
local closed = door:FindFirstChildWhichIsA("MeshPart").CFrame
local strip = door:FindFirstChild("Light")
local offset = strip and closed:ToObjectSpace(strip.CFrame)
local function activate(prompt)
    assert(prompt.Triggered:Wait() == player)
    task.wait(1)
end
activate(handle)
assert(not door.Door.CanCollide and handle.ActionText == "Close")
assert((closed.Position - door:FindFirstChildWhichIsA("MeshPart").Position).Magnitude > 4)
if strip then
    assert(((door:FindFirstChildWhichIsA("MeshPart").CFrame * offset).Position - strip.Position).Magnitude < 0.02)
end
print("[ResidenceQA] Opened entrance")
activate(handle)
assert(door.Door.CanCollide and handle.ActionText == "Open")
assert((closed.Position - door:FindFirstChildWhichIsA("MeshPart").Position).Magnitude < 0.1)
print("[ResidenceQA] Closed entrance")
local lifts = {}
for _, obj in ipairs(house.Roof:GetDescendants()) do
    if obj:IsA("ProximityPrompt") then
        lifts[obj.ActionText] = obj
    end
end
local up, down = lifts["Roof terrace"], lifts.Gallery
gotoSpot(CFrame.new(up.Parent.Position + Vector3.new(0, 3.8, 0)) * origin.Rotation)
activate(up)
assert((root.Position - down.Parent.Position).Magnitude < 5)
print("[ResidenceQA] On roof")
activate(down)
assert((root.Position - up.Parent.Position).Magnitude < 5)
print("[ResidenceQA] Back in gallery")
local station = house.Studio
gotoSpot(station:GetPivot() * CFrame.new(3, 3.8, 9))
activate(station.Interaction.ProximityPrompt)
print("[ResidenceQA] Workstation activated")
task.wait(12)
gotoSpot(origin * CFrame.new(0, 4, 37))
