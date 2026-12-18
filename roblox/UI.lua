-- Shared look for every Big John screen, copied from the website: cream pages, red header, white panels,
-- red "go" buttons, segmented pickers. Works with mouse, touch and controller.
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UIS = game:GetService("UserInputService")
local Art = require(script.Parent:WaitForChild("Art"))
local UI = {}
UI.Art = Art
-- website colours (light theme)
UI.RED = Color3.fromRGB(200, 16, 46)      -- --red #c8102e
UI.REDD = Color3.fromRGB(158, 11, 35)     -- --redd
UI.HI = Color3.fromRGB(255, 225, 74)      -- --hi #ffe14a
UI.YELLOW = UI.HI
UI.BG = Color3.fromRGB(255, 253, 247)     -- --bg #fffdf7
UI.INK = Color3.fromRGB(29, 20, 22)       -- --ink #1d1416
UI.MUT = Color3.fromRGB(107, 90, 93)      -- --mut #6b5a5d
UI.LINE = Color3.fromRGB(236, 223, 216)   -- --line #ecdfd8
UI.LINE2 = Color3.fromRGB(220, 208, 202)  -- game pages use #dcd0ca
UI.CARD = Color3.fromRGB(255, 243, 236)   -- --card #fff3ec
UI.PANEL = Color3.fromRGB(255, 255, 255)  -- --panel
UI.ONLINE = Color3.fromRGB(31, 157, 85)   -- .otag #1f9d55
UI.GREEN = Color3.fromRGB(61, 220, 132)
UI.BLUE = Color3.fromRGB(47, 111, 214)
UI.WHITE = Color3.new(1, 1, 1)
UI.DARK = Color3.fromRGB(26, 10, 32)
-- fonts: Roblox has no Inter or Archivo Black, these are the closest it has
UI.H = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)        -- headings (Archivo Black)
UI.B = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)   -- buttons, bold text (Inter 800)
UI.T = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Regular)     -- body text (Inter)
UI.TB = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
UI.FONT = Enum.Font.GothamBlack -- old names some games still use
UI.BODY = Enum.Font.GothamBold

-- what we're running on: a console on a TV across the room, a phone, a tablet or a computer
function UI.device()
	local ok, ten = pcall(function() return GuiService:IsTenFootInterface() end)
	if ok and ten then return "console" end
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
	if UIS.TouchEnabled and not UIS.KeyboardEnabled then return math.min(v.X, v.Y) < 500 and "phone" or "tablet" end
	return "desktop"
end
UI.DEV = UI.device()
UI.touch = UI.DEV == "phone" or UI.DEV == "tablet"
UI.k = UI.DEV == "console" and 1.3 or 1 -- a TV is far away, so cards and menus are drawn 30% bigger there
UI.tap = UI.DEV == "console" and 52 or UI.touch and 48 or 40 -- the smallest comfortable button height
-- draw a centred frame at its proper size for this device, shrinking it whenever it wouldn't fit on the screen
function UI.fit(frame, want, margin)
	local s = Instance.new("UIScale"); s.Parent = frame
	margin = margin or 24
	local function upd()
		local cam = workspace.CurrentCamera; if not cam or not frame.Parent then return end
		local v = cam.ViewportSize
		local raw = frame.AbsoluteSize / math.max(.01, s.Scale)
		if raw.X < 1 or raw.Y < 1 then return end
		local sc = math.min(want or UI.k, (v.X - margin) / raw.X, (v.Y - margin) / raw.Y)
		sc = math.max(.45, sc)
		if math.abs(sc - s.Scale) > .01 then s.Scale = sc end
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(upd) end)
	local cam = workspace.CurrentCamera; if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(upd) end
	task.defer(upd)
	return s
end
function UI.new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
function UI.merge(a, b) local r = {} for k, v in pairs(a or {}) do r[k] = v end for k, v in pairs(b or {}) do r[k] = v end return r end
function UI.corner(o, r) UI.new("UICorner", { CornerRadius = UDim.new(0, r or 12) }, o) return o end
function UI.stroke(o, c, t) return UI.new("UIStroke", { Color = c or UI.LINE, Thickness = t or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
function UI.pad(o, p, px) UI.new("UIPadding", { PaddingTop = UDim.new(0, p), PaddingBottom = UDim.new(0, p), PaddingLeft = UDim.new(0, px or p), PaddingRight = UDim.new(0, px or p) }, o) return o end
function UI.list(o, dir, gap, align, valign)
	return UI.new("UIListLayout", { FillDirection = dir or Enum.FillDirection.Vertical, Padding = UDim.new(0, gap or 8), HorizontalAlignment = align or Enum.HorizontalAlignment.Center, VerticalAlignment = valign or Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, o)
end
function UI.label(parent, text, size, props)
	if UI.DEV == "phone" and size and size < 13 then size = 13 end -- nothing too small to read on a phone
	local l = UI.new("TextLabel", { BackgroundTransparency = 1, Text = text, FontFace = UI.B, TextSize = size or 16, TextColor3 = UI.INK, Size = UDim2.new(1, 0, 0, math.floor((size or 16) * 1.5)), TextWrapped = true }, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
function UI.h(parent, text, size, props) return UI.label(parent, text, size or 22, UI.merge({ FontFace = UI.H, TextXAlignment = Enum.TextXAlignment.Left }, props)) end
function UI.text(parent, text, size, props) return UI.label(parent, text, size or 14, UI.merge({ FontFace = UI.T, TextColor3 = UI.MUT, TextXAlignment = Enum.TextXAlignment.Left, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), RichText = true }, props)) end

local function ring(b, r)
	local rg = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = "", Size = UDim2.fromScale(1, 1) })
	UI.corner(rg, (r or 12) + 2); UI.new("UIStroke", { Color = UI.HI, Thickness = 3 }, rg)
	b.SelectionImageObject = rg
end
UI.ring = ring
-- website .btn.go: red, rounded 12, bold white text. Selectable for controllers, gold ring when picked (like :focus-visible)
function UI.button(parent, text, props)
	local b = UI.new("TextButton", { Text = text, FontFace = UI.B, TextSize = 16, TextColor3 = UI.WHITE, BackgroundColor3 = UI.RED, AutoButtonColor = true, Size = UDim2.fromOffset(180, 46), Selectable = true }, parent)
	UI.corner(b, 12)
	local st = UI.stroke(b, UI.RED, 2); st.Name = "Border"
	for k, v in pairs(props or {}) do b[k] = v end
	if props and props.BackgroundColor3 then st.Color = props.BackgroundColor3 end
	ring(b)
	return b
end
-- website .btn / .ghost: white with a grey border
function UI.ghost(parent, text, props)
	local b = UI.button(parent, text, UI.merge({ BackgroundColor3 = UI.PANEL, TextColor3 = UI.INK }, props))
	b.Border.Color = UI.LINE2
	return b
end
-- website .panel: card colour, 2px line border, rounded 18, padded 16
function UI.panel(parent, props)
	local p = UI.new("Frame", UI.merge({ BackgroundColor3 = UI.CARD, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, props), parent)
	UI.corner(p, 18); UI.stroke(p, UI.LINE2, 2); UI.pad(p, 16)
	UI.list(p, Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	return p
end
-- website .seg / .modes: a row of buttons, the chosen one filled (dark ink for .seg, red for .modes)
function UI.seg(parent, options, selected, onPick, red, props)
	local f = UI.new("Frame", UI.merge({ BackgroundColor3 = red and UI.CARD or UI.PANEL, Size = UDim2.new(1, 0, 0, 46) }, props), parent)
	UI.corner(f, 12); UI.stroke(f, UI.LINE2, 2); UI.pad(f, 3)
	UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalFlex = Enum.UIFlexAlignment.Fill }, f)
	local btns = {}
	local function mark()
		for v, b in pairs(btns) do
			local on = v == selected
			b.BackgroundTransparency = on and 0 or 1
			b.BackgroundColor3 = red and UI.RED or UI.INK
			b.TextColor3 = on and (red and UI.WHITE or UI.BG) or UI.INK
		end
	end
	for i, o in ipairs(options) do
		local v, label = o[1], o[2]
		local b = UI.new("TextButton", { Text = label, FontFace = UI.B, TextSize = 15, AutoButtonColor = false, LayoutOrder = i, Size = UDim2.new(0, 10, 1, 0), BorderSizePixel = 0, Selectable = true, TextWrapped = true }, f)
		UI.corner(b, 9); ring(b, 9)
		b.Activated:Connect(function() selected = v; mark(); if onPick then onPick(v) end end)
		btns[v] = b
	end
	mark()
	return f, function(v) selected = v; mark() end, btns
end
-- the bar along the top of every game page (red on most, dark on some): head picture, game name, and "← Big John" on the right.
-- Like the website, the contents sit in a centred strip at most 1000 wide.
function UI.header(parent, title, look, onBack, props)
	local h = UI.new("Frame", UI.merge({ BackgroundColor3 = UI.RED, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 54), ZIndex = 20 }, props), parent)
	local inner = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, 0), Size = UDim2.new(1, -28, 1, 0), ZIndex = 20 }, h)
	UI.new("UISizeConstraint", { MaxSize = Vector2.new(1000, 54) }, inner)
	local x = 0
	local icon
	if look then icon = Art.icon(inner, look, 34, { Position = UDim2.fromOffset(0, 10), ZIndex = 21 }); x = 46 end
	local tl = UI.label(inner, title, 22, { FontFace = UI.H, TextColor3 = UI.WHITE, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - 150, 1, 0), ZIndex = 21, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
	local pill = UI.new("TextButton", { Text = "", AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, 0, .5, 0), Size = UDim2.fromOffset(126, UI.touch and 42 or 34), BackgroundColor3 = UI.WHITE, AutoButtonColor = true, ZIndex = 21, Selectable = true }, inner)
	UI.corner(pill, 17); ring(pill, 17)
	UI.label(pill, "←", 15, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(0, 14, 1, 0), TextColor3 = UI.RED, ZIndex = 22 })
	Art.icon(pill, { c = "#c8102e" }, 20, { Position = UDim2.fromOffset(26, UI.touch and 11 or 7), ZIndex = 22 })
	UI.label(pill, "Big John", 15, { Position = UDim2.fromOffset(52, 0), Size = UDim2.new(1, -54, 1, 0), TextColor3 = UI.RED, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 })
	if onBack then pill.Activated:Connect(onBack) end
	return h, pill, inner, tl
end
-- John's head picture. colour can be a website hex string or a Color3 (nearest palette colour is used)
local PALETTE = { "#c8102e", "#e0569b", "#f26b1d", "#e8b31a", "#7cc63a", "#2f9d55", "#1fa8a0", "#2f6fd6", "#7b3fd1", "#8a5a34", "#8c8c96", "#2a2a30" }
function UI.hexOf(c)
	if typeof(c) == "string" then return c end
	if typeof(c) ~= "Color3" then return "#c8102e" end
	local best, bd = "#c8102e", 1e9
	for _, h in ipairs(PALETTE) do
		local n = tonumber(h:sub(2), 16); local r, g, b = math.floor(n / 65536) / 255, math.floor(n / 256) % 256 / 255, n % 256 / 255
		local d = (r - c.R) ^ 2 + (g - c.G) ^ 2 + (b - c.B) ^ 2
		if d < bd then bd = d; best = h end
	end
	return best
end
function UI.head(parent, colour, px, mood, hat)
	local f = Art.icon(parent, { c = UI.hexOf(colour), h = hat }, px)
	if mood == "scream" or mood == "dark" then for _, i in ipairs(f:GetDescendants()) do if i:IsA("ImageLabel") then i.ImageColor3 = Color3.fromRGB(128, 128, 128) end end end
	return f
end
function UI.tween(o, t, props, style) local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props); tw:Play() return tw end
return UI
