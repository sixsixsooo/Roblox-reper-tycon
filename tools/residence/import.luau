-- lune run tools/residence/import.luau <Studio copy.rbxl> [district]
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local args = require("@lune/process").args
local place = r.deserializePlace(fs.readFile(args[1]))
local world = place:GetService("Workspace")
assert(args[2]==nil or args[2]=="district","Unknown kit")
local district=args[2]=="district"
local nameKey=district and "DistrictKit" or "ResidenceKit"
local base=district and "assets/district/" or "assets/residence/"
local target=district and 30 or 65
local kit = assert(
    place:GetService("ServerStorage"):FindFirstChild(nameKey) or world:FindFirstChild(nameKey),
    nameKey.." missing in ServerStorage or Workspace"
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
        assert(not names[p.Name], "duplicate "..p.Name)
        names[p.Name] = p
    end
end
print("MeshParts", count, "Streaming", world.StreamingEnabled)
local manifest = require("@lune/serde").decode("json", fs.readFile(district and base.."manifest.json" or "ASSET_MANIFEST.json"))
local folder = r.Instance.new("Folder")
folder.Name = nameKey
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
assert(count == target and #folder:GetChildren() == count)
if district then
    local span=names.TalentHub.CFrame.Position-names.Records.CFrame.Position
    assert(math.abs(span.X-21)<.01 and math.abs(span.Z)<.01,"Check importer axes")
end
local data = r.serializeModel({ folder }, true)
local roundtrip = r.deserializeModel(data)[1]
assert(#roundtrip:GetChildren() == target)
for _,item in ipairs(roundtrip:GetChildren()) do assert(ids[item.Name]==item.MeshId) end
fs.writeFile("src/server/"..nameKey..".rbxmx", data)
fs.writeFile(
    base.."roblox.json",
    require("@lune/serde").encode("json", { meshes = ids, maps = maps, version = manifest.version }, true)
)
print("Verified",target,"unique IDs, scale, shared albedo, normal, roughness and metalness")
