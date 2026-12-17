-- Big John's Games: the menu, the Your John maker, and the game runner. Works with mouse, touch and controller.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local CAS = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local BJ = RS:WaitForChild("BJ")
local UI = require(BJ:WaitForChild("UI"))
local Look = require(BJ:WaitForChild("JohnLook"))
local Remotes = BJ:WaitForChild("Remotes")

local GAMES = {
	{ id = "Avatar", name = "Your John", desc = "Pick your colour, hat and suit", kind = "avatar", col = Color3.fromRGB(200, 16, 46) },
	{ id = "Wordle", name = "John Wordle", desc = "Guess the hidden word", kind = "screen", col = Color3.fromRGB(43, 178, 76) },
	{ id = "Johntris", name = "Johntris", desc = "Stack the blocks, clear lines", kind = "screen", col = Color3.fromRGB(123, 63, 209) },
	{ id = "Flappy", name = "Flappy John", desc = "Tap to flap through the pipes", kind = "screen", col = Color3.fromRGB(53, 201, 240) },
	{ id = "PacJohn", name = "Pac-John", desc = "Eat the pizza, dodge the crew", kind = "screen", col = Color3.fromRGB(245, 197, 24) },
	{ id = "JohnJump", name = "John Jump", desc = "Bounce up an endless tower", kind = "screen", col = Color3.fromRGB(122, 201, 67) },
	{ id = "Johnnetry", name = "Johnnetry Dash", desc = "Jump to the beat", kind = "screen", col = Color3.fromRGB(255, 61, 127) },
	{ id = "Connect4", name = "Connect 4", desc = "Four in a row vs Big John", kind = "screen", col = Color3.fromRGB(47, 111, 214) },
	{ id = "Battleships", name = "Battleships", desc = "Sink Big John's fleet", kind = "screen", col = Color3.fromRGB(31, 168, 160) },
	{ id = "Chess", name = "Big John Chess", desc = "Chess with trash talk", kind = "screen", col = Color3.fromRGB(138, 90, 52) },
	{ id = "Obby", name = "John's Obby", desc = "14 stages to the trophy", kind = "zone", col = Color3.fromRGB(255, 138, 42) },
	{ id = "Ragdoll", name = "John Ragdoll Engine", desc = "Push people over", kind = "zone", col = Color3.fromRGB(176, 79, 224) },
	{ id = "Backrooms", name = "Big John's Backrooms", desc = "He's in here with you", kind = "zone", col = Color3.fromRGB(201, 176, 74) },
	{ id = "JohnRun", name = "John Run", desc = "Run, Big John is behind you", kind = "zone", col = Color3.fromRGB(230, 60, 60) },
	{ id = "JohnKart", name = "John Kart", desc = "Race the crew", kind = "zone", col = Color3.fromRGB(61, 220, 132) },
	{ id = "Bowling", name = "Big John Bowling", desc = "Ten frames, Big John pins", kind = "zone", col = Color3.fromRGB(255, 59, 138) },
	{ id = "FiveNights", name = "5 Nights at John's", desc = "Survive until 6 AM", kind = "zone", col = Color3.fromRGB(70, 60, 80) },
	{ id = "JTA", name = "John Theft Auto", desc = "Cars, cops and pizza", kind = "zone", col = Color3.fromRGB(255, 179, 107) },
}

local gui = UI.new("ScreenGui", { Name = "BigJohn", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 10 }, player:WaitForChild("PlayerGui"))
local controls
task.spawn(function()
	local ok, pm = pcall(function() return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")) end)
	if ok then controls = pm:GetControls(); controls:Disable() end
end)
local locked = true
local moveWS, moveJP = 16, 50
local function setControls(on)
	locked = not on
	if controls then if on then controls:Enable() else controls:Disable() end end
	-- also freeze the character itself, in case the default controls aren't there
	local ch = player.Character; local h = ch and ch:FindFirstChildOfClass("Humanoid")
	if h then h.UseJumpPower = true; h.WalkSpeed = on and moveWS or 0; h.JumpPower = on and moveJP or 0 end
end
local current = nil
player.CharacterAdded:Connect(function(ch)
	ch:WaitForChild("Humanoid", 5); task.wait(.3); setControls(not locked)
	if current and current.onSpawn then task.spawn(current.onSpawn, ch) end
end)
task.defer(function() setControls(false) end)
local function usingPad() local t = UIS:GetLastInputType().Name return t:find("Gamepad") ~= nil end

-- toast messages
local toastF = UI.new("TextLabel", { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -24), Size = UDim2.fromOffset(420, 44), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .25, TextColor3 = UI.WHITE, Font = UI.BODY, TextSize = 18, Visible = false, ZIndex = 50 }, gui)
UI.corner(toastF, 22)
local toastN = 0
local function toast(t) toastN += 1; local n = toastN; toastF.Text = t; toastF.Visible = true; task.delay(2.4, function() if toastN == n then toastF.Visible = false end end) end

----------------------------------------------------------------- the menu
local menu = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = UI.DARK, BorderSizePixel = 0 }, gui)
UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(UI.RED, UI.DARK), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.45, 0), NumberSequenceKeypoint.new(1, 0) }) }, menu)
local header = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 56), Size = UDim2.new(1, 0, 0, 90) }, menu)
UI.list(header, Enum.FillDirection.Horizontal, 16)
local bigHead = UI.head(header, UI.RED, 80); UI.stroke(bigHead, UI.WHITE, 3)
local titleBox = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(460, 90) }, header)
UI.label(titleBox, "BIG JOHN'S GAMES", 44, { Size = UDim2.new(1, 0, 0, 52), TextXAlignment = Enum.TextXAlignment.Left, TextScaled = true })
UI.label(titleBox, "Pick a game. Your John comes with you.", 18, { Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 0, 24), Font = UI.BODY, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 220, 220) })
local grid = UI.new("ScrollingFrame", { Position = UDim2.new(0, 16, 0, 156), Size = UDim2.new(1, -32, 1, -170), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Selectable = false }, menu)
local layout = UI.new("UIGridLayout", { CellPadding = UDim2.fromOffset(12, 12), CellSize = UDim2.new(.25, -12, 0, 150), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, grid)
UI.new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 24), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, grid)
local function fitGrid()
	local w = grid.AbsoluteSize.X
	local cols = math.clamp(math.floor(w / 230), 2, 6)
	layout.CellSize = UDim2.new(1 / cols, -12, 0, w < 520 and 130 or 150)
end
grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitGrid); task.defer(fitGrid)

local tiles = {}
local openGame
for i, g in ipairs(GAMES) do
	local t = UI.new("TextButton", { Text = "", LayoutOrder = i, BackgroundColor3 = g.col, AutoButtonColor = true, Selectable = true }, grid)
	UI.corner(t, 16); UI.stroke(t, Color3.new(1, 1, 1), 0)
	local ring = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = "", Size = UDim2.fromScale(1, 1) }); UI.corner(ring, 18); UI.new("UIStroke", { Color = UI.YELLOW, Thickness = 5 }, ring); t.SelectionImageObject = ring
	UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170)) }, t)
	local h = UI.head(t, g.id == "Avatar" and UI.RED or g.col:Lerp(Color3.new(1, 1, 1), .25), 46); h.Position = UDim2.fromOffset(12, 12); UI.stroke(h, Color3.new(1, 1, 1), 2)
	if g.id == "Avatar" then t:SetAttribute("avatarTile", true) end
	UI.label(t, g.name, 20, { Position = UDim2.fromOffset(12, 66), Size = UDim2.new(1, -24, 0, 26), TextXAlignment = Enum.TextXAlignment.Left, TextScaled = true, TextStrokeTransparency = .6 })
	UI.label(t, g.desc, 14, { Position = UDim2.fromOffset(12, 94), Size = UDim2.new(1, -24, 0, 34), Font = UI.BODY, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = Color3.fromRGB(255, 255, 255), TextTransparency = .1 })
	local tag = g.kind == "zone" and "3D" or g.kind == "avatar" and "YOU" or "2D"
	local tg = UI.label(t, tag, 13, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(44, 22), BackgroundTransparency = .3, BackgroundColor3 = Color3.new(0, 0, 0) }); UI.corner(tg, 11)
	t.Activated:Connect(function() openGame(g) end)
	tiles[i] = t
end
local function selectFirst() if usingPad() or UIS.GamepadEnabled and not UIS.TouchEnabled and not UIS.KeyboardEnabled then GuiService.SelectedObject = tiles[1] end end

----------------------------------------------------------------- back button and running games
local backBtn = UI.button(gui, "◀ Menu", { AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(16, 60), Size = UDim2.fromOffset(120, 42), TextSize = 18, Visible = false, ZIndex = 40, BackgroundColor3 = Color3.fromRGB(20, 20, 24) })
UI.stroke(backBtn, UI.WHITE, 2)
local padHint = UI.label(backBtn, "Ⓑ", 14, { AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(1, 6, .5, 0), Size = UDim2.fromOffset(24, 24), Visible = false })
local function back()
	if current then
		if current.stop then pcall(current.stop) end
		if current.root then current.root:Destroy() end
		if current.zone then Remotes.GoZone:FireServer("Menu") end
		current = nil
	end
	CAS:UnbindAction("BJBack")
	backBtn.Visible = false; menu.Visible = true; moveWS, moveJP = 16, 50; setControls(false)
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom; cam.FieldOfView = 70
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid"); if h then cam.CameraSubject = h end
	player.CameraMode = Enum.CameraMode.Classic; player.CameraMinZoomDistance = .5; player.CameraMaxZoomDistance = 128
	UIS.MouseBehavior = Enum.MouseBehavior.Default; UIS.MouseIconEnabled = true
	selectFirst()
end
backBtn.Activated:Connect(back)
local function bindBack()
	CAS:BindActionAtPriority("BJBack", function(_, state) if state == Enum.UserInputState.Begin then back() end return Enum.ContextActionResult.Sink end, false, 3000, Enum.KeyCode.ButtonB)
	backBtn.Visible = true; padHint.Visible = UIS.GamepadEnabled
end
local function myLook() local ok, d = pcall(function() return HttpService:JSONDecode(player:GetAttribute("JohnLook") or "") end) return Look.sanitize(ok and d or nil) end
local ctx = { UI = UI, toast = toast, back = back, gui = gui, usingPad = usingPad, look = myLook,
	setMove = function(ws, jp) moveWS, moveJP = ws, jp; setControls(not locked) end,
	lock = function(on) setControls(not on) end,
	select = function(o) if usingPad() or UIS.GamepadEnabled then GuiService.SelectedObject = o end end }

local openAvatar
function openGame(g)
	if g.kind == "avatar" then openAvatar(); return end
	if g.kind == "screen" then
		local mod = BJ:WaitForChild("Games"):FindFirstChild(g.id)
		if not mod then toast(g.name .. " is being built. Coming soon!"); return end
		menu.Visible = false
		local root = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = UI.DARK, BorderSizePixel = 0 }, gui)
		current = { id = g.id, root = root }
		bindBack()
		local ok, stop = pcall(function() return require(mod)(root, ctx) end)
		if not ok then warn(stop); toast("That game crashed: " .. tostring(stop):sub(1, 80)); back(); return end
		current.stop = stop
	else
		local zones = workspace:FindFirstChild("Zones")
		if not (zones and zones:FindFirstChild(g.id)) then toast(g.name .. " is being built. Coming soon!"); return end
		menu.Visible = false; current = { id = g.id, zone = true }
		Remotes.GoZone:FireServer(g.id); setControls(true); bindBack()
		local mod = BJ:WaitForChild("Games"):FindFirstChild(g.id)
		if mod then
			local ok, ret = pcall(function() return require(mod)(gui, ctx) end)
			if not ok then warn(ret); toast("That game crashed: " .. tostring(ret):sub(1, 80)); back(); return end
			if type(ret) == "table" then current.stop = ret.stop; current.onSpawn = ret.onSpawn else current.stop = ret end
		end
	end
end

----------------------------------------------------------------- Your John
function openAvatar(over)
	menu.Visible = false
	local d = over or myLook()
	local root = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = UI.DARK, BorderSizePixel = 0 }, gui)
	current = { id = "Avatar", root = root }; bindBack()
	UI.label(root, "YOUR JOHN", 40, { Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 0, 46) })
	local vp = UI.new("ViewportFrame", { Position = UDim2.new(0, 20, 0, 110), Size = UDim2.new(.38, -20, 1, -130), BackgroundColor3 = Color3.fromRGB(255, 247, 224), Ambient = Color3.fromRGB(170, 170, 170), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1, -1) }, root)
	UI.corner(vp, 18)
	local cam = UI.new("Camera", { FieldOfView = 40 }, vp); vp.CurrentCamera = cam
	local model, spin = nil, 0
	local function rebuild() if model then model:Destroy() end model = Look.model(d, 1); model.Parent = vp end
	rebuild()
	local hb = RunService.RenderStepped:Connect(function(dt)
		spin += dt * .8
		if model then model:PivotTo(CFrame.new(0, 3.2, 0) * CFrame.Angles(0, spin, 0)) end
		cam.CFrame = CFrame.lookAt(Vector3.new(0, 4.6, -13), Vector3.new(0, 3.6, 0))
	end)
	local panel = UI.new("ScrollingFrame", { Position = UDim2.new(.38, 16, 0, 110), Size = UDim2.new(.62, -36, 1, -130), BackgroundTransparency = 1, BorderSizePixel = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollBarThickness = 6, Selectable = false }, root)
	UI.list(panel, Enum.FillDirection.Vertical, 10, Enum.HorizontalAlignment.Left)
	local sendAt = 0
	local function send() sendAt = os.clock(); local my = sendAt; task.delay(.35, function() if my == sendAt then Remotes.SetAvatar:FireServer(d) end end) end
	local first
	local function section(title, items, key, label, colourOf)
		UI.label(panel, title, 22, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 28) })
		local row = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, panel)
		UI.new("UIGridLayout", { CellSize = colourOf and UDim2.fromOffset(52, 52) or UDim2.fromOffset(118, 44), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, row)
		local btns = {}
		local function mark() for v, b in pairs(btns) do local s = b:FindFirstChildOfClass("UIStroke"); s.Thickness = (d[key] == v) and 4 or 0 end end
		for i, v in ipairs(items) do
			local b = UI.button(row, colourOf and "" or label[v], { LayoutOrder = i, TextSize = 15, BackgroundColor3 = colourOf and Look.hex(v) or Color3.fromRGB(60, 30, 70) })
			UI.stroke(b, UI.WHITE, 0)
			b.Activated:Connect(function() d[key] = v; mark(); rebuild(); send() end)
			btns[v] = b; first = first or b
		end
		mark()
	end
	section("Colour", Look.COLOURS, "c", nil, true)
	section("Hat", Look.HATS, "h", Look.HAT_NAMES)
	section("Suit", Look.SUITS, "s", Look.SUIT_NAMES)
	local rnd = UI.button(panel, "Surprise me", { BackgroundColor3 = UI.BLUE, Size = UDim2.fromOffset(200, 46) })
	rnd.Activated:Connect(function()
		local nd = { c = Look.COLOURS[math.random(#Look.COLOURS)], h = Look.HATS[math.random(#Look.HATS)], s = Look.SUITS[math.random(#Look.SUITS)] }
		Remotes.SetAvatar:FireServer(nd); back(); openAvatar(nd)
	end)
	UI.label(panel, "Saved to your Roblox account. Everyone sees your John in every game.", 15, { Font = UI.BODY, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(220, 200, 230) })
	ctx.select(first)
	current.stop = function() hb:Disconnect() end
end

----------------------------------------------------------------- start
local spot = workspace:WaitForChild("MenuSpot", 5)
UIS.LastInputTypeChanged:Connect(function() padHint.Visible = UIS.GamepadEnabled and backBtn.Visible; if menu.Visible and usingPad() and not GuiService.SelectedObject then GuiService.SelectedObject = tiles[1] end end)
selectFirst()
