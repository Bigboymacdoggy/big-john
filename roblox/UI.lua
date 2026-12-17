-- Shared look for every Big John screen: colours, fonts, buttons that work with mouse, touch and controller.
local TweenService = game:GetService("TweenService")
local UI = {}
UI.RED = Color3.fromRGB(200, 16, 46)
UI.DARK = Color3.fromRGB(26, 10, 32)
UI.CARD = Color3.fromRGB(42, 20, 50)
UI.CREAM = Color3.fromRGB(255, 247, 224)
UI.YELLOW = Color3.fromRGB(255, 225, 74)
UI.GREEN = Color3.fromRGB(61, 220, 132)
UI.BLUE = Color3.fromRGB(47, 111, 214)
UI.WHITE = Color3.new(1, 1, 1)
UI.FONT = Enum.Font.GothamBlack
UI.BODY = Enum.Font.GothamBold

function UI.new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
function UI.corner(o, r) UI.new("UICorner", { CornerRadius = UDim.new(0, r or 12) }, o) return o end
function UI.stroke(o, c, t) UI.new("UIStroke", { Color = c or UI.WHITE, Thickness = t or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) return o end
function UI.pad(o, p) UI.new("UIPadding", { PaddingTop = UDim.new(0, p), PaddingBottom = UDim.new(0, p), PaddingLeft = UDim.new(0, p), PaddingRight = UDim.new(0, p) }, o) return o end
function UI.list(o, dir, gap, align)
	return UI.new("UIListLayout", { FillDirection = dir or Enum.FillDirection.Vertical, Padding = UDim.new(0, gap or 8), HorizontalAlignment = align or Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, o)
end
function UI.label(parent, text, size, props)
	local l = UI.new("TextLabel", { BackgroundTransparency = 1, Text = text, Font = UI.FONT, TextSize = size or 24, TextColor3 = UI.WHITE, Size = UDim2.new(1, 0, 0, (size or 24) + 8), TextWrapped = true }, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
-- a chunky button; selectable so a controller can reach it, with a gold ring when highlighted
function UI.button(parent, text, props)
	local b = UI.new("TextButton", { Text = text, Font = UI.FONT, TextSize = 20, TextColor3 = UI.WHITE, BackgroundColor3 = UI.RED, AutoButtonColor = true, Size = UDim2.fromOffset(180, 48), Selectable = true }, parent)
	UI.corner(b, 12)
	for k, v in pairs(props or {}) do b[k] = v end
	local ring = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = "", Size = UDim2.fromScale(1, 1) })
	UI.corner(ring, 14); UI.new("UIStroke", { Color = UI.YELLOW, Thickness = 4 }, ring)
	b.SelectionImageObject = ring
	return b
end
-- Big John's square head drawn with frames (colour, size in pixels)
function UI.head(parent, colour, px, mood)
	local h = UI.new("Frame", { BackgroundColor3 = colour or UI.RED, Size = UDim2.fromOffset(px, px * .9), BorderSizePixel = 0 }, parent)
	UI.corner(h, math.floor(px * .14))
	local function f(x, y, w, hh) UI.new("Frame", { BackgroundColor3 = Color3.fromRGB(17, 17, 17), BorderSizePixel = 0, Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, hh) }, h) end
	f(.25, .27, .14, .2); f(.61, .27, .14, .2)
	if mood == "scream" then f(.35, .58, .3, .28) else f(.29, .66, .42, .08); f(.23, .58, .07, .13); f(.70, .58, .07, .13) end
	return h
end
function UI.tween(o, t, props, style) local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props); tw:Play() return tw end
return UI
