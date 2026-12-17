local Config = {}
Config.DISTRICT_Y = 4.7
Config.PLAZA_Z = 60
Config.PODIUM_COLORS = {"F9EDBC","B673F6","F4BB55","49C9E5","FF65A8"}
-- These optional outdoor purchases use the same owned table but do not gate career progression.
Config.LANDSCAPE = {
    {id="yard_flowers",name="Flower walk",group="FlowerWalk",tier=2,price=350},
    {id="yard_seats",name="Artist garden",group="AcousticGarden",tier=3,price=6500},
    {id="yard_sun",name="Sun deck",group="Sundeck",tier=4,price=95000},
    {id="yard_palms",name="Palm court",group="PalmCourt",tier=5,price=1250000},
}
Config.STAGES = {
    "Bedroom Studio",
    "Garage Studio",
    "Underground Studio",
    "Professional Studio",
    "Platinum Studio",
    "Elite Studio",
    "Record Label",
    "Music Empire",
}
Config.ACCENTS = { "violet", "blue", "pink", "mint", "lilac", "gold", "coral", "lime" }
Config.BASE_INCOME = 5
Config.MAX_CASH = 1e15
Config.MAX_TRACKS = 12
Config.TRACK_STEPS = 16
Config.TRACK_LANES = 4
Config.HYPE = {
    stars = { 0, 0, 0, 1, 2 },
    income = 0.025,
    cap = 2,
    fans = 0.015,
    fansPerPoint = 2,
    fanCap = 1.5,
    luck = 0.0125,
    luckCap = 1,
}
Config.CHART = { listen = 8, pairCap = 3, promoteCost = 2500, seconds = 3600, reward = 150, cooldown = 30 }
Config.DROP_SECONDS = 600
Config.STAGE_COST = { 1, 1.35, 1.8, 2.5, 3, 3.5, 4, 5 }
Config.PRODUCTION_UNIVERSE_ID = 10787510723
Config.STAGING_UNIVERSE_ID = 10787527407
Config.IS_PRODUCTION = game.GameId == Config.PRODUCTION_UNIVERSE_ID
Config.IS_STAGING = game.GameId == Config.STAGING_UNIVERSE_ID
Config.VIP_PASS_ID = (Config.IS_PRODUCTION and 2120725656) or 0
Config.VIP_INCOME_MULTIPLIER = 1.25
Config.CASH_PRODUCT_ID = (Config.IS_PRODUCTION and 3745753219) or (Config.IS_STAGING and 3745979160) or 0
Config.CASH_PRODUCT_AMOUNT = 10000
Config.OFFERS = {
    { "VIP Studio", "Permanent +25% income", "VIP", Config.VIP_PASS_ID },
    { "10,000 Cash", "Instant cash • repeatable", "Cash", Config.CASH_PRODUCT_ID },
    { "2x Cash", "Double studio earnings", "Boost", 0 },
    { "2x Fans", "Grow your audience", "Fans", 0 },
    { "Track Promotion", "1 hour of visibility • studio cash", "Promote", 0 },
    { "Cosmetics", "Artist accessories", "Style", 0 },
    { "Studio Themes", "Designer interiors", "Theme", 0 },
    { "Starter Pack", "Career essentials", "Pack", 0 },
    { "Supporter Packs", "Support the game", "Support", 0 },
}

-- Rows are ordered dependencies. X / Z are local to each 27 x 24 studio bay.
local bays = { { -28, -29 }, { 0, -29 }, { 28, -29 }, { -28, -3 }, { 0, -3 }, { 28, -3 }, { -28, 23 }, { 28, 23 } }
local catalog = {
    {
        { "bed", "Starter Bed", 50, 4, -7, -4 },
        { "mic", "Microphone Stand", 95, 5, 4, 3 },
        { "room", "Bedroom Walls", 175, 8, 0, 0 },
        { "studioDesk", "Studio Desk", 310, 12, 5, -6 },
        { "pc", "Computer Setup", 500, 16, 5, -6 },
        { "beat", "Beat Generator", 825, 30, -5, 4 },
    },
    {
        { "garage", "Garage Studio", 1200, 36, 0, 0 },
        { "desk", "Producer Desk", 1700, 48, -5, -5 },
        { "midi", "MIDI Keyboard", 2400, 68, -5, 3 },
        { "speakers", "Studio Speakers", 3300, 86, 6, -6 },
        { "rack", "Sample Rack", 4650, 110, 7, 3 },
        { "server", "Streaming Server", 6200, 160, 1, -7 },
    },
    {
        { "underground", "Underground Studio", 8500, 180, 0, 0 },
        { "booth", "Vocal Booth", 11200, 220, -7, -5 },
        { "acoustic", "Acoustic Wall Panels", 14600, 270, 5, -10 },
        { "mixer", "Mixer Console", 19300, 340, 5, -3 },
        { "drum", "Drum Machine", 25400, 450, -6, 4 },
        { "station", "Producer Station", 33000, 575, 6, 5 },
    },
    {
        { "pro", "Professional Studio", 43000, 700, 0, 0 },
        { "dual", "Dual Monitor Setup", 56000, 840, 0, -6 },
        { "lights", "Neon Lights", 71000, 1050, 0, 0 },
        { "isolator", "Isolation Booth", 92000, 1250, -8, 3 },
        { "amp", "Mastering Rack", 117000, 1600, 8, -4 },
        { "console", "Master Console", 149000, 2000, 4, 4 },
    },
    {
        { "platinum", "Platinum Studio", 190000, 2400, 0, 0 },
        { "plaques", "Record Plaque Wall", 240000, 2900, 0, -10 },
        { "trophies", "Trophy Shelf", 305000, 3600, -7, -5 },
        { "sofa", "Lounge Sofa Set", 386000, 4550, 4, 1 },
        { "awards", "Gold Microphone", 478000, 5300, -8, 4 },
        { "crown", "Neon Crown Sign", 600000, 6800, 0, -10 },
    },
    {
        { "elite", "Elite Studio", 750000, 8500, 0, 0 },
        { "merch", "Merch Stand", 940000, 10400, -5, -6 },
        { "printer", "Merch Printer", 1175000, 12600, 7, -4 },
        { "stock", "Vinyl Stock", 1460000, 15300, -8, 4 },
        { "vip", "VIP Lounge", 1820000, 18700, 4, 4 },
        { "board", "Premium Billboard", 2270000, 23000, 0, -10 },
    },
    {
        { "label", "Record Label", 2830000, 28000, 0, 0 },
        { "terminal", "Record Label Terminal", 3530000, 34800, -6, -6 },
        { "vault", "Vault Upgrade", 4400000, 42000, 7, -6 },
        { "executive", "Executive Desk", 5450000, 50500, 4, 4 },
        { "contract", "Artist Signing Booth", 6770000, 62500, -8, 4 },
        { "marquee", "Label Marquee", 8400000, 77000, 0, -10 },
    },
    {
        { "empire", "Music Empire", 10400000, 93000, 0, 0 },
        { "stage", "Concert Stage", 12900000, 115000, 0, -7 },
        { "rig", "Stage Lighting", 16000000, 140000, 0, -8 },
        { "car", "Luxury Car Display", 19800000, 173000, -3, 3 },
        { "statue", "Platinum Trophy", 24500000, 210000, 9, 4 },
        { "penthouse", "Empire Sky Deck", 30500000, 300000, 0, 0 },
    },
}
Config.UPGRADES = {}
-- One progression ledger. Existing owned IDs, costs, fame, income and six-purchase
-- career milestones are stable. Every twelve purchases improve all twelve slots.
Config.RESIDENCES = {"Starter Corner", "Small Studio", "Modern Apartment", "Luxury Loft", "Sky Penthouse"}
local order = {"Floor","Window","Wall","Door","Bed","Studio","Light","Kitchen","Bath","Lounge","Decor","Terrace"}
local first = {"Bed","Studio","Floor","Window","Wall","Door","Light","Kitchen","Bath","Lounge","Decor","Terrace"}
local titles = {
    Bed={"Single bed","Double bed","Upholstered bed","King suite"},
    Lounge={"Loveseat","Lounge & TV","Corner lounge","Modular lounge"},
    Kitchen={"Kitchenette","Fitted kitchen","Chef's kitchen","Marble island"},
    Studio={"PC & microphone","MIDI studio","Mixing studio","Producer suite"},
    Light={"Ceiling lamp","Pendant light","Twin rings","Chandelier"},
    Window={"Wide window","Picture window","Full glazing","Panorama"},
    Wall={"Painted walls","Plaster panels","Oak slats","Marble & oak"},
    Bath={"Washroom","Glass shower","Private spa","Luxury bath"},
    Decor={"Books & plants","Gallery wall","Display shelf","Platinum gallery"},
    Door={"Oak door","Modern door","Brass entry","Smart door"},
    Terrace={"Bistro set","Patio lounge","Outdoor sofa","Terrace suite"},
}
function Config.residence(owned)
    local levels = {}
    for _, slot in ipairs(order) do levels[slot] = 1 end
    for _, item in ipairs(Config.UPGRADES) do
        if owned[item.id] then
            levels[item.slot] = math.max(levels[item.slot],item.tier)
        end
    end
    levels.Roof = levels.Floor
    return levels
end
for stage, rows in ipairs(catalog) do
    local x, z = unpack(bays[stage])
    for n, row in ipairs(rows) do
        local prior = Config.UPGRADES[#Config.UPGRADES]
        local index = #Config.UPGRADES
        local tier = math.floor(index/#order)+2
        local slot = (tier==2 and first or order)[index%#order+1]
        table.insert(Config.UPGRADES, {
            id = row[1],
            slot = slot,
            tier = tier,
            name = slot=="Floor" and Config.RESIDENCES[tier] or titles[slot][tier-1],
            price = math.round(row[3] * Config.STAGE_COST[stage]),
            income = row[4],
            fame = math.ceil(row[4] ^ 0.79),
            x = x + row[5],
            z = z + row[6],
            stage = stage,
            padX = n % 2 == 1 and -4.8 or 5,
            padZ = 27,
            requires = prior and prior.id,
            complete = n == #rows,
        })
    end
end
return Config
