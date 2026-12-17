-- Optional Studio-only smoke test. Temporarily sync as a server Script in Staging.
-- Run on a synthetic plot far from the city. No player wallet, remotes or DataStore writes.
if not game:GetService("RunService"):IsStudio() or game.PlaceId ~= 129107090284026 then
    return
end
local C = require(game.ReplicatedStorage.GameConfig)
local T = require(script.Parent.TycoonService)
local E = require(script.Parent.EconomyService)
local D = require(script.Parent.DataService)
local catalog = require(script.Parent.ResidenceCatalog)
local root = Instance.new("Folder")
root.Name = "ResidenceTest"
root.Parent = workspace
local cf = CFrame.new(0, 1250, 0)
local function audit()
    local plot = { index = 0, cf = cf, model = root, ownerLabel = {}, sign = {}, floor = {} }
    local character = Instance.new("Model")
    character.Parent = root
    local body = Instance.new("Part")
    body.Name = "HumanoidRootPart"
    body.Size = Vector3.new(2, 2, 2)
    body.CanCollide = false
    body.Anchored = true
    body.Parent = character
    local h = Instance.new("Humanoid")
    h.RequiresNeck = false
    h.Parent = character
    local session = {
        player = { Character = character, DisplayName = "Studio QA" },
        timers = {},
        profile = D.normalize(),
        hype = 0,
        gearBonus = 0,
    }
    session.notify = function() end
    session.push = function()
        T.refresh(session)
    end
    local function step(pad)
        body.Anchored = true
        body.CFrame = CFrame.new(pad.part.Position + Vector3.new(0, 1.9, 0))
        body.Anchored = false
        body:SetNetworkOwner(nil)
        body.AssemblyLinearVelocity = Vector3.new(0, -7, 0)
        task.wait(0.2)
        body.Anchored = true
    end
    local found = {}
    local function check()
        local house = session.house
        assert(#house:GetChildren() == 13, "slot count")
        for slot, rank in pairs(session.residence) do
            local mesh = house[slot][slot .. rank]
            assert(mesh.Anchored and not mesh.CanCollide and mesh.MeshId:match("^rbxassetid://%d+$"), mesh.Name)
            assert(
                mesh.CFrame.LookVector:Dot(house[slot]:GetPivot().LookVector) < -0.999,
                mesh.Name .. " import orientation"
            )
            local p = mesh:FindFirstChildOfClass("SurfaceAppearance")
            -- Content IDs for the four maps are read by tools/residence/import.luau.
            -- Roblox restricts the map properties to Studio plugins.
            assert(p, mesh.Name .. " missing PBR SurfaceAppearance")
            found[mesh.MeshId] = true
        end
        assert(house.Studio.Interaction.ProximityPrompt:GetAttribute("Menu") == "Studio")
        assert(house.Door.Door.CanCollide and house.Door.Interaction.ProximityPrompt)
        local stage = session.residence.Floor
        assert(session.landscape:GetAttribute("Stage")==stage)
        assert(session.landscape:GetAttribute("ArtistCapacity")==math.max(0,stage-2))
        if stage >= 4 then
            local layout = catalog.layouts[stage]
            local start = layout.spots.Floor[2]
            local last = 0
            local ray = RaycastParams.new()
            ray.RespectCanCollide = true
            for i = 1, 20 do
                local point = cf.Position + Vector3.new(7, start + layout.height * 0.5 + 2, -6 - (i - 0.5) * 0.95)
                local hit = workspace:Raycast(point, Vector3.new(0, -20, 0), ray)
                assert(hit and hit.Instance.Parent == house.Floor, "stair gap " .. i)
                local height = hit.Position.Y - cf.Position.Y - start
                assert(height > last and height - last < 0.76, "stair rise " .. i)
                last = height
            end
        end
        if stage == 5 then
            local lifts = 0
            for _, p in ipairs(house.Roof:GetDescendants()) do
                if p:IsA("ProximityPrompt") then
                    lifts += 1
                end
            end
            assert(lifts == 2, "roof access")
        end
    end
    local function walkStairs()
        local stage = session.residence.Floor
        local layout = catalog.layouts[stage]
        local start = layout.spots.Floor[2]
        local rig =
            game:GetService("Players")
                :CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R6)
        local bottom = cf.Position + Vector3.new(7, start + 3, -3)
        local top = cf.Position + Vector3.new(7, start + layout.height * 0.5 + 3, -28)
        rig:PivotTo(CFrame.new(bottom + Vector3.yAxis))
        rig.Parent = root
        rig.HumanoidRootPart:SetNetworkOwner(nil)
        task.wait(0.5)
        for _, goal in ipairs({ top, bottom }) do
            rig.Humanoid:MoveTo(goal)
            local arrived = rig.Humanoid.MoveToFinished:Wait()
            local at = rig.HumanoidRootPart.Position
            assert(
                arrived and (at - goal).Magnitude < 2,
                "stairs " .. stage .. " stopped at " .. tostring(at - cf.Position)
            )
        end
        rig:Destroy()
        print("[ResidenceQA] R6 climbed and descended", stage)
    end
    E.refresh(session)
    T.claim(session, plot)
    check()
    E.tick(session, 5)
    step(session.collect)
    assert(session.profile.cash == 125, "physical vault")
    session.profile.cash = 1e13
    for i, item in ipairs(C.UPGRADES) do
        session.timers.Buy = nil
        local cash = session.profile.cash
        step(session.pad)
        assert(session.count == i and session.profile.cash == cash - item.price, "physical pad " .. i)
        check()
        if i == 36 or i == 48 then
            walkStairs()
        end
        if i % 12 == 0 then
            print("[ResidenceQA] stage", session.residence.Floor, session.count)
        end
    end
    local ids = 0
    for _ in pairs(found) do
        ids += 1
    end
    assert(ids == 65 and not session.pad)
    for i,offer in ipairs(C.LANDSCAPE) do
        session.timers.Garden=nil
        local before,rate=session.profile.cash,session.income
        assert(session.nextGarden==i and session.gardenPad)
        step(session.gardenPad)
        assert(session.profile.cash==before-offer.price and session.income==rate,"garden pad "..i)
        assert(session.landscape:FindFirstChild(offer.group) and not E.purchase(session,offer.id))
    end
    assert(not session.gardenPad)
    T.release(session)
    session.profile = D.normalize(session.profile)
    E.refresh(session)
    T.claim(session, plot)
    check()
    assert(session.residence.Floor == 5 and not session.nextItem and session.count == 48)
    assert(not session.gardenPad)
    for _,offer in ipairs(C.LANDSCAPE) do assert(session.landscape:FindFirstChild(offer.group)) end
    T.release(session)
    print(
        "[ResidenceQA] PASS",
        ids,
        "IDs, PBR, collector, 48 + 4 garden touches, stairs, prompts, restored penthouse, streaming",
        workspace.StreamingEnabled
    )
end
task.wait(2)
local ok, message = xpcall(audit, debug.traceback)
root:Destroy()
if not ok then
    warn("[ResidenceQA] FAIL", message)
end
