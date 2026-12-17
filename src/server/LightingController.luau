local LightingController = {}
local rgb = Color3.fromRGB
function LightingController.apply(l)
    l.ClockTime = 17.64
    l.GeographicLatitude = 26
    l.Brightness = 3.08
    l.Ambient = rgb(132, 124, 119)
    l.OutdoorAmbient = rgb(172, 159, 158)
    l.ColorShift_Top = rgb(47, 30, 16)
    l.ColorShift_Bottom = rgb(19, 15, 12)
    l.EnvironmentDiffuseScale = 0.46
    l.EnvironmentSpecularScale = 0.6
    l.GlobalShadows = true
    l.ShadowSoftness = 0.36
    local function effect(class, values)
        local e = l:FindFirstChild("Rap" .. class) or l:FindFirstChildOfClass(class) or Instance.new(class)
        e.Name = "Rap" .. class
        for k, v in pairs(values) do
            e[k] = v
        end
        e.Parent = l
    end
    effect("BloomEffect", { Intensity = 0.26, Size = 26, Threshold = 1.35 })
    effect("ColorCorrectionEffect", { Contrast = 0.06, Saturation = 0.1, TintColor = rgb(255, 249, 242) })
    effect("SunRaysEffect", { Intensity = 0.044, Spread = 0.73 })
    effect(
        "Atmosphere",
        {
            Density = 0.326,
            Offset = 0.08,
            Color = rgb(255, 211, 183),
            Decay = rgb(219, 148, 173),
            Haze = 2.12,
            Glare = 0.32,
        }
    )
end
return LightingController
