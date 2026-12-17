-- Turns a Roblox character into a John: square head with a face, one colour, a hat and a suit.
local L = {}
L.COLOURS = { "#c8102e", "#e0569b", "#f26b1d", "#e8b31a", "#7cc63a", "#2f9d55", "#1fa8a0", "#2f6fd6", "#7b3fd1", "#8a5a34", "#8c8c96", "#2a2a30" }
L.HATS = { "none", "tophat", "crown", "cap", "cowboy", "party", "chef", "bow", "beanie", "halo" }
L.HAT_NAMES = { none = "No hat", tophat = "Top hat", crown = "Crown", cap = "Cap", cowboy = "Cowboy hat", party = "Party hat", chef = "Chef hat", bow = "Bow", beanie = "Beanie", halo = "Halo" }
L.SUITS = { "none", "suit", "tux", "hoodie", "tracksuit", "football" }
L.SUIT_NAMES = { none = "Just John", suit = "Suit and tie", tux = "Tuxedo", hoodie = "Hoodie", tracksuit = "Tracksuit", football = "Football kit" }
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
	c = c:lower()
	if not has(L.COLOURS, c) then -- snap to the nearest website colour
		local n = tonumber(c:sub(2), 16); local r, g, b = math.floor(n / 65536), math.floor(n / 256) % 256, n % 256
		local best, bd = L.DEFAULT.c, 1e9
		for _, h in ipairs(L.COLOURS) do local m = tonumber(h:sub(2), 16); local dd = (math.floor(m / 65536) - r) ^ 2 + (math.floor(m / 256) % 256 - g) ^ 2 + (m % 256 - b) ^ 2 if dd < bd then bd = dd; best = h end end
		c = best
	end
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

-- the face from the website: its own canvas face texture (colour, shading, grime and face), per colour and mood
local Tex3D = script.Parent:FindFirstChild("Tex3D") and require(script.Parent.Tex3D)
function L.face(parent, mood, colour)
	local old = parent:FindFirstChild("Face") if old then old:Destroy() end
	mood = mood or parent:GetAttribute("JohnMood") or "normal"
	local key = tostring(colour or parent:GetAttribute("JohnColour") or L.DEFAULT.c):gsub("#", ""):lower()
	local set = Tex3D and (Tex3D.FACE[key] or Tex3D.FACE["c8102e"])
	local d = Instance.new("Decal"); d.Name = "Face"; d.Face = Enum.NormalId.Front
	d.Texture = set and (set[mood] or set.normal) or ""
	d.Parent = parent
	return d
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
	local bodyF = char:FindFirstChild("Body")
	local up = bodyF and bodyF:FindFirstChild("TorsoFur") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if bodyF and bodyF:FindFirstChild("Belly") then bodyF.Belly.Transparency = kind == "none" and 0 or 1 end
	if not up or kind == "none" then return end
	local function paint(c, armsToo)
		if bodyF then for _, p in ipairs(bodyF:GetChildren()) do local sl = p:GetAttribute("Slot") if sl == "fur_torso" or (armsToo and sl == "fur_arm") then p.Color = c end end return end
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
	local folder = Instance.new("Folder"); folder.Name = "JohnBits"; folder.Parent = char
	local H, s
	if char:GetAttribute("JohnRig") then
		-- our own John character: the head already is the square John head
		H, s = head, 1; head.Color = col
		L.face(head, char:GetAttribute("JohnMood"), d.c)
	else
		for _, o in ipairs(head:GetChildren()) do if o:IsA("Decal") then o.Transparency = 1 end end
		head.Transparency = 1
		s = head.Size.Y / 1.2
		H = part({ Name = "JohnHead", Size = Vector3.new(2, 1.8, 1.9) * s, Color = col })
		H.Parent = folder; weld(head, H, CFrame.new(0, .28 * s, 0))
		L.face(H, char:GetAttribute("JohnMood"), d.c)
	end
	local bodyF = char:FindFirstChild("Body")
	if bodyF then
		for _, p in ipairs(bodyF:GetChildren()) do local sl = p:GetAttribute("Slot") if sl == "dark" then p.Color = dark elseif sl and sl:sub(1, 3) == "fur" then p.Color = col end end
	else
		for _, p in ipairs(char:GetChildren()) do
			if p:IsA("BasePart") and p ~= head and p.Name ~= "HumanoidRootPart" then
				p.Color = (p.Name:find("Leg") or p.Name:find("Foot")) and dark or col
			end
		end
	end
	if d.s == "none" and not bodyF then
		local up = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		if up then local bp = part({ Name = "Belly", Size = Vector3.new(up.Size.X * .55, up.Size.Y * .5, .06), Color = col:Lerp(Color3.new(1, 1, 1), .35) }); bp.Parent = folder; weld(up, bp, CFrame.new(0, -up.Size.Y * .15, -up.Size.Z / 2 - .02)) end
	end
	suit(d.s, char, folder, col)
	if d.h ~= "none" then hat(d.h, H, folder, s) end
	-- website details: a tear in the suit with a wire showing, and a black bow tie when there is no hat or outfit
	local upT = bodyF and bodyF:FindFirstChild("TorsoFur") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if upT and d.s == "none" then
		local hz, hy, hx = -upT.Size.Z / 2, upT.Size.Y / 2, upT.Size.X / 2
		local tear = part({ Name = "Tear", Shape = Enum.PartType.Cylinder, Size = Vector3.new(.04, hx * .36, hx * .36), Color = Color3.fromRGB(17, 17, 17) })
		tear.Parent = folder; weld(upT, tear, CFrame.new(hx * .56, hy * .45, hz - .01) * CFrame.Angles(0, math.rad(90), 0))
		local wire = part({ Name = "Wire", Shape = Enum.PartType.Cylinder, Size = Vector3.new(hx * .4, .05, .05), Color = Color3.fromRGB(184, 92, 30) })
		wire.Parent = folder; weld(upT, wire, CFrame.new(hx * .56, hy * .3, hz - .03) * CFrame.Angles(0, 0, math.rad(90) - .4))
		if d.h == "none" then
			for _, sx in ipairs({ -1, 1 }) do
				local w = part({ Name = "BowTie", Size = Vector3.new(hx * .2, hx * .2, .06), Color = Color3.fromRGB(17, 17, 17) })
				w.Parent = folder; weld(upT, w, CFrame.new(sx * hx * .1, hy * .82, hz - .03) * CFrame.Angles(0, 0, math.rad(45)))
			end
		end
	end
end

-- a stand-alone John model (no Humanoid) for previews and statues
function L.model(d, scale)
	d = L.sanitize(d); scale = scale or 1
	local tpl = script.Parent:FindFirstChild("JohnRig")
	if tpl then
		local m = tpl:Clone(); m.Name = "John"
		for _, x in ipairs(m:GetDescendants()) do if x:IsA("Humanoid") or x:IsA("Script") or x:IsA("LocalScript") then x:Destroy() end end
		L.apply(m, d)
		local root = m:FindFirstChild("HumanoidRootPart"); local done = { [root] = true }
		for _ = 1, 8 do for _, w in ipairs(m:GetDescendants()) do
			if w:IsA("JointInstance") and w.Part0 and w.Part1 and done[w.Part0] and not done[w.Part1] then w.Part1.CFrame = w.Part0.CFrame * w.C0 * w.C1:Inverse(); done[w.Part1] = true end
		end end
		for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") then x.Anchored = true end end
		m.PrimaryPart = root
		return m
	end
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
