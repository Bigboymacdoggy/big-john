-- The website's 3D engine, for Roblox. The website games don't use a physics engine: each one moves John with its
-- own little physics code and draws with three.js lights. This module lets the Roblox ports do exactly the same:
--  * W.lights  turns a three.js scene's background, fog, hemisphere light and sun into Roblox Lighting
--  * W.camera  a scripted camera with the website's field of view
--  * W.body    your own John, moved only by the game's website physics (Roblox physics switched off for him)
--  * W.puppet  extra Johns (Big John, the crew) posed by the game
--  * W.keys / W.stick / W.swipes  the website's controls on keyboard, controller and touch
--  * W.card    the website's 3D game cards (title, text, buttons over a dark gradient)
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local BJ = RS:WaitForChild("BJ")
local UI = require(BJ:WaitForChild("UI"))
local Look = require(BJ:WaitForChild("JohnLook"))
local Anim = require(BJ:WaitForChild("JohnAnim"))
local Tex = require(BJ:WaitForChild("Tex3D"))
local W = {}
W.K = 2.5 -- one website metre on John (scale 1) = 2.5 studs
W.HIP = 3.6625 -- John's HumanoidRootPart centre above his feet, in studs

function W.hex(n) return Color3.fromRGB(math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256) end
local function mul(c, k) return Color3.new(math.min(1, c.R * k), math.min(1, c.G * k), math.min(1, c.B * k)) end

----------------------------------------------------------------- lighting
-- find the Roblox time of day and latitude whose sun points the same way as the website's DirectionalLight
local sunCache = {}
local function aimSun(dir)
	local key = string.format("%.2f,%.2f,%.2f", dir.X, dir.Y, dir.Z)
	if sunCache[key] then return table.unpack(sunCache[key]) end
	local oldT, oldL = Lighting.ClockTime, Lighting.GeographicLatitude
	local bestT, bestL, bestD = 12, 0, -2
	for lat = -85, 85, 5 do
		Lighting.GeographicLatitude = lat
		for t = 6, 18, .25 do
			Lighting.ClockTime = t
			local d = Lighting:GetSunDirection():Dot(dir)
			if d > bestD then bestD, bestT, bestL = d, t, lat end
		end
	end
	Lighting.ClockTime, Lighting.GeographicLatitude = oldT, oldL
	sunCache[key] = { bestT, bestL }
	return bestT, bestL
end

-- o = { bg = 0x1a0c14, fog = { 0x1a0c14, near, far } (website units), S = studs per website unit,
--       hemi = { sky, ground, intensity }, sun = { colour, intensity, Vector3 position }, amb = { colour, intensity }, sky = "obby" }
function W.lights(j, o)
	local hidden = {}
	for _, x in ipairs(Lighting:GetChildren()) do
		if x:IsA("Sky") or x:IsA("Atmosphere") or x:IsA("Clouds") or x:IsA("PostEffect") then table.insert(hidden, { x, x.Parent }); x.Parent = nil end
	end
	local props = { GlobalShadows = false, EnvironmentDiffuseScale = 0, EnvironmentSpecularScale = 0, ExposureCompensation = 0, ShadowSoftness = 0 }
	-- three.js Lambert: hemisphere light blends sky colour (faces pointing up) and ground colour (faces pointing down)
	local amb = Color3.new(0, 0, 0); local out = Color3.new(0, 0, 0)
	if o.hemi then
		local sky, gr, i = W.hex(o.hemi[1]), W.hex(o.hemi[2]), o.hemi[3] or 1
		amb = mul(gr, i * .5); out = mul(sky, i * .5)
	end
	if o.amb then local c = mul(W.hex(o.amb[1]), (o.amb[2] or 1) * .5); amb = Color3.new(math.min(1, amb.R + c.R), math.min(1, amb.G + c.G), math.min(1, amb.B + c.B)) end
	props.Ambient = amb; props.OutdoorAmbient = out
	if o.sun then
		props.Brightness = (o.sun[2] or 1) * 1.1
		props.ColorShift_Top = W.hex(o.sun[1])
		local t, lat = aimSun((o.sun[3] or Vector3.new(0, 1, 0)).Unit)
		props.ClockTime = t; props.GeographicLatitude = lat
	else
		props.Brightness = 0; props.ClockTime = 12
	end
	props.ColorShift_Bottom = Color3.new(0, 0, 0)
	local S = o.S or 1
	if o.fog then props.FogColor = W.hex(o.fog[1]); props.FogStart = o.fog[2] * S; props.FogEnd = o.fog[3] * S
	elseif o.bg then props.FogColor = W.hex(o.bg); props.FogStart = 100000; props.FogEnd = 100000
	else props.FogStart = 100000; props.FogEnd = 100000 end
	local old = {}
	for k, v in pairs(props) do old[k] = Lighting[k]; Lighting[k] = v end
	local sk
	if o.sky then sk = Tex.sky(o.sky, Lighting)
	else local bg = o.bg or (o.fog and o.fog[1]); if bg then sk = Tex.solidSky(bg, Lighting) end end
	j:add(function()
		for k, v in pairs(old) do Lighting[k] = v end
		if sk then sk:Destroy() end
		for _, h in ipairs(hidden) do h[1].Parent = h[2] end
	end)
end

----------------------------------------------------------------- camera
function W.camera(j, fov)
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable; cam.FieldOfView = fov or 70
	local C = { cam = cam }
	function C.look(pos, at) cam.CFrame = CFrame.lookAt(pos, at) end
	function C.fov(f) cam.FieldOfView = f end
	j:add(function() cam.CameraType = Enum.CameraType.Custom; cam.FieldOfView = 70 end)
	return C
end

----------------------------------------------------------------- your John, moved by the website's physics
-- B.set(worldFeetPosition, yaw, velocity): yaw is the website's facing angle (0 = towards +z)
function W.body(j, opts)
	opts = opts or {}
	local B = { hidden = false }
	local saved = {}
	local function grab()
		local ch = player.Character; if not ch then return nil end
		local hrp = ch:FindFirstChild("HumanoidRootPart"); local hum = ch:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then return nil end
		if B.ch ~= ch then
			B.ch, B.hrp, B.hum = ch, hrp, hum
			hum.PlatformStand = true; hum.AutoRotate = false
			for _, p in ipairs(ch:GetDescendants()) do
				if p:IsA("BasePart") then saved[p] = saved[p] or { p.CanCollide, p.CanTouch }; p.CanCollide = false; p.CanTouch = false end
			end
			B.setHidden(B.hidden)
		end
		return hrp
	end
	function B.setHidden(on)
		B.hidden = on
		if not B.ch then return end
		for _, p in ipairs(B.ch:GetDescendants()) do
			if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier = on and 1 or 0 end
		end
	end
	function B.set(pos, yaw, vel)
		local hrp = grab(); if not hrp then return end
		hrp.CFrame = CFrame.new(pos + Vector3.new(0, W.HIP, 0)) * CFrame.Angles(0, (yaw or 0) + math.pi, 0)
		hrp.AssemblyLinearVelocity = vel or Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
	end
	-- pose the arms with the website's numbers (nil = let the walk animation do it)
	function B.arms(l, r)
		if not B.ch then return end
		B.ch:SetAttribute("ArmL", l); B.ch:SetAttribute("ArmR", r)
	end
	function B.lean(a) if B.ch then B.ch:SetAttribute("Lean", a) end end
	function B.face(mood) if B.ch and B.ch:FindFirstChild("Head") then B.ch:SetAttribute("JohnMood", mood); Look.face(B.ch.Head, mood, Look.sanitize(W.myLook()).c) end end
	grab()
	j:add(function()
		if B.ch then
			B.ch:SetAttribute("ArmL", nil); B.ch:SetAttribute("ArmR", nil); B.ch:SetAttribute("Lean", nil)
			if B.hidden then B.setHidden(false) end
		end
		for p, s in pairs(saved) do if p.Parent then p.CanCollide = s[1]; p.CanTouch = s[2] end end
		if B.hum and B.hum.Parent then B.hum.PlatformStand = false; B.hum.AutoRotate = true end
		if B.hrp and B.hrp.Parent then B.hrp.AssemblyLinearVelocity = Vector3.zero end
	end)
	return B
end

function W.myLook()
	local ok, d = pcall(function() return game:GetService("HttpService"):JSONDecode(player:GetAttribute("JohnLook") or "") end)
	return Look.sanitize(ok and d or nil)
end

----------------------------------------------------------------- other Johns
-- the website's crew (five-nights/models.js CREW)
W.CREW = {
	bj = { c = "#c8102e", h = "none", s = "none", scale = 1 },
	party = { c = "#e0569b", h = "bow", s = "none", scale = 1.14 },
	chef = { c = "#e8b31a", h = "chef", s = "none", scale = 1 },
	cowboy = { c = "#2f9d55", h = "cap", s = "none", scale = 1 },
}
-- a posable John. scale = the website's root scale. P.at(feetPos, yaw), P.arms(l, r), P.lean(a), P.face(mood)
function W.puppet(parent, look, scale)
	if type(look) == "string" then look = W.CREW[look] end
	look = look or W.myLook()
	local rig = BJ:FindFirstChild("JohnRig")
	local m = rig:Clone(); m.Name = "PuppetJohn"
	for _, x in ipairs(m:GetDescendants()) do
		if x:IsA("Script") or x:IsA("LocalScript") or x:IsA("Humanoid") then x:Destroy()
		elseif x:IsA("BasePart") then x.Anchored = false; x.CanCollide = false; x.CanQuery = false; x.CanTouch = false; x.Massless = true end
	end
	local hrp = m:FindFirstChild("HumanoidRootPart"); hrp.Anchored = true; m.PrimaryPart = hrp
	Look.apply(m, look)
	local s = (scale or 1) * (look.scale or 1)
	if s ~= 1 then m:ScaleTo(s) end
	m.Parent = parent
	local P = { model = m, scale = s, colour = Look.sanitize(look).c }
	function P.at(pos, yaw) hrp.CFrame = CFrame.new(pos + Vector3.new(0, W.HIP * s, 0)) * CFrame.Angles(0, (yaw or 0) + math.pi, 0) end
	function P.cf(cf) hrp.CFrame = cf * CFrame.new(0, W.HIP * s, 0) end
	function P.arms(l, r) Anim.arms(m, l or 0, r or 0) end
	function P.lean(a, bob) Anim.body(m, bob or 0, a or 0) end
	function P.face(mood) Look.face(m.Head, mood, P.colour) end
	function P.show(on) for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") or x:IsA("Decal") then x.LocalTransparencyModifier = on and 0 or 1 end end end
	function P.destroy() m:Destroy() end
	return P
end

----------------------------------------------------------------- building helpers (sizes in website units x S)
function W.builder(parent, O, S)
	local B = { O = O, S = S }
	function B.pos(x, y, z) return O + Vector3.new(x, y, z) * S end
	function B.box(x, y, z, w, h, d, col, props)
		local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Material = Enum.Material.SmoothPlastic
		p.Size = Vector3.new(math.max(.05, w * S), math.max(.05, h * S), math.max(.05, d * S)); p.CFrame = CFrame.new(B.pos(x, y, z))
		p.Color = type(col) == "number" and W.hex(col) or col or Color3.new(1, 1, 1)
		if props then for k, v in pairs(props) do p[k] = v end end
		if not (props and props.Parent) then p.Parent = parent end
		return p
	end
	function B.cyl(x, y, z, r, h, col, props) -- upright cylinder like THREE.CylinderGeometry
		local p = B.box(x, y, z, h, r * 2, r * 2, col, props); p.Shape = Enum.PartType.Cylinder
		p.CFrame = CFrame.new(B.pos(x, y, z)) * CFrame.Angles(0, 0, math.pi / 2)
		return p
	end
	function B.ball(x, y, z, r, col, props) local p = B.box(x, y, z, r * 2, r * 2, r * 2, col, props); p.Shape = Enum.PartType.Ball return p end
	-- a texture over the whole face of a part: repeat = { u, v } like three.js texture.repeat
	function B.tex(p, name, faces, rep, props)
		for _, f in ipairs(faces or { Enum.NormalId.Top }) do
			local t = Instance.new("Texture"); t.Texture = Tex.TEX[name] or name; t.Face = f
			local sz = p.Size
			local u, v
			if f == Enum.NormalId.Top or f == Enum.NormalId.Bottom then u, v = sz.X, sz.Z
			elseif f == Enum.NormalId.Front or f == Enum.NormalId.Back then u, v = sz.X, sz.Y
			else u, v = sz.Z, sz.Y end
			t.StudsPerTileU = u / ((rep and rep[1]) or 1); t.StudsPerTileV = v / ((rep and rep[2]) or 1)
			if props then for k, x in pairs(props) do t[k] = x end end
			t.Parent = p
		end
	end
	function B.decal(p, name, face, props) return Tex.decal(p, name, face, props) end
	return B
end

-- a flat triangle (the website's 3-sided cones: pizza slices)
function W.tri(parent, size, thick, col)
	local m = Instance.new("Model"); m.Name = "Slice"
	local h = size * 1.5; local half = size * .866
	for _, sx in ipairs({ -1, 1 }) do
		local w = Instance.new("WedgePart"); w.Anchored = true; w.CanCollide = false; w.CanQuery = false; w.CastShadow = false
		w.Size = Vector3.new(thick, h, half); w.Color = col; w.Material = Enum.Material.SmoothPlastic
		w.CFrame = CFrame.new(sx * half / 2, 0, 0) * CFrame.Angles(0, -sx * math.pi / 2, 0)
		w.Parent = m
		if not m.PrimaryPart then m.PrimaryPart = w end
	end
	local c = Instance.new("Part"); c.Transparency = 1; c.Anchored = true; c.CanCollide = false; c.CanQuery = false; c.Size = Vector3.new(.1, .1, .1); c.CFrame = CFrame.new(); c.Parent = m; m.PrimaryPart = c
	m.Parent = parent
	return m
end

----------------------------------------------------------------- input
-- held keys, like the website's K table. W.held("w") etc. Controller sticks map onto WASD.
local KEYS = {}
local keyNames = { W = "w", A = "a", S = "s", D = "d", Up = "arrowup", Down = "arrowdown", Left = "arrowleft", Right = "arrowright", Space = " ", LeftShift = "shift", RightShift = "shift", E = "e", F = "f", Q = "q", R = "r", C = "c", Return = "enter" }
local function kname(io)
	if io.UserInputType == Enum.UserInputType.Keyboard then return keyNames[io.KeyCode.Name] or io.KeyCode.Name:lower() end
	local g = { ButtonStart = "escape", ButtonA = " ", ButtonX = "e", ButtonY = "r", ButtonR2 = "shift", ButtonL2 = "c", DPadUp = "arrowup", DPadDown = "arrowdown", DPadLeft = "arrowleft", DPadRight = "arrowright", ButtonR1 = "f", ButtonL1 = "q" }
	return g[io.KeyCode.Name]
end
local handlers = {}
-- press a key as if it came from the keyboard (the touch pause button and the controller's B button use this)
function W.fire(k) for _, h in ipairs(handlers) do if h[1] then task.spawn(h[1], k) end end end
function W.keys(j, onDown, onUp)
	local h = { onDown, onUp }; table.insert(handlers, h)
	j:add(function() local i = table.find(handlers, h); if i then table.remove(handlers, i) end end)
	j:add(UIS.InputBegan:Connect(function(io, gp)
		if gp and io.UserInputType == Enum.UserInputType.Keyboard then return end
		local k = kname(io); if not k then return end
		KEYS[k] = true; if onDown then onDown(k, io) end
	end))
	j:add(UIS.InputEnded:Connect(function(io)
		local k = kname(io); if not k then return end
		KEYS[k] = false; if onUp then onUp(k, io) end
	end))
	j:add(function() table.clear(KEYS) end)
end
function W.held(k) return KEYS[k] == true end
-- left stick (or the touch joystick) as -1..1: f = forward, r = right; right stick x for turning the camera
local stickF, stickR = 0, 0
function W.stick()
	local f, r = stickF, stickR
	for _, s in ipairs(UIS:GetGamepadState(Enum.UserInputType.Gamepad1)) do
		if s.KeyCode == Enum.KeyCode.Thumbstick1 and s.Position.Magnitude > .2 then f = s.Position.Y; r = s.Position.X end
	end
	return f, r
end
function W.rstick()
	for _, s in ipairs(UIS:GetGamepadState(Enum.UserInputType.Gamepad1)) do
		if s.KeyCode == Enum.KeyCode.Thumbstick2 and s.Position.Magnitude > .2 then return s.Position.X, s.Position.Y end
	end
	return 0, 0
end
-- the website's touch joystick (bottom left) and buttons (bottom right). buttons = { { "Jump", key, fn } }
-- They live in their own screen layer that keeps clear of notches and rounded corners. Many buttons fold into
-- rows of three, and a pause button sits under the top bar (it presses Esc, which pauses every 3D game).
function W.touchPad(j, gui, buttons, opts)
	if not UIS.TouchEnabled then return end
	opts = opts or {}
	local pg = gui:FindFirstAncestorOfClass("PlayerGui") or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	local sg = UI.new("ScreenGui", { Name = "BJTouch", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, DisplayOrder = 12, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, pg)
	j:add(sg)
	local small = UI.DEV == "phone"
	local R = small and 62 or 72
	local base = UI.new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 22, 1, -22), Size = UDim2.fromOffset(R * 2, R * 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = .8, ZIndex = 30 }, sg)
	UI.corner(base, R); UI.stroke(base, Color3.new(1, 1, 1), 2).Transparency = .5
	local knob = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(R, R), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = .4, ZIndex = 31 }, base)
	UI.corner(knob, R / 2)
	local active
	local function move(pos)
		local c = base.AbsolutePosition + base.AbsoluteSize / 2
		local d = Vector2.new(pos.X, pos.Y) - c
		if d.Magnitude > R then d = d.Unit * R end
		knob.Position = UDim2.new(.5, d.X, .5, d.Y); stickR = d.X / R; stickF = -d.Y / R
	end
	j:add(base.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch then active = io; move(io.Position) end end))
	j:add(UIS.TouchMoved:Connect(function(io) if io == active then move(io.Position) end end))
	j:add(UIS.TouchEnded:Connect(function(io) if io == active then active = nil; stickF, stickR = 0, 0; knob.Position = UDim2.fromScale(.5, .5) end end))
	local n = #(buttons or {})
	local B = (n > 4 and 74 or 90) * (small and .92 or 1)
	local gap = 10
	for i, b in ipairs(buttons or {}) do
		local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
		local btn = UI.new("TextButton", { Text = b[1], FontFace = UI.B, TextSize = #b[1] > 5 and 15 or 18, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -22 - col * (B + gap), 1, -22 - row * (B + gap)), Size = UDim2.fromOffset(B, B), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .45, ZIndex = 31, AutoButtonColor = false }, sg)
		UI.corner(btn, B / 2); local st = UI.stroke(btn, Color3.new(1, 1, 1), 2); st.Transparency = .5
		btn.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch then KEYS[b[2]] = true; btn.BackgroundTransparency = .15; if b[3] then b[3](true) end end end)
		btn.InputEnded:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch then KEYS[b[2]] = false; btn.BackgroundTransparency = .45; if b[3] then b[3](false) end end end)
	end
	if opts.pause ~= false then
		local p = UI.new("TextButton", { Text = "II", FontFace = UI.H, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 64), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .45, ZIndex = 31 }, sg)
		UI.corner(p, 14); UI.stroke(p, Color3.new(1, 1, 1), 2).Transparency = .5
		p.Activated:Connect(function() W.fire("escape") end)
	end
	j:add(function() stickF, stickR = 0, 0 end)
	return sg
end
-- the website's swipes(): 'left' | 'right' | 'up' | 'down' | 'tap' from touch or mouse drags
function W.swipes(j, cb)
	local s
	j:add(UIS.InputBegan:Connect(function(io, gp)
		if gp then return end
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then s = { p = io.Position, t = os.clock(), done = false, io = io } end
	end))
	j:add(UIS.InputChanged:Connect(function(io)
		if not s or s.done then return end
		if io.UserInputType ~= Enum.UserInputType.Touch and io.UserInputType ~= Enum.UserInputType.MouseMovement then return end
		local d = io.Position - s.p
		if Vector2.new(d.X, d.Y).Magnitude > 30 then s.done = true; cb(math.abs(d.X) > math.abs(d.Y) and (d.X > 0 and "right" or "left") or (d.Y > 0 and "down" or "up")) end
	end))
	j:add(UIS.InputEnded:Connect(function(io)
		if s and (io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1) then
			if not s.done and os.clock() - s.t < .3 then cb("tap") end
			s = nil
		end
	end))
end
-- the website's mouse drag to turn the camera: returns a function giving the pixels dragged since the last call
function W.drag(j)
	local dx, down = 0, false
	j:add(UIS.InputBegan:Connect(function(io, gp) if not gp and (io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.MouseButton2) then down = true end end))
	j:add(UIS.InputEnded:Connect(function(io) if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.MouseButton2 then down = false end end))
	j:add(UIS.InputChanged:Connect(function(io) if down and io.UserInputType == Enum.UserInputType.MouseMovement then dx += io.Delta.X end end))
	return function() local d = dx; dx = 0 return d end
end

----------------------------------------------------------------- the website's cards and HUD text
-- .card: dark gradient over the game, a huge Archivo Black title with red and dark drop shadows, bold text, .btn buttons
local openCards = 0
function W.cardCount() return openCards end
function W.card(gui, ctx, o)
	local f = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0, ZIndex = 38 }, gui)
	openCards += 1; f.Destroying:Connect(function() openCards -= 1 end)
	UI.new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(.8, .35) }, f)
	local col = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.new(1, -32, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 39 }, f)
	UI.new("UISizeConstraint", { MaxSize = Vector2.new(640, 4000) }, col)
	UI.fit(col) -- bigger on a TV, and never taller or wider than a phone screen
	UI.list(col, Enum.FillDirection.Vertical, 12)
	local ts = o.h2 and 52 or 74
	local tf = UI.new("Frame", { Size = UDim2.new(1, 0, 0, ts + 14), BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 39 }, col)
	for i, c in ipairs({ Color3.fromRGB(90, 8, 21), UI.RED }) do
		local sh = UI.label(tf, o.title, ts, { FontFace = UI.H, TextColor3 = c, Position = UDim2.fromOffset(0, (3 - i) * 6), Size = UDim2.new(1, 0, 0, ts), ZIndex = 39 + i, TextWrapped = false, TextScaled = true })
		UI.new("UITextSizeConstraint", { MaxTextSize = ts, MinTextSize = 20 }, sh)
	end
	local top = UI.label(tf, o.title, ts, { FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 0, ts), ZIndex = 42, TextWrapped = false, TextScaled = true })
	UI.new("UITextSizeConstraint", { MaxTextSize = ts, MinTextSize = 20 }, top) -- long titles shrink to fit narrow screens
	UI.new("UIStroke", { Color = Color3.fromRGB(26, 10, 32), Thickness = 2 }, top)
	local text
	if o.text then text = UI.label(col, o.text, 18, { LayoutOrder = 2, FontFace = UI.B, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.new(0, 560, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, RichText = true, ZIndex = 42 }); text.Size = UDim2.new(1, 0, 0, 0) end
	local first
	local row
	for i, b in ipairs(o.buttons or {}) do
		if not row or b.newRow then row = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 10 + i, ZIndex = 39 }, col); UI.list(row, Enum.FillDirection.Horizontal, 10) end
		local go = b.go
		local btn = UI.new("TextButton", { Text = b[1], FontFace = UI.H, TextSize = go and 24 or 16, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = go and UI.RED or Color3.new(0, 0, 0), BackgroundTransparency = go and 0 or .5, AutoButtonColor = true, Size = UDim2.fromOffset(0, math.max(go and 50 or 40, go and UI.tap + 4 or UI.tap)), AutomaticSize = Enum.AutomaticSize.X, Selectable = true, ZIndex = 42 }, row)
		UI.ring(btn, 12)
		UI.corner(btn, 12); UI.pad(btn, 0, go and 34 or 18)
		local st = UI.stroke(btn, go and Color3.fromRGB(255, 138, 154) or Color3.new(1, 1, 1), 2); if not go then st.Transparency = .5 end
		btn.Activated:Connect(function() b[2](btn) end)
		first = first or btn
	end
	local small
	if o.small then small = UI.label(col, o.small, 14, { LayoutOrder = 99, FontFace = UI.B, TextColor3 = Color3.new(1, 1, 1), TextTransparency = .15, Size = UDim2.new(0, 560, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, RichText = true, ZIndex = 42 }); small.Size = UDim2.new(1, 0, 0, 0) end
	if first and ctx then task.defer(function() ctx.select(first) end) end
	return f, { text = text, small = small, title = top, titleShadows = tf }
end
-- big HUD numbers like #score: Archivo Black, dark outline and drop shadow
function W.hudText(gui, size, props)
	if UI.DEV == "console" then size = math.floor(size * 1.15) end
	local l = UI.label(gui, "", size, UI.merge({ FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(400, size + 8), TextWrapped = false, ZIndex = 30 }, props))
	UI.new("UIStroke", { Color = Color3.fromRGB(17, 17, 17), Thickness = 2 }, l)
	return l
end

-- a controller rumble for crashes and scares (does nothing without a controller)
local HapticService = game:GetService("HapticService")
function W.rumble(strength, secs)
	local pad = Enum.UserInputType.Gamepad1
	local ok = pcall(function() return HapticService:IsVibrationSupported(pad) end)
	if not ok or not HapticService:IsVibrationSupported(pad) then return end
	pcall(function() HapticService:SetMotor(pad, Enum.VibrationMotor.Large, strength); HapticService:SetMotor(pad, Enum.VibrationMotor.Small, strength * .6) end)
	task.delay(secs or .25, function() pcall(function() HapticService:SetMotor(pad, Enum.VibrationMotor.Large, 0); HapticService:SetMotor(pad, Enum.VibrationMotor.Small, 0) end) end)
end
-- run fn(dt) every frame before the camera, with the website's 40 ms cap on dt
function W.loop(j, fn, cap)
	local name = "BJWeb" .. tostring(math.random(1, 1e9))
	RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value - 1, function(dt) fn(math.min(cap or .04, dt)) end)
	j:add(function() RunService:UnbindFromRenderStep(name) end)
end
return W
