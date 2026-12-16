-- Run with Lune on a Studio "Download a Copy" file after importing ResidenceKit.glb.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local args = require("@lune/process").args
local place = r.deserializePlace(fs.readFile(args[1]))
local world = place:GetService("Workspace")
local kit = assert(
    place:GetService("ServerStorage"):FindFirstChild("ResidenceKit") or world:FindFirstChild("ResidenceKit"),
    "ResidenceKit missing in ServerStorage or Workspace"
)
local names = {}
local count = 0
for _, p in ipairs(kit:GetDescendants()) do
    if p:IsA("MeshPart") then
        local sa = p:FindFirstChildOfClass("SurfaceAppearance")
        count += 1
        if count <= 2 then
            print(p.Name, p.Parent.Name, p.Size, p.CFrame, p.MeshId, p.TextureID)
            if sa then
                print(sa.ColorMap, sa.NormalMap, sa.RoughnessMap, sa.MetalnessMap)
            end
        end
        names[p.Name] = p
    end
end
print("MeshParts", count, "Streaming", world.StreamingEnabled)
local manifest = require("@lune/serde").decode("json", fs.readFile("ASSET_MANIFEST.json"))
local folder = r.Instance.new("Folder")
folder.Name = "ResidenceKit"
local ids, used, maps = {}, {}, {}
for name, desc in pairs(manifest.assets) do
    local original = assert(names[name], name)
    assert((original.Size / 0.28 - r.Vector3.new(unpack(desc.size))).Magnitude < 0.02, name .. " scale")
    local sa = assert(original:FindFirstChildOfClass("SurfaceAppearance"), name)
    -- Copy only verified MeshParts and PBR references. No scripts, joints or importer metadata.
    local mesh = r.Instance.new("MeshPart")
    local surface = r.Instance.new("SurfaceAppearance")
    for _, key in ipairs({ "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" }) do
        assert(sa[key]:match("^rbxassetid://%d+$"), name .. " " .. key)
        assert(not maps[key] or maps[key] == sa[key], name .. " atlas")
        maps[key] = sa[key]
        surface[key] = sa[key]
    end
    assert(original.MeshId:match("^rbxassetid://%d+$") and not used[original.MeshId], name)
    used[original.MeshId] = true
    ids[name] = original.MeshId
    mesh.MeshId = original.MeshId
    mesh.Anchored = true
    mesh.CanCollide = false
    mesh.CanTouch = false
    mesh.CanQuery = false
    mesh.CFrame = r.CFrame.new()
    mesh.Size = r.Vector3.new(unpack(desc.size))
    mesh.Color = r.Color3.new(1, 1, 1)
    mesh.Name = name
    surface.Parent = mesh
    mesh.Parent = folder
end
assert(count == 65 and #folder:GetChildren() == count)
local data = r.serializeModel({ folder }, true)
local roundtrip = r.deserializeModel(data)[1]
assert(#roundtrip:GetChildren() == 65 and roundtrip.Floor5.MeshId == ids.Floor5)
fs.writeFile("src/server/ResidenceKit.rbxmx", data)
fs.writeFile(
    "assets/residence/roblox.json",
    require("@lune/serde").encode("json", { meshes = ids, maps = maps, version = manifest.version }, true)
)
print("Verified 65 unique IDs, scale, shared albedo, normal, roughness and metalness")
