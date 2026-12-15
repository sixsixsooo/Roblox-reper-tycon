local G = require(script.Parent.Geometry)
local Config = require(game.ReplicatedStorage.GameConfig)
local V, A = Vector3.new, CFrame.Angles
local M = Enum.Material
local F = {}
local recipes = {}
local shells =
    { room = true, garage = true, underground = true, pro = true, platinum = true, elite = true, label = true, empire = true }
local sides = { -1, 1 }

local function tableTop(g, w, h, d, c)
    g:box("Worktop", 0, h, 0, w, 0.42, d, "ink", M.Metal, true)
    g:box("Edge", 0, h - 0.18, d / 2, w, 0.13, 0.12, c, M.Neon)
    for _, s in ipairs(sides) do
        local x = (w / 2 - 1.1) * s
        g:box("Cabinet", x, h / 2, 0, 1.94, h - 0.22, d - 0.35, "panel", M.Metal, true)
        for i = 1, 3 do
            g:box("Pull", x, i * h / 4, d / 2, 1.17, 0.12, 0.14, "silver", M.Metal)
        end
    end
end

local function monitor(g, c)
    g:box("Stand", 0, 0.46, 0, 0.4, 1.1, 0.4, "steel", M.Metal)
    g:box("Display", 0, 2.1, 0, 4.6, 2.9, 0.45, "black", M.Metal, true)
    g:box("Glass", 0, 2.1, 0.26, 4.25, 2.58, 0.12, "denim")
    for j = 1, 10 do
        g:box("Wave", j * 0.36 - 1.95, 2.1, 0.34, 0.22, 0.34 + 1.6 * math.abs(math.sin(j * 0.87)), 0.08, c, M.Neon)
    end
end

local function keys(g, c, midi)
    g:box("Keyboard", 0, 0.14, 0, 6.6, 0.36, 2.1, "black", M.Metal)
    for i = 1, 14 do
        local x = (i - 7.5) * 0.43
        g:box("Key", x, 0.36, 0.24, 0.39, 0.14, 1.31, midi and "white" or "steel")
        if midi and i % 7 ~= 0 and i % 7 ~= 3 then
            g:box("Sharp", x + 0.21, 0.5, -0.09, 0.25, 0.18, 0.74, "black")
        end
    end
    g:box("LCD", 0, 0.34, -0.73, 2, 0.12, 0.32, c, M.Neon)
end

local function chair(g, c)
    g:disc("Base", 0, 0.25, 0, 1.48, 0.34, "steel", M.Metal)
    g:disc("Piston", 0, 1, 0, 0.28, 1.7, "ink", M.Metal)
    g:box("Seat", 0, 2, 0, 3.2, 0.6, 3, "ink", M.Fabric, true)
    g:box("Back", 0, 3.6, 1.29, 3.2, 3.8, 0.62, "panel", M.Fabric, true, A(0.13, 0, 0))
    g:box("Headrest", 0, 5.22, 1.55, 2.8, 0.65, 0.67, c, M.Fabric)
end

local function pc(g, c, dual)
    for _, s in ipairs(dual and sides or { 0 }) do
        monitor(g:at(s * 2.35, 3.14, -0.84, -s * 12), s < 0 and "blue" or c)
    end
    keys(g:at(0, 3.16, 1.05), c)
    chair(g:at(0, 0, 3.9), c)
end

function recipes.studioDesk(g, c)
    tableTop(g, 11, 2.96, 4.3, c)
end
function recipes.pc(g, c)
    pc(g, c, false)
end
function recipes.desk(g, c)
    tableTop(g, 10.6, 2.96, 4.3, c)
    pc(g, c, false)
    for _, s in ipairs(sides) do
        g:speaker(s * 4, 3.18, -0.65, 0.46)
    end
end
recipes.executive = recipes.desk
function recipes.dual(g, c)
    tableTop(g, 11, 2.96, 4.3, c)
    pc(g, c, true)
end
function recipes.midi(g, c)
    tableTop(g, 7.3, 2.85, 2.5, c)
    keys(g:at(0, 3.04, 0), c, true)
end

function recipes.bed(g, c)
    g:box("Rug", 0, 0.07, 0, 10.6, 0.12, 12, "velvet", M.Fabric)
    g:box("Frame", 0, 0.72, 0, 7.5, 1.3, 10, "wood", M.Wood, true)
    g:box("Headboard", 0, 2.9, -4.85, 7.8, 5.8, 0.64, "plum", M.Fabric, true)
    g:box("Mattress", 0, 1.75, 0, 7.3, 1, 9.3, "white", M.Fabric, true)
    g:box("Quilt", 0, 2.2, 1.5, 7.6, 0.59, 6.6, "denim", M.Fabric, true)
    g:box("Fold", 0, 2.53, -1.23, 7.6, 0.26, 1, "lilac", M.Fabric)
    g:crown(0, 3.8, -4.4, 0.32, c)
    for _, s in ipairs(sides) do
        g:box("Pillow", s * 1.72, 2.48, -3.15, 3.13, 0.79, 1.98, "white", M.Fabric, false, A(0.15, 0, 0))
        g:box("Nightstand", s * 4.85, 1.2, -3.25, 1.9, 2.4, 2, "wood", M.Wood, true)
        g:disc("Lamp", s * 4.85, 3, -3.25, 0.12, 1.3, "brass", M.Metal)
        g:disc("Shade", s * 4.85, 3.8, -3.25, 0.77, 1.1, "warm", M.Neon)
    end
end

function recipes.mic(g, c)
    g:disc("Ring", 0, 0.13, 0, 1.9, 0.24, c, M.Neon)
    g:disc("Base", 0, 0.3, 0, 1.68, 0.21, "ink", M.Metal)
    g:disc("Stand", 0, 2.55, 0, 0.135, 4.4, "steel", M.Metal)
    g:disc("Shock mount", 0, 4.65, 0, 0.62, 0.22, "gold", M.Metal)
    g:disc("Capsule", 0, 5.16, 0, 0.39, 1.6, "ink", M.Metal)
    g:orb(0, 5.8, 0, 0.86, 1.08, 0.86, "silver", M.DiamondPlate)
    g:beam(V(0, 4, 0), V(-0.49, 5.3, 1.02), 0.11, "ink", M.Metal)
    g:disc("Pop shield", -0.49, 5.32, 1, 0.85, 0.16, "panel", M.Fabric, "z")
    g:disc("Screen", -0.49, 5.32, 1.1, 0.74, 0.06, "black", M.Fabric, "z")
end
function recipes.speakers(g)
    for _, s in ipairs(sides) do
        g:speaker(s * 2.6, 0, 0, 1)
    end
end
function recipes.mixer(g, c)
    tableTop(g, 9, 2.65, 4.3, c)
    local f = g:at(0, 3.1, 0)
    f:box("Console", 0, 0, 0, 8.7, 0.53, 4.2, "steel", M.Metal, true)
    for i = -4, 4 do
        local x = i * 0.88
        f:box("Track", x, 0.31, 0.6, 0.18, 0.1, 2.2, "ink")
        f:box("Slider", x, 0.48, (i + 4) % 4 * 0.43, 0.64, 0.24, 0.39, i % 2 == 0 and c or "white")
        f:disc("Knob", x, 0.48, -1, 0.24, 0.42, "black", M.Metal)
        f:box("Meter", x, 0.34, -1.64, 0.52, 0.12, 0.24, i % 3 == 0 and "lime" or c, M.Neon)
    end
end
recipes.console = recipes.mixer

local function rack(g, c, tag)
    g:box("Server", 0, 3.6, 0, 4.8, 7.2, 3.4, "ink", M.Metal, true)
    for i = 1, 5 do
        g:box("Drive", 0, i, 1.71, 4.13, 0.82, 0.24, "steel", M.Metal)
        g:box("Vent", -0.55, i, 1.88, 2.5, 0.4, 0.13, "black")
        g:box("Link", 1.33, i, 1.9, 0.55, 0.24, 0.18, i % 2 == 0 and c or "lime", M.Neon)
    end
    g:sign(tag, 0, 6.23, 1.85, 4.45, 1.14, c)
    g:box("Strip", 0, 7.23, 0, 4.8, 0.14, 3.4, c, M.Neon)
end
function recipes.server(g, c)
    rack(g, c, "STREAM")
end
function recipes.rack(g, c)
    rack(g, c, "SAMPLES")
end
function recipes.amp(g, c)
    rack(g, c, "MASTER")
end
function recipes.stock(g, c)
    rack(g, c, "VINYL")
end

function recipes.beat(g, c)
    g:disc("Generator", 0, 0.7, 0, 3.6, 1.4, "plum", M.Metal, nil, true)
    g:disc("Loop", 0, 1.45, 0, 3.5, 0.16, c, M.Neon)
    g:disc("Turntable", 0, 1.63, 0, 3.2, 0.25, "ink", M.Metal)
    g:disc("Label", 0, 1.8, 0, 1.13, 0.12, "pink")
    for i = 1, 12 do
        local b = g:at(0, 1.8, 0, 30 * i)
        local h = 1 + (i * 3) % 5 * 0.56
        b:box("EQ", 0, h / 2, 2.3, 0.77, h, 0.75, i % 3 == 0 and "blue" or c, M.Neon)
    end
end
function recipes.drum(g, c)
    tableTop(g, 6, 2.9, 3.8, c)
    for x = -2, 2 do
        for z = -1, 1 do
            g:box("Pad", x, 3.2, z, 0.86, 0.26, 0.83, (x + z) % 3 == 0 and c or "lilac")
        end
    end
end
function recipes.station(g, c)
    tableTop(g, 8, 2.8, 3.1, c)
    monitor(g:at(0, 3, -0.45), c)
    for _, s in ipairs(sides) do
        g:disc("Deck", s * 2.1, 3.14, 0.42, 1.12, 0.24, "steel", M.Metal)
        g:disc("Record", s * 2.1, 3.3, 0.42, 0.97, 0.12, "black")
        g:disc("Hub", s * 2.1, 3.41, 0.42, 0.31, 0.17, c, M.Neon)
    end
end

function recipes.booth(g, c)
    g:box("Shell", 0, 4.25, -3, 8, 8.5, 0.55, "ink", M.Fabric, true)
    for _, s in ipairs(sides) do
        g:box("Glass", s * 3.77, 4.25, 0, 0.4, 8.5, 6, c, M.Glass, true)
        g:box("Strip", s * 3.77, 4.25, 3, 0.21, 8.5, 0.21, c, M.Neon)
    end
    g:box("Lid", 0, 8.7, 0, 8.2, 0.48, 6.5, "panel", M.Metal, true)
    recipes.mic(g, c)
end
recipes.isolator = recipes.booth
function recipes.acoustic(g)
    for i = -5, 5 do
        g:box(
            "Absorber",
            i * 1.2,
            5,
            0,
            1.14,
            8,
            1,
            i % 2 == 0 and "ink" or "velvet",
            M.Fabric,
            false,
            A(0, 0.28, 0)
        )
    end
end

function recipes.sofa(g, c)
    g:box("Carpet", 0, 0.08, 0, 13, 0.14, 9, "velvet", M.Fabric)
    g:box("Back", 0, 2.34, -2.7, 11, 4.32, 1.22, "plum", M.Fabric, true)
    for i = -1, 1 do
        g:box("Cushion", i * 3.18, 1.15, -1, 3.08, 2.1, 3.6, "steel", M.Fabric, true)
    end
    for _, s in ipairs(sides) do
        g:box("Arm", s * 5.25, 1.65, -1, 1.3, 3.3, 4.45, "panel", M.Fabric, true)
        g:box("Pillow", s * 3.4, 2.92, -1.38, 1.81, 1.9, 0.85, c, M.Fabric, false, A(0.1, 0, s * 0.3))
    end
    tableTop(g:at(0, 0, 3), 6.2, 1.4, 2.2, "gold")
end
recipes.vip = recipes.sofa
function recipes.trophies(g)
    tableTop(g, 10, 3.5, 3.2, "gold")
    for i = -1, 1 do
        local f = g:at(i * 3, 3.78, 0)
        f:box("Plinth", 0, 0.24, 0, 1.6, 0.45, 1.6, "ink", M.Marble)
        f:disc("Stem", 0, 1, 0, 0.26, 1.25, "gold", M.Metal)
        f:orb(0, 2, 0, 1.9, 1.82, 1.9, "gold", M.Metal)
        f:disc("Cup", 0, 2.53, 0, 1, 0.85, "gold", M.Metal)
        for _, s in ipairs(sides) do
            f:beam(V(0, 1.35, 0), V(s * 1.34, 2.76, 0), 0.24, "gold", M.Metal)
        end
    end
end
function recipes.plaques(g)
    for i = -1, 1 do
        local f = g:at(i * 5, 4, 0)
        f:box("Frame", 0, 0, 0, 4.85, 6.8, 0.43, "brass", M.Metal)
        f:box("Mat", 0, 0, 0.23, 4.56, 6.53, 0.22, "ink")
        f:disc("Disc", 0, 0.64, 0.41, 2, 0.28, i == 0 and "gold" or "silver", M.Metal, "z")
        f:disc("Label", 0, 0.64, 0.6, 0.56, 0.14, "black", M.Metal, "z")
        f:box("Plate", 0, -2.05, 0.45, 2.9, 0.78, 0.16, "gold", M.Metal)
    end
end
function recipes.crown(g, c)
    g:crown(0, 8.43, 0.5, 0.68, c)
end
function recipes.awards(g)
    g:disc("Plinth", 0, 1, 0, 2.35, 2, "ink", M.Marble, nil, true)
    g:disc("Rim", 0, 2.1, 0, 2.35, 0.18, "gold", M.Neon)
    g:disc("Mic", 0, 4, 0, 0.51, 3.8, "gold", M.Metal)
    g:orb(0, 6, 0, 2.7, 2.9, 2.7, "gold", M.DiamondPlate)
end
recipes.statue = recipes.awards

function recipes.merch(g, c)
    tableTop(g, 13, 2.4, 3, c)
    for _, s in ipairs(sides) do
        g:box("Post", s * 6, 5, 0, 0.44, 10, 0.44, "ink", M.Metal, true)
    end
    g:box("Awning", 0, 9, 0, 14, 0.75, 4, "velvet", M.Fabric, true, A(0.1, 0, 0))
    g:sign("MERCH", 0, 9, 2, 9, 2.1, c)
    for i = -2, 2 do
        local color = ({ "white", "ink", "pink", "gold", "blue" })[i + 3]
        g:box("Hanger", i * 2.35, 7.88, 0, 0.2, 1.9, 0.18, "silver")
        g:box("Shirt", i * 2.35, 5.6, 0, 1.65, 2.86, 0.55, color, M.Fabric)
        g:box("Sleeve", i * 2.35, 6.42, 0, 2.26, 1, 0.56, color, M.Fabric)
        g:crown(i * 2.35, 5.76, 0.35, 0.13, i == -2 and "pink" or "white")
    end
end
function recipes.printer(g, c)
    tableTop(g, 8, 2.5, 4, c)
    g:box("Printer", 0, 4, 0, 7.9, 2.8, 4, "steel", M.Metal, true)
    g:box("Slot", 0, 4, 2, 6, 0.89, 0.23, "ink")
    g:disc("Roll", 0, 5.75, -1, 0.89, 6, "white", M.Fabric, "x")
    g:box("Fabric", 0, 3.54, 2.94, 4.52, 0.19, 2.55, c, M.Fabric, false, A(0.4, 0, 0))
    g:box("On", 2.9, 4.96, 2.1, 0.48, 0.3, 0.22, "lime", M.Neon)
end
function recipes.board(g, c)
    g:box("Truss", 0, 10, 0, 23, 4.8, 0.43, c, M.Neon)
    g:sign("RELEASE TRACKS   ★   CLIMB THE CHARTS", 0, 10, 0.35, 22.4, 4.24, "lime")
    for _, s in ipairs(sides) do
        g:box("Beam", s * 11, 4, 0, 0.49, 8, 0.43, "steel", M.Metal)
        g:disc("Flood", s * 8, 12.65, 0, 0.46, 0.68, "white", M.Neon)
    end
end
function recipes.marquee(g)
    g:sign("★   RECORD  LABEL   ★", 0, 10, 0.45, 22, 4, "gold")
    for i = -5, 5 do
        g:orb(2 * i, 12.18, 0.55, 0.46, 0.46, 0.46, "warm", M.Neon)
    end
end
function recipes.terminal(g, c)
    recipes.dual(g, c)
    g:sign("LABEL   •   A&R", 0, 7, 0, 9, 1.5, "gold")
end
function recipes.contract(g, c)
    tableTop(g, 6, 3, 3, c)
    g:box("Contract", 0, 3.24, 0, 1.7, 0.06, 2.2, "white", M.SmoothPlastic)
    g:box("Pen", 1.3, 3.32, 0, 0.18, 0.13, 1.89, "gold", M.Metal)
    chair(g:at(0, 0, -2.5, 180), c)
end
function recipes.vault(g)
    g:box("Safe", 0, 4, 0, 10, 8, 5.2, "steel", M.Metal, true)
    g:box("Door", 0, 4, 2.65, 9.3, 7.4, 0.4, "ink", M.Metal)
    for _, s in ipairs(sides) do
        g:box("Strip", 4.28 * s, 4, 2.9, 0.32, 6.88, 0.25, "lime", M.Neon)
        g:box("Hinge", -4, 4 + s * 2, 3, 0.8, 1.4, 0.6, "brass", M.Metal)
    end
    for i, r in ipairs({ 3.37, 3, 2.2, 1.8 }) do
        g:disc("Lock", 0, 4, 2.78 + i * 0.22, r, 0.33, i % 2 == 1 and "gold" or "plum", M.Metal, "z")
    end
    for i = 1, 8 do
        g:orb(
            2.69 * math.cos(i * math.pi / 4),
            4 + 2.69 * math.sin(i * math.pi / 4),
            3.51,
            0.4,
            0.4,
            0.4,
            "gold",
            M.Metal
        )
    end
    g:sign("$", 0, 4, 3.8, 2.35, 2.55, "gold", "plum")
end
function recipes.car(g, c)
    g:box("Display", 0, 0.27, 0, 17, 0.51, 9, "plum", M.Marble, true)
    g:box("Rim", 0, 0.51, 0, 17, 0.15, 9, c, M.Neon)
    local f = g:at(0, 0.61, 0, 90)
    f:box("Skirt", 0, 1.22, 0, 6.85, 1.13, 13.7, "ink", M.Metal, true)
    f:box("Body", 0, 1.98, -0.45, 7, 1.45, 12.45, "white", M.Metal, true)
    f:box("Hood", 0, 2.23, 4.6, 6.95, 0.87, 4.83, "white", M.Metal, true, A(0.21, 0, 0))
    f:box("Roof", 0, 3.46, -0.73, 5.8, 1.7, 4.8, "ink", M.Metal, true)
    f:box("Top", 0, 4.32, -0.73, 5.89, 0.24, 4.83, "white", M.Metal)
    for _, s in ipairs(sides) do
        f:box(
            "Windshield",
            0,
            3.4,
            -0.73 + s * 3.48,
            5.82,
            1.69,
            2.22,
            "denim",
            M.Metal,
            true,
            A(0, s == 1 and math.pi or 0, 0),
            "WedgePart"
        )
        f:box("Light", 2.19 * s, 1.91, 6.98, 2.2, 0.42, 0.24, "blue", M.Neon, false, A(0, 0, 0.17 * s))
        f:box("Mirror", 3.42 * s, 3.13, 1.3, 0.96, 0.45, 0.75, "white", M.Metal)
        f:box("Rope", 0, 1.65, s * 4, 7.68, 0.17, 0.18, "coral")
        for _, k in ipairs(sides) do
            f:disc("Tyre", 3.43 * s, 1.34, k * 4.4, 1.35, 0.85, "black", nil, "x")
            f:disc("Alloy", 3.88 * s, 1.34, k * 4.4, 0.97, 0.18, "silver", M.Metal, "x")
            f:disc("Hub", 3.99 * s, 1.34, k * 4.4, 0.47, 0.2, "ink", M.Metal, "x")
            f:disc("Post", s * 4, 1.12, k * 7.7, 0.15, 2.25, "gold", M.Metal)
            f:orb(s * 4, 2.3, k * 7.7, 0.62, 0.62, 0.62, "gold", M.Metal)
        end
    end
    f:box("Grille", 0, 1.3, 6.93, 4, 0.55, 0.34, "black", M.Metal)
    f:box("Spoiler", 0, 3.14, -6.2, 7.7, 0.2, 1.45, "black", M.Metal)
end
function recipes.stage(g, c)
    g:box("Stage", 0, 0.88, 0, 23, 1.74, 7, "panel", M.Metal, true)
    g:box("Apron", 0, 1.51, 3.6, 23, 0.33, 0.24, c, M.Neon)
    for _, s in ipairs(sides) do
        g:speaker(s * 9, 1.75, 0, 1)
    end
    recipes.mic(g:at(0, 1.75, 0), "gold")
end
function recipes.rig(g, c)
    g:box("Truss", 0, 12, 0, 23, 0.46, 1, "steel", M.Metal)
    for _, s in ipairs(sides) do
        g:box("Post", 11 * s, 6, 0, 0.43, 12, 0.48, "steel", M.Metal)
    end
    for i = -3, 3 do
        g:disc("Lamp", i * 3, 11.3, 0, 0.77, 1.44, "ink", M.Metal)
        g:disc("Beam", i * 3, 10.55, 0, 0.67, 0.16, i % 2 == 0 and c or "pink", M.Neon)
    end
end
function recipes.lights(g, c)
    for _, s in ipairs(sides) do
        g:box("Strip", 12 * s, 10, -4, 0.23, 0.33, 14, c, M.Neon)
        g:box("Strip", 12 * s, 5, 3, 0.26, 10, 0.26, c, M.Neon)
    end
end
function recipes.penthouse(g, c)
    g:box("Deck", 0, 14, 0, 26, 0.64, 23, "ink", M.Marble, true)
    for _, s in ipairs(sides) do
        g:box("Pillar", s * 12, 7, 7, 0.85, 14, 0.85, "steel", M.Metal, true)
        g:box("Glass", 0, 16.3, s * 11.4, 26, 4, 0.4, "glass", M.Glass, true)
        g:box("Trim", 0, 18.3, s * 11.4, 26, 0.24, 0.5, c, M.Neon)
    end
    for i = 1, 20 do
        g:box("Stair", 15, 0.35 * i, 12 - i, 4.3, 0.7 * i, 1.01, "steel", M.Concrete, true)
    end
    g:box("Landing", 15, 14, -9, 4.3, 0.64, 4, "steel", M.Metal, true)
    g:plant(-10, 14.4, -8, 1.3)
    recipes.sofa(g:at(-2, 14.4, 0), "gold")
    g:crown(0, 18, -10, 1.7, "gold")
end

local function architecture(g, c, stage)
    local h = stage >= 5 and 13 or 11
    local tone = ({ "wood", "steel", "plum", "denim", "stone", "velvet", "ink", "panel" })[stage]
    g:box("Floor", 0, 0.08, 0, 26, 0.2, 23, tone, stage == 1 and M.WoodPlanks or M.Marble, true)
    g:box("Strip", 0, 0.23, 11.3, 26, 0.13, 0.27, c, M.Neon)
    g:box("Back", 0, h / 2, -11.2, 26, h, 0.6, "panel", M.Concrete, true)
    g:box("Fascia", 0, h + 0.38, -10.65, 26.5, 0.86, 2, "ink", M.Metal, true)
    g:box("Trim", 0, h + 0.86, -10.56, 26.5, 0.22, 2.24, c, M.Neon)
    for _, s in ipairs(sides) do
        local x = 12.7 * s
        g:box("Wall", x, 1.65, -4, 0.57, 3.3, 14, tone, M.Concrete, true)
        g:box("Window", x, h / 2 + 1, -4, 0.3, h - 4, 14, "glass", M.Glass, true)
        g:box("Frame", x, h - 0.65, -4, 0.62, 1.32, 14, "ink", M.Metal, true)
        for i = 0, 2 do
            g:box("Frame", x, h / 2, 3 - i * 7, 0.67, h, 0.53, "ink", M.Metal, true)
        end
    end
    if stage == 2 then
        for i = 1, 7 do
            g:box("Shutter", 0, 1.4 * i, -10.7, 23, 1.29, 0.3, "steel", M.Metal)
        end
    elseif stage == 3 then
        for _, x in ipairs({ -4, 4 }) do
            g:disc("Duct", x, 10.42, -3, 0.42, 15, "silver", M.Metal, "z")
        end
    elseif stage == 7 then
        g:box("Lintel", 0, 9, 7, 25, 1.46, 1, "ink", M.Metal)
        for _, s in ipairs(sides) do
            g:box("Door", 9.25 * s, 4.25, 7, 6.5, 8.5, 0.35, "glass", M.Glass, true)
            g:box("Handle", 6.4 * s, 4.25, 7.35, 0.28, 3.4, 0.3, "gold", M.Metal)
        end
    end
    if stage < 5 then
        g:sign(string.upper(Config.STAGES[stage]), 0, h - 1.42, -10.2, 19, 2.3, c)
    end
    if stage ~= 8 then
        g:plant(11, 0.19, 5.3, 0.71)
    end
end

function F.create(parent, cf, item)
    local g = G.new(nil, item.id, cf * CFrame.new(item.x, 0, item.z))
    local color = Config.ACCENTS[item.stage]
    if recipes[item.id] then
        recipes[item.id](g, color)
    else
        assert(shells[item.id], "Unknown asset " .. item.id)
        architecture(g, color, item.stage)
    end
    g.model.Parent = parent
    return g.model
end
function F.collector(parent, cf)
    local g = G.new(parent, "Collector", cf)
    recipes.vault(g)
    return g
end
return F
