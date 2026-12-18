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
local W = require(BJ:WaitForChild("Web3D"))
local Remotes = BJ:WaitForChild("Remotes")

-- same names, words and icons as the website's "Fun things" cards. hb = header bar colour, hi = head icon in the header
local DARKBAR = { tris = Color3.fromRGB(28, 16, 34), pac = Color3.fromRGB(26, 10, 18), jd = Color3.fromRGB(20, 10, 28) }
local GAMES = {
	{ id = "Avatar", name = "Your John", title = "Your John", desc = "Pick your colour, hat and suit. Used in all the games.", kind = "avatar", head = true },
	{ id = "Chess", name = "Big John Chess", desc = "Play Big John at five levels, or learn from scratch.", kind = "screen", icon = "chess", hi = true, online = true },
	{ id = "Wordle", name = "Big John Wordle", desc = "4 to 7 letter words, easy to hard.", kind = "screen", icon = "wordle", hi = true },
	{ id = "Connect4", name = "Connect 4", desc = "Beat Big John on easy, medium or hard.", kind = "screen", icon = "connect4", hi = true, online = true },
	{ id = "Battleships", name = "Battleships", desc = "Sink Big John’s fleet before he sinks yours.", kind = "screen", icon = "battle", hi = true, online = true },
	{ id = "Flappy", name = "Flappy John", desc = "Tap to flap his head through the pipes. Chase the gold medal.", kind = "screen", head = true, hi = true },
	{ id = "FiveNights", name = "5 Nights at John’s", desc = "3D horror. Survive the night shift at Big John’s Pizzeria. Jump scares!", kind = "zone", head = "dark" },
	{ id = "Johnnetry", name = "Johnnetry Dash", desc = "Jump and fly Big John’s head through spikes to the beat. Three levels.", kind = "screen", icon = "jd", hb = DARKBAR.jd },
	{ id = "JohnKart", name = "John Kart", desc = "3D kart racing against the crew. Drift, boost and win three laps.", kind = "zone", icon = "kart", online = true },
	{ id = "PacJohn", name = "Pac-John", desc = "Eat every pizza slice while the crew chase you round the maze.", kind = "screen", icon = "pac", hb = DARKBAR.pac },
	{ id = "Johntris", name = "Johntris", desc = "Stack the falling Big John blocks and clear lines.", kind = "screen", icon = "tris", hb = DARKBAR.tris },
	{ id = "JohnJump", name = "John Jump", desc = "Bounce Big John up an endless tower. Springs, rockets and the crew.", kind = "screen", icon = "jump" },
	{ id = "JohnRun", name = "John Run", desc = "3D endless runner. Big John is right behind you. Dodge, jump, slide.", kind = "zone", icon = "run" },
	{ id = "Obby", name = "John's Obby", desc = "3D obstacle course in the sky. 14 stages of lava, spinners and jump pads.", kind = "zone", icon = "obby", online = true },
	{ id = "Bowling", name = "Big John Bowling", desc = "Ten-pin bowling in 3D. Bowl solo or take on Big John.", kind = "zone", icon = "bowl" },
	{ id = "Ragdoll", name = "John Ragdoll Engine", desc = "3D sandbox where everyone goes floppy. Push, fling, launch and slide.", kind = "zone", icon = "rag", online = true },
	{ id = "Backrooms", name = "Big John's Backrooms", desc = "First-person horror. Endless yellow rooms, and Big John is in here with you.", kind = "zone", icon = "back", online = true },
	{ id = "Doors", name = "John's Doors", desc = "NEW. 100 doors through Big John's Hotel. Hide when the lights flicker, and run when his eyes appear.", kind = "zone", head = "dark", online = true },
	{ id = "JTA", name = "John Theft Auto", desc = "Open-world John City. Borrow cars, race, deliver pizzas, hit stunt ramps and lose the police.", kind = "zone", icon = "jta", online = true },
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

-- toast messages, like the website: a dark pill a third of the way down the screen
local toastF = UI.new("TextLabel", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .34), Size = UDim2.fromOffset(0, 40), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = UI.INK, TextColor3 = UI.BG, FontFace = UI.B, TextSize = 16, Visible = false, ZIndex = 200 }, gui)
UI.corner(toastF, 10); UI.new("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, toastF)
UI.fit(toastF)
local toastN = 0
local function toast(t, secs) toastN += 1; local n = toastN; toastF.Text = t; toastF.Visible = true; task.delay(secs or 1.5, function() if toastN == n then toastF.Visible = false end end) end

-- saved data, like the website's localStorage but kept on your Roblox account
local store, storeLoaded = {}, false
task.spawn(function()
	local ok, d = pcall(function() return Remotes:WaitForChild("GetData"):InvokeServer() end)
	if ok and type(d) == "table" then for k, v in pairs(d) do if store[k] == nil then store[k] = v end end end
	storeLoaded = true
end)
local LS = {}
function LS.get(k, def) local v = store[k] if v == nil then return def end return v end
function LS.set(k, v) store[k] = v; pcall(function() Remotes.SetData:FireServer(k, v) end) end
function LS.ready() local t = os.clock() while not storeLoaded and os.clock() - t < 5 do task.wait() end end

-- website dialog: white card over a dark backdrop, title and × at the top
local function dialog(title, build, width)
	local back = UI.new("TextButton", { Name = "Dialog", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(10, 5, 6), BackgroundTransparency = .45, Size = UDim2.fromScale(1, 1), ZIndex = 150, Selectable = false }, gui)
	local d = UI.new("Frame", { Active = true, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(width or 440, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = UI.PANEL, ZIndex = 151 }, back)
	UI.corner(d, 18); UI.new("UISizeConstraint", { MaxSize = Vector2.new(width or 440, 2000) }, d)
	UI.fit(d) -- bigger on a TV, shrunk to fit on a small phone
	UI.new("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 18), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, d)
	UI.list(d, Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local top = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 0, ZIndex = 152 }, d)
	UI.h(top, title, 21, { Size = UDim2.new(1, -44, 1, 0), ZIndex = 152 })
	local x = UI.new("TextButton", { Text = "×", FontFace = UI.B, TextSize = 22, TextColor3 = UI.INK, BackgroundColor3 = UI.CARD, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(38, 38), ZIndex = 152, Selectable = true }, top)
	UI.corner(x, 10); UI.ring(x, 10)
	local function close() back:Destroy() end
	x.Activated:Connect(close)
	back.Activated:Connect(function() close() end)
	local body = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, ZIndex = 152 }, d)
	UI.list(body, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	build(body, close)
	for _, o in ipairs(d:GetDescendants()) do if o:IsA("GuiObject") then o.ZIndex = math.max(o.ZIndex, 152) end end
	local prevSel = GuiService.SelectedObject
	if UIS.GamepadEnabled then GuiService.SelectedObject = x end
	back.Destroying:Connect(function() if prevSel and prevSel.Parent then pcall(function() GuiService.SelectedObject = prevSel end) end end)
	return back, close
end

----------------------------------------------------------------- the menu: the website's hero and "Fun things" section
local Art = UI.Art
local function myLookEarly() local ok, d = pcall(function() return HttpService:JSONDecode(player:GetAttribute("JohnLook") or "") end) return Look.sanitize(ok and d or nil) end
local menu = UI.new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = UI.BG, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollBarImageColor3 = UI.LINE2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Selectable = false }, gui)
UI.list(menu, Enum.FillDirection.Vertical, 0, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
-- on a TV everything on the menu is drawn bigger: the menu is laid out smaller and scaled back up to fill the screen
local MK = UI.k
if MK ~= 1 then menu.Size = UDim2.fromScale(1 / MK, 1 / MK); UI.new("UIScale", { Scale = MK }, menu) end
-- hero
local hero = UI.new("Frame", { BackgroundColor3 = UI.RED, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 330), LayoutOrder = 1 }, menu)
local heroIn = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, 0), Size = UDim2.new(1, -48, 1, 0) }, hero)
UI.new("UISizeConstraint", { MaxSize = Vector2.new(1160, 400) }, heroIn)
local wordBig = UI.label(heroIn, "Big", 96, { FontFace = UI.H, TextColor3 = UI.WHITE, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, 46), Size = UDim2.fromOffset(200, 110), TextWrapped = false })
local johnBox = UI.new("Frame", { BackgroundColor3 = UI.HI, BorderSizePixel = 0, Position = UDim2.fromOffset(212, 52), Size = UDim2.fromOffset(300, 112), Rotation = -2 }, heroIn)
UI.label(johnBox, "John", 96, { FontFace = UI.H, TextColor3 = UI.INK, Size = UDim2.fromScale(1, 1), TextWrapped = false })
UI.label(heroIn, "Big John's games, in Roblox. Pick one below. Your John comes with you into every game.", 22, { FontFace = UI.T, TextColor3 = UI.WHITE, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(0, 182), Size = UDim2.new(.52, 0, 0, 70) })
local heroBtns = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 262), Size = UDim2.new(.6, 0, 0, 48) }, heroIn)
UI.list(heroBtns, Enum.FillDirection.Horizontal, 12, Enum.HorizontalAlignment.Left)
local circle = UI.new("Frame", { AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -20, .5, 0), Size = UDim2.fromOffset(280, 280), BackgroundColor3 = UI.WHITE }, heroIn)
UI.corner(circle, 140)
local heroHead
local function drawHeroHead() if heroHead then heroHead:Destroy() end heroHead = Art.icon(circle, myLookEarly(), 170, { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5) }) end
drawHeroHead(); player:GetAttributeChangedSignal("JohnLook"):Connect(drawHeroHead)
local bubble = UI.label(heroIn, "Go on then. Pick a game.", 17, { BackgroundColor3 = UI.WHITE, BackgroundTransparency = 0, TextColor3 = UI.INK, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -250, 0, 20), Size = UDim2.fromOffset(240, 60) })
UI.corner(bubble, 16); UI.pad(bubble, 10, 16)
local function fitHero()
	local w = heroIn.AbsoluteSize.X / MK
	circle.Visible = w > 760; bubble.Visible = w > 760
	heroBtns.Size = UDim2.new(w > 760 and .6 or 1, 0, 0, 48) -- the hero buttons get the whole width on small screens
end
heroIn:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitHero); task.defer(fitHero)
-- "Fun things"
local sec = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -48, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 }, menu)
UI.new("UISizeConstraint", { MaxSize = Vector2.new(1160, 100000) }, sec)
UI.new("UIPadding", { PaddingTop = UDim.new(0, 44), PaddingBottom = UDim.new(0, 56) }, sec)
UI.list(sec, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
UI.h(sec, "Fun things", 48, { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 60) })
UI.text(sec, "Take a break without leaving Big John.", 17, { LayoutOrder = 2 })
local grid = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3 }, sec)
UI.new("UIPadding", { PaddingTop = UDim.new(0, 18) }, grid)
local layout = UI.new("UIGridLayout", { CellPadding = UDim2.fromOffset(14, 14), CellSize = UDim2.new(.2, -12, 0, 196), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Left }, grid)
local function fitGrid()
	local w = grid.AbsoluteSize.X / MK
	local cols = math.max(1, math.floor((w + 14) / (210 + 14)))
	layout.CellSize = UDim2.new(1 / cols, -14 * (cols - 1) / cols, 0, w < 500 and 170 or 196)
end
grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitGrid); task.defer(fitGrid)

local tiles = {}
local openGame
local cardHeads = {}
for i, g in ipairs(GAMES) do
	local t = UI.new("TextButton", { Text = "", LayoutOrder = i, BackgroundColor3 = UI.PANEL, AutoButtonColor = false, Selectable = true }, grid)
	UI.corner(t, 18); local st = UI.stroke(t, g.id == "Avatar" and UI.RED or UI.LINE, 2)
	UI.ring(t, 18); UI.pad(t, 18)
	t.MouseEnter:Connect(function() st.Color = UI.RED end); t.MouseLeave:Connect(function() if g.id ~= "Avatar" then st.Color = UI.LINE end end)
	t.SelectionGained:Connect(function() st.Color = UI.RED end); t.SelectionLost:Connect(function() if g.id ~= "Avatar" then st.Color = UI.LINE end end)
	if g.head then
		local h = Art.icon(t, g.id == "Avatar" and myLookEarly() or { c = "#c8102e" }, 38, { Position = UDim2.fromOffset(0, 2) })
		if g.head == "dark" then for _, im in ipairs(h:GetDescendants()) do if im:IsA("ImageLabel") then im.ImageColor3 = Color3.fromRGB(128, 128, 128) end end end
		if g.id == "Avatar" then cardHeads.avatar = h end
	else
		UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.id(Art.ICON[g.icon]), ImageColor3 = UI.RED, Size = UDim2.fromOffset(38, 38), Position = UDim2.fromOffset(-2, 0) }, t)
	end
	if g.online then
		local tag = UI.label(t, "  ONLINE", 11, { FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Heavy), TextColor3 = UI.WHITE, BackgroundTransparency = 0, BackgroundColor3 = UI.ONLINE, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 6, 0, -6), Size = UDim2.fromOffset(74, 22) })
		UI.corner(tag, 11)
		local dot = UI.new("Frame", { BackgroundColor3 = Color3.fromRGB(182, 255, 207), Size = UDim2.fromOffset(7, 7), Position = UDim2.fromOffset(9, 7.5) }, tag); UI.corner(dot, 4)
	end
	UI.label(t, g.name, 19, { FontFace = UI.TB, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 0, 26), TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
	UI.label(t, g.desc, 14, { FontFace = UI.T, TextColor3 = UI.MUT, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(0, 80), Size = UDim2.new(1, 0, 1, -80), LineHeight = 1.15 })
	t.Activated:Connect(function() openGame(g) end)
	tiles[i] = t
end
for _, d in ipairs({ { "Your John", GAMES[1] }, { "Random game", "random" } }) do
	local b = UI.button(heroBtns, d[1], { BackgroundColor3 = d[2] == "random" and UI.RED or UI.WHITE, TextColor3 = d[2] == "random" and UI.WHITE or UI.REDD, TextSize = 17, Size = UDim2.fromOffset(d[2] == "random" and 170 or 140, 48) })
	b.Border.Color = UI.WHITE
	b.Activated:Connect(function() if d[2] == "random" then openGame(GAMES[math.random(2, #GAMES)]) else openGame(d[2]) end end)
end
-- sound: the website's sounds, rebuilt from one uploaded file (see Snd)
local Snd = require(BJ:WaitForChild("Snd"))
Snd.on = LS.get("bj_3d_sound", true) ~= false
Snd.setAsset(Snd.ID)
do
	local sb = UI.button(heroBtns, Snd.on and "Sound on" or "Sound off", { BackgroundColor3 = UI.WHITE, TextColor3 = UI.REDD, TextSize = 17, Size = UDim2.fromOffset(130, 48) })
	sb.Border.Color = UI.WHITE
	sb.Activated:Connect(function()
		Snd.on = not Snd.on; LS.set("bj_3d_sound", Snd.on); sb.Text = Snd.on and "Sound on" or "Sound off"
		if not Snd.on then Snd.stopAll() else Snd.tone(523, 523, .1, "triangle", .07); Snd.tone(784, 784, .15, "triangle", .07, .1) end
	end)
end
player:GetAttributeChangedSignal("JohnLook"):Connect(function()
	if cardHeads.avatar then local p = cardHeads.avatar.Parent; cardHeads.avatar:Destroy(); cardHeads.avatar = Art.icon(p, myLookEarly(), 38, { Position = UDim2.fromOffset(0, 2) }) end
end)

-- a mouse-style pointer on controllers for menus, cards, dialogs and the board games
local PC = require(BJ:WaitForChild("PadCursor"))
local POINTER = { Chess = true, Connect4 = true, Battleships = true, Wordle = true, Avatar = true }
PC.want = function()
	if menu.Visible or gui:FindFirstChild("Dialog") or W.cardCount() > 0 then return true end
	return current ~= nil and POINTER[current.id] == true
end
local function selectFirst() if usingPad() or UIS.GamepadEnabled and not UIS.TouchEnabled and not UIS.KeyboardEnabled then GuiService.SelectedObject = tiles[1] end end

----------------------------------------------------------------- back button and running games
local header, headerPill = nil, nil
local padHint = nil
local function back()
	if current then
		if current.stop then pcall(current.stop) end
		if current.root then current.root:Destroy() end
		if current.zone then Remotes.GoZone:FireServer("Menu") end
		current = nil
	end
	CAS:UnbindAction("BJBack")
	if header then header:Destroy(); header = nil end
	menu.Visible = true; moveWS, moveJP = 16, 50; setControls(false)
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom; cam.FieldOfView = 70
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid"); if h then cam.CameraSubject = h end
	player.CameraMode = Enum.CameraMode.Classic; player.CameraMinZoomDistance = .5; player.CameraMaxZoomDistance = 128
	UIS.MouseBehavior = Enum.MouseBehavior.Default; UIS.MouseIconEnabled = true
	selectFirst()
end
-- every game gets the website's top bar; "← Big John" (or Ⓑ on a controller) goes back to the menu
local function bindBack(g, transparent)
	if header then header:Destroy() end
	header, headerPill = UI.header(gui, g.title or g.name, g.hi and myLookEarly() or nil, function() back() end, { BackgroundColor3 = g.hb or UI.RED, ZIndex = 45 })
	if transparent then header.BackgroundTransparency = .15 end
	for _, d in ipairs(header:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = math.max(d.ZIndex, 45) + 1 end end
	-- controller B: a tap pauses (like Esc), holding it for half a second goes back to the menu
	local downAt, tok = nil, 0
	CAS:BindActionAtPriority("BJBack", function(_, state)
		if state == Enum.UserInputState.Begin then
			downAt = os.clock(); tok += 1; local my = tok
			task.delay(.55, function() if downAt and tok == my then downAt = nil; back() end end)
		elseif state == Enum.UserInputState.End and downAt then
			downAt = nil; tok += 1
			if GuiService.SelectedObject and GuiService.SelectedObject:FindFirstAncestor("Dialog") then return Enum.ContextActionResult.Pass end
			W.fire("escape"); toast("Hold B to leave the game", 1.2)
		end
		return Enum.ContextActionResult.Sink
	end, false, 3000, Enum.KeyCode.ButtonB)
end
local function myLook() local ok, d = pcall(function() return HttpService:JSONDecode(player:GetAttribute("JohnLook") or "") end) return Look.sanitize(ok and d or nil) end
local ctx = { UI = UI, toast = toast, back = back, gui = gui, usingPad = usingPad, look = myLook, top = 54, LS = LS, dialog = dialog,
	online = function() return require(BJ:WaitForChild("Online")) end,
	-- the website's square header buttons (? , stats, settings) next to "← Big John"
	headerButton = function(text, fn, image)
		if not header then return end
		local inner = header:FindFirstChildOfClass("Frame")
		local n = inner:GetAttribute("nb") or 0; inner:SetAttribute("nb", n + 1)
		local b = UI.new("TextButton", { Text = image and "" or text, FontFace = UI.B, TextSize = 17, TextColor3 = UI.WHITE, BackgroundColor3 = UI.WHITE, BackgroundTransparency = .86, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -136 - n * 46, .5, 0), Size = UDim2.fromOffset(40, 40), ZIndex = 47, Selectable = true }, inner)
		UI.corner(b, 10); UI.ring(b, 10)
		if image then UI.new("ImageLabel", { BackgroundTransparency = 1, Image = image, Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), ZIndex = 48 }, b) end
		b.Activated:Connect(fn)
		return b
	end,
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
		local root = UI.new("Frame", { Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 1, -54), BackgroundColor3 = UI.BG, BorderSizePixel = 0 }, gui)
		current = { id = g.id, root = root }
		bindBack(g)
		local ok, stop = pcall(function() return require(mod)(root, ctx) end)
		if not ok then warn(stop); toast("That game crashed: " .. tostring(stop):sub(1, 80)); back(); return end
		current.stop = stop
	else
		local zones = workspace:FindFirstChild("Zones")
		if not (zones and zones:FindFirstChild(g.id)) then toast(g.name .. " is being built. Coming soon!"); return end
		menu.Visible = false; current = { id = g.id, zone = true }
		Remotes.GoZone:FireServer(g.id); setControls(true); bindBack(g, true)
		local mod = BJ:WaitForChild("Games"):FindFirstChild(g.id)
		if mod then
			local ok, ret = pcall(function() return require(mod)(gui, ctx) end)
			if not ok then warn(ret); toast("That game crashed: " .. tostring(ret):sub(1, 80)); back(); return end
			if type(ret) == "table" then current.stop = ret.stop; current.onSpawn = ret.onSpawn else current.stop = ret end
		end
	end
end

----------------------------------------------------------------- Your John (the website's avatar page)
local COLOUR_NAMES = { ["#c8102e"] = "Big John red", ["#e0569b"] = "Pink", ["#f26b1d"] = "Orange", ["#e8b31a"] = "Yellow", ["#7cc63a"] = "Lime", ["#2f9d55"] = "Green", ["#1fa8a0"] = "Teal", ["#2f6fd6"] = "Blue", ["#7b3fd1"] = "Purple", ["#8a5a34"] = "Brown", ["#8c8c96"] = "Grey", ["#2a2a30"] = "Black" }
function openAvatar(over)
	menu.Visible = false
	local d = over or myLook()
	local g = GAMES[1]
	local root = UI.new("ScrollingFrame", { Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 1, -54), BackgroundColor3 = UI.BG, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollBarImageColor3 = UI.LINE2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Selectable = false }, gui)
	current = { id = "Avatar", root = root }; bindBack(g)
	local wrap = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 16), Size = UDim2.new(1, -28, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, root)
	UI.new("UISizeConstraint", { MaxSize = Vector2.new(970, 100000) }, wrap)
	UI.new("UIPadding", { PaddingBottom = UDim.new(0, 40) }, wrap)
	-- left: the preview card
	local left = UI.new("Frame", { BackgroundColor3 = UI.CARD, Size = UDim2.new(0, 340, 0, 440) }, wrap)
	UI.corner(left, 18); UI.stroke(left, UI.LINE2, 2)
	UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 252, 250), UI.CARD) }, left)
	local bustHolder = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 40), Size = UDim2.fromOffset(276, 276) }, left)
	UI.label(left, player.DisplayName, 22, { FontFace = UI.H, Position = UDim2.fromOffset(0, 318), Size = UDim2.new(1, 0, 0, 30) })
	local descL = UI.label(left, "", 14, { FontFace = UI.T, TextColor3 = UI.MUT, Position = UDim2.fromOffset(0, 348), Size = UDim2.new(1, 0, 0, 20) })
	local lb = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 380), Size = UDim2.new(1, -32, 0, 44) }, left)
	UI.list(lb, Enum.FillDirection.Horizontal, 8)
	local surprise = UI.ghost(lb, "Surprise me", { Size = UDim2.fromOffset(140, 44), TextSize = 16 })
	local backB = UI.ghost(lb, "Back to Big John", { Size = UDim2.fromOffset(166, 44), TextSize = 16 })
	backB.Activated:Connect(function() back() end)
	-- right: panels
	local right = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(362, 0), Size = UDim2.new(1, -362, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, wrap)
	UI.list(right, Enum.FillDirection.Vertical, 16, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local function fit()
		local narrow = wrap.AbsoluteSize.X < 760
		left.Position = UDim2.fromOffset(narrow and (wrap.AbsoluteSize.X - 340) / 2 or 0, 0)
		right.Position = narrow and UDim2.fromOffset(0, 456) or UDim2.fromOffset(362, 0)
		right.Size = narrow and UDim2.new(1, 0, 0, 0) or UDim2.new(1, -362, 0, 0)
	end
	wrap:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit); task.defer(fit)
	local p1 = UI.panel(right, { LayoutOrder = 1 })
	UI.h(p1, "Username", 18, { Size = UDim2.new(1, 0, 0, 24) })
	UI.text(p1, "This is the name other players see in online games. In Roblox it's your Roblox display name: right now you're <b>" .. player.DisplayName .. "</b>.", 14)
	local p2 = UI.panel(right, { LayoutOrder = 2 })
	UI.h(p2, "Colour", 18, { Size = UDim2.new(1, 0, 0, 24) })
	local sw = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, p2)
	UI.new("UIGridLayout", { CellSize = UDim2.fromOffset(46, 46), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sw)
	local p3 = UI.panel(right, { LayoutOrder = 3 })
	UI.h(p3, "Hat", 18, { Size = UDim2.new(1, 0, 0, 24) })
	local hg = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, p3)
	local hgl = UI.new("UIGridLayout", { CellSize = UDim2.new(.2, -8, 0, 108), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, hg)
	local p4 = UI.panel(right, { LayoutOrder = 4 })
	UI.h(p4, "Suit", 18, { Size = UDim2.new(1, 0, 0, 24) })
	local sg = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, p4)
	local sgl = UI.new("UIGridLayout", { CellSize = UDim2.new(.2, -8, 0, 108), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, sg)
	local function fitCells() local cols = hg.AbsoluteSize.X < 420 and 3 or 5 hgl.CellSize = UDim2.new(1 / cols, -8, 0, 108); sgl.CellSize = hgl.CellSize end
	hg:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitCells); task.defer(fitCells)

	local sendAt = 0
	local function send() sendAt = os.clock(); local my = sendAt; task.delay(.35, function() if my == sendAt then Remotes.SetAvatar:FireServer(d) end end) end
	local swatches, hatCards, suitCards = {}, {}, {}
	local refresh
	local function card(parent, i, label, onPick)
		local b = UI.new("TextButton", { Text = "", LayoutOrder = i, BackgroundColor3 = UI.PANEL, AutoButtonColor = true, Selectable = true }, parent)
		UI.corner(b, 12); local st = UI.stroke(b, UI.LINE2, 2); UI.ring(b, 12)
		local pic = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 4), Size = UDim2.fromOffset(78, 78) }, b)
		UI.label(b, label, 13, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -6), Size = UDim2.new(1, 0, 0, 18) })
		b.Activated:Connect(onPick)
		return { b = b, st = st, pic = pic }
	end
	for i, hex in ipairs(Look.COLOURS) do
		local b = UI.new("TextButton", { Text = "", LayoutOrder = i, BackgroundColor3 = Look.hex(hex), AutoButtonColor = true, Selectable = true }, sw)
		UI.corner(b, 23); local st = UI.stroke(b, UI.WHITE, 3); UI.ring(b, 23)
		local outer = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.new(1, 6, 1, 6) }, b); UI.corner(outer, 26)
		local ost = UI.stroke(outer, UI.LINE2, 2)
		b.Activated:Connect(function() d.c = hex; refresh(); send() end)
		swatches[hex] = { st = st, ost = ost }
	end
	for i, h in ipairs(Look.HATS) do hatCards[h] = card(hg, i, Look.HAT_NAMES[h], function() d.h = h; refresh(); send() end) end
	for i, s in ipairs(Look.SUITS) do suitCards[s] = card(sg, i, Look.SUIT_NAMES[s], function() d.s = s; refresh(); send() end) end
	local big
	function refresh()
		if big then big:Destroy() end
		big = Art.bust(bustHolder, d, 276)
		descL.Text = (COLOUR_NAMES[d.c] or "Custom") .. " · " .. (Look.HAT_NAMES[d.h] or "No hat") .. " · " .. (Look.SUIT_NAMES[d.s] or "Just John")
		for hex, s in pairs(swatches) do local on = hex == d.c s.ost.Color = on and UI.INK or UI.LINE2; s.ost.Thickness = on and 3 or 2 end
		for h, c in pairs(hatCards) do c.st.Color = h == d.h and UI.RED or UI.LINE2; c.st.Thickness = h == d.h and 3 or 2; c.pic:ClearAllChildren(); Art.bust(c.pic, { c = d.c, h = h, s = "none" }, 78) end
		for s, c in pairs(suitCards) do c.st.Color = s == d.s and UI.RED or UI.LINE2; c.st.Thickness = s == d.s and 3 or 2; c.pic:ClearAllChildren(); Art.bust(c.pic, { c = d.c, h = d.h, s = s }, 78) end
	end
	refresh()
	surprise.Activated:Connect(function()
		d = { c = Look.COLOURS[math.random(#Look.COLOURS)], h = Look.HATS[math.random(#Look.HATS)], s = Look.SUITS[math.random(#Look.SUITS)] }
		refresh(); send()
	end)
	ctx.select(surprise)
	current.stop = function() end
end

----------------------------------------------------------------- online challenges (the website's pop-up at the bottom)
local Online = require(BJ:WaitForChild("Online"))
local KIND_GAME = { chess = "Chess", c4 = "Connect4", bs = "Battleships", kart = "JohnKart" }
Online.openGame = function(kind)
	local id = KIND_GAME[kind]
	if current and current.id == id then return end
	if current then back() end
	for _, g in ipairs(GAMES) do if g.id == id then openGame(g) end end
end
local pop
Online.onChallenged = function(m)
	if pop then pop:Destroy() end
	pop = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -22), Size = UDim2.fromOffset(420, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = UI.WHITE, ZIndex = 180 }, gui)
	UI.corner(pop, 18); UI.stroke(pop, UI.RED, 3); UI.pad(pop, 16)
	Art.icon(pop, { c = "#c8102e" }, 46, { ZIndex = 181 })
	local t = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(58, 0), Size = UDim2.new(1, -58, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 181 }, pop)
	UI.list(t, Enum.FillDirection.Vertical, 10, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	UI.text(t, ("<b><font size=\"16\">%s</font></b> challenges you to %s."):format(m.name, Online.KINDNAME[m.kind] or "a game"), 15, { TextColor3 = UI.INK, ZIndex = 182 })
	local r = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 42), ZIndex = 181 }, t)
	UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalFlex = Enum.UIFlexAlignment.Fill }, r)
	local n = UI.ghost(r, "Decline", { Size = UDim2.new(0, 10, 1, 0), ZIndex = 182 })
	local y = UI.button(r, "Accept", { Size = UDim2.new(0, 10, 1, 0), ZIndex = 182 })
	local bar = UI.new("Frame", { BackgroundColor3 = Color3.fromRGB(241, 230, 225), Size = UDim2.new(1, 0, 0, 4), ZIndex = 181 }, t); UI.corner(bar, 2)
	local fill = UI.new("Frame", { BackgroundColor3 = UI.RED, Size = UDim2.fromScale(1, 1), ZIndex = 182 }, bar); UI.corner(fill, 2)
	UI.tween(fill, 30, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
	local me = pop
	local function close() if pop == me then pop:Destroy(); pop = nil end end
	n.Activated:Connect(function() Online.answer(m.from, false); close() end)
	y.Activated:Connect(function() Online.answer(m.from, true); close() end)
	task.delay(30, function() if pop == me then Online.answer(m.from, false); close() end end)
	if UIS.GamepadEnabled then GuiService.SelectedObject = y end
end
Online.onChalCancel = function(m) if pop then pop:Destroy(); pop = nil end toast(m.name .. " cancelled the challenge.", 3) end

----------------------------------------------------------------- start
local spot = workspace:WaitForChild("MenuSpot", 5)
UIS.LastInputTypeChanged:Connect(function() if menu.Visible and usingPad() and not GuiService.SelectedObject then GuiService.SelectedObject = tiles[1] end end)
selectFirst()
