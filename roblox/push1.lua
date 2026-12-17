local function put(parent, name, class, src) local s = parent:FindFirstChild(name) if s and s.ClassName ~= class then s:Destroy() s = nil end if not s then s = Instance.new(class) s.Name = name s.Parent = parent end s.Source = src print(name, #src) end
local RS = game:GetService("ReplicatedStorage"); local BJ = RS.BJ
put(BJ, "UI", "ModuleScript", [==[-- Shared look for every Big John screen: colours, fonts, buttons that work with mouse, touch and controller.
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
]==])
put(BJ, "JohnLook", "ModuleScript", [==[-- Turns a Roblox character into a John: square head with a face, one colour, a hat and a suit.
local L = {}
L.COLOURS = { "#c8102e", "#e0569b", "#ff8a2a", "#f5c518", "#7ac943", "#2bb24c", "#1fa8a0", "#2f6fd6", "#7b3fd1", "#8a5a34", "#8c8c96", "#222222" }
L.HATS = { "none", "tophat", "crown", "cap", "cowboy", "party", "chef", "bow", "beanie", "halo" }
L.HAT_NAMES = { none = "No hat", tophat = "Top hat", crown = "Crown", cap = "Cap", cowboy = "Cowboy", party = "Party", chef = "Chef", bow = "Bow", beanie = "Beanie", halo = "Halo" }
L.SUITS = { "none", "suit", "tux", "hoodie", "tracksuit", "football" }
L.SUIT_NAMES = { none = "Just John", suit = "Suit", tux = "Tux", hoodie = "Hoodie", tracksuit = "Tracksuit", football = "Football kit" }
L.DEFAULT = { c = "#c8102e", h = "none", s = "none" }

function L.hex(h)
	h = tostring(h or ""):gsub("#", "")
	if not h:match("^%x%x%x%x%x%x$") then h = "c8102e" end
	return Color3.fromRGB(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
end
local function has(list, v) for _, x in ipairs(list) do if x == v then return true end end return false end
function L.sanitize(d)
	d = type(d) == "table" and d or {}
	local c = tostring(d.c or L.DEFAULT.c)
	if not c:match("^#%x%x%x%x%x%x$") then c = L.DEFAULT.c end
	return { c = c:lower(), h = has(L.HATS, d.h) and d.h or "none", s = has(L.SUITS, d.s) and d.s or "none" }
end

local function part(props)
	local p = Instance.new("Part")
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Massless = true; p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Material = Enum.Material.SmoothPlastic
	for k, v in pairs(props) do p[k] = v end
	return p
end
local function weld(a, b, c0)
	local w = Instance.new("Weld"); w.Part0 = a; w.Part1 = b; w.C0 = c0; w.Parent = b
end
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- Roblox cylinders lie along X; this stands them up

-- the face: two square eyes and a wide smile, like the website's Big John
function L.face(parent, mood)
	local sg = Instance.new("SurfaceGui"); sg.Name = "Face"; sg.Face = Enum.NormalId.Front; sg.CanvasSize = Vector2.new(200, 180); sg.LightInfluence = 1; sg.Parent = parent
	local function f(x, y, w, h) local fr = Instance.new("Frame"); fr.BorderSizePixel = 0; fr.BackgroundColor3 = Color3.fromRGB(17, 17, 17); fr.Position = UDim2.fromOffset(x, y); fr.Size = UDim2.fromOffset(w, h); fr.Parent = sg return fr end
	f(50, 48, 28, 36); f(122, 48, 28, 36)
	if mood == "scream" then f(70, 104, 60, 50) else f(58, 118, 84, 14); f(46, 104, 14, 22); f(140, 104, 14, 22) end
	return sg
end

local function hat(kind, H, folder, s)
	local top = H.Size.Y / 2
	local function add(props, cf) local p = part(props); p.Parent = folder; weld(H, p, CFrame.new(0, top, 0) * cf) return p end
	if kind == "tophat" then
		add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(.12, 2.5, 2.5) * s, Color = Color3.fromRGB(20, 20, 24) }, CFrame.new(0, .06 * s, 0) * UPRIGHT)
		add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.5, 1.55, 1.55) * s, Color = Color3.fromRGB(20, 20, 24) }, CFrame.new(0, .8 * s, 0) * UPRIGHT)
		add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(.25, 1.58, 1.58) * s, Color = Color3.fromRGB(200, 16, 46) }, CFrame.new(0, .25 * s, 0) * UPRIGHT)
	elseif kind == "crown" then
		local gold = Color3.fromRGB(255, 204, 51)
		add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(.5, 1.9, 1.9) * s, Color = gold, Material = Enum.Material.Metal }, CFrame.new(0, .25 * s, 0) * UPRIGHT)
		for i = 0, 4 do local a = i / 5 * math.pi * 2
			add({ Size = Vector3.new(.3, .5, .3) * s, Color = gold, Material = Enum.Material.Metal }, CFrame.new(math.sin(a) * .8 * s, .7 * s, math.cos(a) * .8 * s) * CFrame.Angles(0, a, math.rad(45)))
		end
		add({ Shape = Enum.PartType.Ball, Size = Vector3.new(.3, .3, .3) * s, Color = Color3.fromRGB(255, 40, 80), Material = Enum.Material.Neon }, CFrame.new(0, .3 * s, -.93 * s))
	elseif kind == "cap" then
		local c = Color3.fromRGB(47, 111, 214)
		add({ Shape = Enum.PartType.Ball, Size = Vector3.new(2.05, 1.1, 1.95) * s, Color = c }, CFrame.new(0, 0, 0))
		add({ Size = Vector3.new(1.6, .1, 1.1) * s, Color = c }, CFrame.new(0, .02 * s, -1.25 * s))
	elseif kind == "cowboy" then
		local b = Color3.fromRGB(138, 90, 52)
		add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(.12, 3.3, 3.3) * s, Color = b }, CFrame.new(0, .06 * s, 0) * UPRIGHT)
		add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.1, 1.7, 1.7) * s, Color = b }, CFrame.new(0, .55 * s, 0) * UPRIGHT)
		add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(.2, 1.72, 1.72) * s, Color = Color3.fromRGB(40, 25, 15) }, CFrame.new(0, .2 * s, 0) * UPRIGHT)
	elseif kind == "party" then
		local cols = { Color3.fromRGB(255, 61, 127), Color3.fromRGB(61, 209, 255), Color3.fromRGB(255, 210, 63), Color3.fromRGB(124, 255, 107) }
		for i = 0, 3 do local w = (1.3 - i * .3) * s
			add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(.4 * s, w, w), Color = cols[i + 1] }, CFrame.new(0, (.2 + i * .38) * s, 0) * UPRIGHT)
		end
		add({ Shape = Enum.PartType.Ball, Size = Vector3.new(.35, .35, .35) * s, Color = Color3.new(1, 1, 1) }, CFrame.new(0, 1.75 * s, 0))
	elseif kind == "chef" then
		add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.0, 1.75, 1.75) * s, Color = Color3.new(1, 1, 1) }, CFrame.new(0, .5 * s, 0) * UPRIGHT)
		add({ Shape = Enum.PartType.Ball, Size = Vector3.new(2.1, 1.2, 2.1) * s, Color = Color3.new(1, 1, 1) }, CFrame.new(0, 1.15 * s, 0))
	elseif kind == "bow" then
		local p = Color3.fromRGB(255, 61, 127)
		add({ Shape = Enum.PartType.Ball, Size = Vector3.new(.8, .6, .4) * s, Color = p }, CFrame.new(-.4 * s, .15 * s, -.3 * s) * CFrame.Angles(0, 0, .4))
		add({ Shape = Enum.PartType.Ball, Size = Vector3.new(.8, .6, .4) * s, Color = p }, CFrame.new(.4 * s, .15 * s, -.3 * s) * CFrame.Angles(0, 0, -.4))
		add({ Size = Vector3.new(.25, .25, .3) * s, Color = p }, CFrame.new(0, .15 * s, -.3 * s))
	elseif kind == "beanie" then
		local c = Color3.fromRGB(31, 168, 160)
		add({ Shape = Enum.PartType.Ball, Size = Vector3.new(2.15, 1.3, 2.05) * s, Color = c, Material = Enum.Material.Fabric }, CFrame.new(0, -.05 * s, 0))
		add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(.35, 2.18, 2.18) * s, Color = c:Lerp(Color3.new(0, 0, 0), .2), Material = Enum.Material.Fabric }, CFrame.new(0, -.15 * s, 0) * UPRIGHT)
		add({ Shape = Enum.PartType.Ball, Size = Vector3.new(.55, .55, .55) * s, Color = Color3.new(1, 1, 1), Material = Enum.Material.Fabric }, CFrame.new(0, .7 * s, 0))
	elseif kind == "halo" then
		for i = 0, 11 do local a = i / 12 * math.pi * 2
			add({ Shape = Enum.PartType.Ball, Size = Vector3.new(.28, .28, .28) * s, Color = Color3.fromRGB(255, 225, 74), Material = Enum.Material.Neon }, CFrame.new(math.sin(a) * .75 * s, .7 * s, math.cos(a) * .75 * s))
		end
	end
end

local function suit(kind, char, folder, col)
	local up = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not up or kind == "none" then return end
	local function paint(c, armsToo)
		for _, n in ipairs({ "UpperTorso", "LowerTorso", "Torso" }) do local p = char:FindFirstChild(n) if p then p.Color = c end end
		if armsToo then for _, n in ipairs({ "LeftUpperArm", "LeftLowerArm", "RightUpperArm", "RightLowerArm", "Left Arm", "Right Arm", "LeftArm", "RightArm" }) do local p = char:FindFirstChild(n) if p then p.Color = c end end end
	end
	local z = -up.Size.Z / 2 - .03
	local function front(props, cf) local p = part(props); p.Parent = folder; weld(up, p, cf) return p end
	if kind == "suit" or kind == "tux" then
		local cloth = kind == "suit" and Color3.fromRGB(43, 47, 58) or Color3.fromRGB(15, 15, 18)
		paint(cloth, true)
		front({ Size = Vector3.new(.55, up.Size.Y * .9, .05), Color = Color3.new(1, 1, 1) }, CFrame.new(0, .05, z))
		if kind == "suit" then front({ Size = Vector3.new(.2, up.Size.Y * .7, .06), Color = Color3.fromRGB(200, 16, 46) }, CFrame.new(0, -.05, z - .02))
		else front({ Size = Vector3.new(.45, .18, .08), Color = Color3.fromRGB(15, 15, 18) }, CFrame.new(0, up.Size.Y * .38, z - .03)) end
	elseif kind == "hoodie" then
		local c = col:Lerp(Color3.new(0, 0, 0), .3); paint(c, true)
		front({ Size = Vector3.new(up.Size.X * .6, up.Size.Y * .3, .05), Color = c:Lerp(Color3.new(0, 0, 0), .2) }, CFrame.new(0, -up.Size.Y * .25, z))
		front({ Size = Vector3.new(up.Size.X * .9, .5, .45), Color = c }, CFrame.new(0, up.Size.Y / 2 + .05, up.Size.Z / 2 + .1))
	elseif kind == "tracksuit" then
		local c = Color3.fromRGB(31, 42, 107); paint(c, true)
		for _, x in ipairs({ -1, 1 }) do front({ Size = Vector3.new(.12, up.Size.Y, .05), Color = Color3.new(1, 1, 1) }, CFrame.new(x * up.Size.X * .42, 0, z)) end
	elseif kind == "football" then
		paint(Color3.new(1, 1, 1), true)
		front({ Size = Vector3.new(up.Size.X + .02, .3, up.Size.Z + .02), Color = Color3.fromRGB(200, 16, 46) }, CFrame.new(0, up.Size.Y * .15, 0))
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Back; sg.CanvasSize = Vector2.new(100, 100); sg.Parent = up
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Text = "9"; t.Font = Enum.Font.GothamBlack; t.TextScaled = true; t.TextColor3 = Color3.fromRGB(200, 16, 46); t.Parent = sg; sg.Name = "JohnNumber"
	end
end

function L.apply(char, d)
	d = L.sanitize(d)
	local col = L.hex(d.c); local dark = col:Lerp(Color3.new(0, 0, 0), .4)
	for _, o in ipairs(char:GetChildren()) do
		if o:IsA("Accessory") or o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") or o:IsA("BodyColors") or o.Name == "JohnBits" then o:Destroy() end
	end
	local up = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if up then local n = up:FindFirstChild("JohnNumber") if n then n:Destroy() end end
	local head = char:FindFirstChild("Head"); if not head then return end
	for _, o in ipairs(head:GetChildren()) do if o:IsA("Decal") then o.Transparency = 1 end end
	head.Transparency = 1
	local folder = Instance.new("Folder"); folder.Name = "JohnBits"; folder.Parent = char
	local s = head.Size.Y / 1.2
	local H = part({ Name = "JohnHead", Size = Vector3.new(2, 1.8, 1.9) * s, Color = col })
	H.Parent = folder; weld(head, H, CFrame.new(0, .28 * s, 0))
	L.face(H)
	for _, p in ipairs(char:GetChildren()) do
		if p:IsA("BasePart") and p ~= head and p.Name ~= "HumanoidRootPart" then
			p.Color = (p.Name:find("Leg") or p.Name:find("Foot")) and dark or col
		end
	end
	suit(d.s, char, folder, col)
	if d.h ~= "none" then hat(d.h, H, folder, s) end
end

-- a stand-alone John model (no Humanoid) for previews and statues
function L.model(d, scale)
	d = L.sanitize(d); scale = scale or 1
	local m = Instance.new("Model"); m.Name = "John"
	local col = L.hex(d.c); local dark = col:Lerp(Color3.new(0, 0, 0), .4)
	local function p(name, size, cf, c) local x = part({ Name = name, Size = size * scale, Color = c, Anchored = true, CFrame = cf }); x.Parent = m return x end
	local torso = p("UpperTorso", Vector3.new(2, 1.6, 1), CFrame.new(0, 3.2 * scale, 0), col)
	p("LowerTorso", Vector3.new(2, .4, 1), CFrame.new(0, 2.2 * scale, 0), col)
	p("LeftArm", Vector3.new(1, 2, 1), CFrame.new(-1.5 * scale, 3 * scale, 0), col)
	p("RightArm", Vector3.new(1, 2, 1), CFrame.new(1.5 * scale, 3 * scale, 0), col)
	p("LeftLeg", Vector3.new(1, 2, 1), CFrame.new(-.5 * scale, 1 * scale, 0), dark)
	p("RightLeg", Vector3.new(1, 2, 1), CFrame.new(.5 * scale, 1 * scale, 0), dark)
	local head = p("Head", Vector3.new(1.2, 1.2, 1.2), CFrame.new(0, 4.6 * scale, 0), col); head.Transparency = 1
	m.PrimaryPart = torso
	-- reuse the character code by temporarily welding instead of anchoring
	for _, x in ipairs(m:GetChildren()) do x.Anchored = false end
	torso.Anchored = true
	for _, x in ipairs(m:GetChildren()) do if x ~= torso then weld(torso, x, torso.CFrame:ToObjectSpace(x.CFrame)) end end
	L.apply(m, d)
	-- work out where every welded piece sits, then pin everything (viewports and statues have no physics)
	local done = { [torso] = true }
	for _ = 1, 6 do
		for _, w in ipairs(m:GetDescendants()) do
			if w:IsA("Weld") and done[w.Part0] and not done[w.Part1] then w.Part1.CFrame = w.Part0.CFrame * w.C0 * w.C1:Inverse(); done[w.Part1] = true end
		end
	end
	for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") then x.Anchored = true end end
	return m
end
return L
]==])
put(game:GetService("ServerScriptService"), "JohnServer", "Script", [==[-- Big John's Games: saves each player's John, turns their character into it, and moves them between game zones.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local DSS = game:GetService("DataStoreService")
local BJ = RS:WaitForChild("BJ")
local Look = require(BJ.JohnLook)
local Remotes = BJ.Remotes

local store = nil
pcall(function() store = DSS:GetDataStore("BigJohnAvatar_v1") end)
local looks, saveAt = {}, {}

local function load(p)
	local d = nil
	if store then
		local ok, res = pcall(function() return store:GetAsync("u" .. p.UserId) end)
		if ok then d = res end
	end
	looks[p] = Look.sanitize(d or Look.DEFAULT)
	p:SetAttribute("JohnLook", game:GetService("HttpService"):JSONEncode(looks[p]))
end
local function save(p)
	if not store or not looks[p] then return end
	local d = looks[p]
	pcall(function() store:SetAsync("u" .. p.UserId, d) end)
end
local function dress(p)
	local ch = p.Character
	if ch and looks[p] then Look.apply(ch, looks[p]) end
end

Players.PlayerAdded:Connect(function(p)
	load(p)
	p.CharacterAppearanceLoaded:Connect(function() task.wait(.1); dress(p) end)
	if p.Character then dress(p) end
end)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(function() load(p); dress(p) end) end
Players.PlayerRemoving:Connect(function(p) save(p); looks[p] = nil end)
game:BindToClose(function() for _, p in ipairs(Players:GetPlayers()) do save(p) end end)

Remotes.SetAvatar.OnServerEvent:Connect(function(p, d)
	if (saveAt[p] or 0) > os.clock() - .2 then return end -- no spamming
	saveAt[p] = os.clock()
	looks[p] = Look.sanitize(d)
	p:SetAttribute("JohnLook", game:GetService("HttpService"):JSONEncode(looks[p]))
	dress(p)
	task.delay(4, function() if saveAt[p] and os.clock() - saveAt[p] >= 3.9 then save(p) end end)
end)

-- game zones: each 3D game has a folder in Workspace.Zones with a part called Spawn
Remotes.GoZone.OnServerEvent:Connect(function(p, zone)
	local ch = p.Character; if not ch or typeof(zone) ~= "string" then return end
	local zones = workspace:FindFirstChild("Zones")
	local z = zones and zones:FindFirstChild(zone)
	local spawn = z and z:FindFirstChild("Spawn")
	if zone == "Menu" then spawn = workspace:FindFirstChild("MenuSpot") end
	if spawn and ch.PrimaryPart then
		ch:PivotTo(spawn.CFrame + Vector3.new(math.random(-3, 3), 4, math.random(-3, 3)))
		p:SetAttribute("Zone", zone)
	end
end)
]==])