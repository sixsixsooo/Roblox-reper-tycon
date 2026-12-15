local Tween = game:GetService("TweenService")
local U = {}
for k, v in pairs({
    ink = "15111F",
    panel = "251A38",
    card = "392654",
    raised = "50376D",
    edge = "745394",
    violet = "A855F7",
    pink = "E040FB",
    lime = "9DFF00",
    gold = "FFC83D",
    blue = "38BDF8",
    white = "FFFFFF",
    muted = "D6C7ED",
    red = "FF457E",
}) do
    U[k] = Color3.fromHex(v)
end

function U.new(kind, parent, props)
    local obj = Instance.new(kind)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end
function U.round(obj, r)
    return U.new("UICorner", obj, { CornerRadius = UDim.new(0, r or 12) })
end
function U.line(obj, c, t)
    return U.new("UIStroke", obj, { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = c, Thickness = t or 1 })
end
function U.gradient(o, c1, c2, a)
    o.BackgroundColor3 = U.white
    return U.new("UIGradient", o, { Rotation = a or 90, Color = ColorSequence.new(c1, c2) })
end
function U.tween(o, seconds, props)
    local t = Tween:Create(o, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end
function U.rect(parent, x, y, w, h, c, r)
    local f = U.new(
        "Frame",
        parent,
        {
            BackgroundColor3 = c or U.panel,
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(w, h),
            Position = UDim2.fromOffset(x, y),
        }
    )
    if r ~= 0 then
        U.round(f, r)
    end
    return f
end
function U.text(p, str, x, y, w, h, size, c, center)
    local t = U.new(
        "TextLabel",
        p,
        {
            Text = str,
            Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(w, h),
            Font = Enum.Font.GothamBold,
            TextColor3 = c or U.white,
            BackgroundTransparency = 1,
            TextScaled = true,
            TextXAlignment = center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
        }
    )
    U.new("UITextSizeConstraint", t, { MaxTextSize = size, MinTextSize = 7 })
    return t
end
function U.button(p, str, x, y, w, h, c, callback)
    local b = U.new(
        "TextButton",
        p,
        {
            Size = UDim2.fromOffset(w, h),
            Position = UDim2.fromOffset(x + w / 2, y + h / 2),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = c,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = str,
            TextColor3 = if c == U.lime or c == U.gold or c == U.blue then U.ink else U.white,
            TextScaled = true,
            Font = Enum.Font.GothamBlack,
            Active = callback ~= nil,
            Selectable = callback ~= nil,
        }
    )
    U.round(b, math.min(12, h * 0.26))
    U.new("UIPadding", b, { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) })
    U.new("UITextSizeConstraint", b, { MaxTextSize = math.min(18, math.floor(h * 0.48)), MinTextSize = 7 })
    if callback then
        local scale = U.new("UIScale", b, {})
        b.MouseEnter:Connect(function()
            U.tween(scale, 0.12, { Scale = 1.035 })
        end)
        b.MouseLeave:Connect(function()
            U.tween(scale, 0.12, { Scale = 1 })
        end)
        b.InputBegan:Connect(function(i)
            if
                i.UserInputType == Enum.UserInputType.Touch
                or i.UserInputType == Enum.UserInputType.MouseButton1
            then
                U.tween(scale, 0.07, { Scale = 0.93 })
            end
        end)
        b.InputEnded:Connect(function()
            U.tween(scale, 0.12, { Scale = 1 })
        end)
        b.Activated:Connect(callback)
    end
    return b
end
function U.scroll(p, x, y, w, h)
    return U.new(
        "ScrollingFrame",
        p,
        {
            Size = UDim2.fromOffset(w, h),
            Position = UDim2.fromOffset(x, y),
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = U.violet,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
        }
    )
end
function U.list(p, gap)
    return U.new("UIListLayout", p, { Padding = UDim.new(0, gap or 9), SortOrder = Enum.SortOrder.LayoutOrder })
end
function U.grid(p, w, h, gap)
    return U.new(
        "UIGridLayout",
        p,
        {
            CellSize = UDim2.fromOffset(w, h),
            CellPadding = UDim2.fromOffset(gap, gap),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }
    )
end
function U.money(n)
    for _, pair in ipairs({ { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }) do
        if n >= pair[1] then
            return string.format("%.2f", n / pair[1]):gsub("%.?0+$", "") .. pair[2]
        end
    end
    return tostring(math.floor(n))
end
function U.bar(p, x, y, w, ratio, c)
    local rail = U.rect(p, x, y, w, 7, U.ink, 6)
    return U.rect(rail, 0, 0, w * ratio, 7, c, 6)
end
function U.vinyl(p, x, y, d, c)
    local base = U.rect(p, x, y, d, d, U.ink, d)
    U.line(base, c, 2)
    U.gradient(base, U.ink, U.raised, 42)
    for i, ratio in ipairs({ 0.79, 0.63, 0.45, 0.14 }) do
        local a = d * (1 - ratio) / 2
        local ring = U.rect(base, a, a, d * ratio, d * ratio, i == 3 and c or U.ink, d)
        U.line(ring, i == 3 and U.white or U.edge)
    end
    return base
end
function U.crown(p, x, y, s, c)
    local points =
        { { 0, 1 }, { -0.18, 0 }, { 0.5, 0.55 }, { 1, -0.43 }, { 1.5, 0.55 }, { 2.18, 0 }, { 2, 1 }, { 0, 1 } }
    for i = 2, #points do
        local a, b = points[i - 1], points[i]
        local dx, dy = b[1] - a[1], b[2] - a[2]
        local len = s * math.sqrt(dx * dx + dy * dy)
        local f =
            U.rect(p, x + s * (a[1] + dx / 2) - len / 2, y + s * (a[2] + dy / 2) - s * 0.09, len, s * 0.18, c, 3)
        f.Rotation = math.deg(math.atan2(dy, dx))
    end
    U.rect(p, x, y + 1.24 * s, 2 * s, 0.16 * s, c, 3)
end
function U.logo(p, x, y)
    local f = U.rect(p, x, y, 390, 185, U.ink)
    f.BackgroundTransparency = 1
    f.Rotation = -6
    U.vinyl(f, 0, 62, 85, U.violet)
    U.vinyl(f, 305, 62, 85, U.violet)
    for i, str in ipairs({ "RAPPER", "TYCOON" }) do
        local t = U.text(f, str, 27, 34 + (i - 1) * 59, 336, 78, 78, i == 1 and U.white or U.lime, true)
        t.Font = Enum.Font.GothamBlack
        U.new("UIStroke", t, { Color = U.ink, Thickness = 6 })
    end
    U.crown(f, 170, 7, 24, U.gold)
    return f
end
return U
