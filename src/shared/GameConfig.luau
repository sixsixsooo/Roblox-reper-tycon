local Config = {}

Config.UPGRADES = {
    { id = "mic", name = "Starter Mic", price = 50, income = 5, fame = 1, color = Color3.fromRGB(100, 220, 255) },
    { id = "desk", name = "Producer Desk", price = 250, income = 18, fame = 2, color = Color3.fromRGB(186, 119, 255) },
    { id = "booth", name = "Vocal Booth", price = 850, income = 55, fame = 4, color = Color3.fromRGB(255, 108, 169) },
    { id = "speakers", name = "Studio Speakers", price = 2400, income = 135, fame = 8, color = Color3.fromRGB(255, 191, 83) },
    { id = "lights", name = "Neon Lights", price = 7000, income = 350, fame = 16, color = Color3.fromRGB(93, 255, 192) },
    { id = "stage", name = "Concert Stage", price = 20000, income = 900, fame = 35, color = Color3.fromRGB(255, 111, 95) },
}

Config.BASE_INCOME = 5
Config.MAX_TRACKS = 3
Config.TRACK_STEPS = 16
Config.TRACK_LANES = 4
Config.TRACK_BONUS_CAP = 0.5
Config.PRODUCTION_UNIVERSE_ID = 10787510723
Config.STAGING_UNIVERSE_ID = 10787527407
Config.IS_PRODUCTION = game.GameId == Config.PRODUCTION_UNIVERSE_ID
Config.IS_STAGING = game.GameId == Config.STAGING_UNIVERSE_ID
-- Staging has no game pass yet. Keep VIP unavailable there until a real pass ID is configured.
Config.VIP_PASS_ID = (Config.IS_PRODUCTION and 2120725656) or 0
Config.VIP_INCOME_MULTIPLIER = 1.25
Config.CASH_PRODUCT_ID = (Config.IS_PRODUCTION and 3745753219) or (Config.IS_STAGING and 3745979160) or 0
Config.CASH_PRODUCT_AMOUNT = 10000

return Config
