-- John's Doors: a new mode, not on the website. 100 doors through Big John's Hotel, built from the website's own crew,
-- textures and 3D style (first-person, website-style physics and lights, like the Backrooms port).
--  * Jeff rushes through when the lights flicker: hide in a wardrobe.
--  * Johnny Johnson's oven counts down in kitchens: turn it off or get out before it dings.
--  * Jumbo Janice hates people hogging wardrobes: stay hidden too long and she drags you out.
--  * Big John's eyes appear on the walls, then he chases you: run.
--  * Dark rooms need the torch; locked doors need the key from a drawer in the same room.
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local UIS = game:GetService("UserInputService")
local Z = require(BJ:WaitForChild("Zone"))
local W = require(BJ:WaitForChild("Web3D"))
local Snd = require(BJ:WaitForChild("Snd"))
local tone, noise = Snd.tone, Snd.noise
local Tex = require(BJ:WaitForChild("Tex3D"))

local V = Vector3.new
local function rnd(a, b) return a + math.random() * (b - a) end
local function pick(t) return t[math.random(1, #t)] end
local PAINT = { "paint_hills", "paint_sea", "paint_flowers", "paint_founder" }
local function hypot(a, b) return math.sqrt(a * a + b * b) end
local H, DOORW, LAST = 3.2, 2.0, 100
local CHASES = { { 30, 35 }, { 68, 74 }, { 94, 99 } }
local function chaseAt(n) for _, c in ipairs(CHASES) do if n >= c[1] and n <= c[2] then return c end end end
local TIPS = {
	jeff = { "When the lights flicker, Jeff is coming. Get in a wardrobe before he gets to you.", "Jeff runs through every room near you. A wardrobe is the only safe place.", "You get a few seconds of flickering. Use them to find a wardrobe." },
	johnny = { "When an oven is ticking, turn the knob off or leave the kitchen before it dings.", "Johnny Johnson only comes out if you're still in his kitchen when the oven dings." },
	janice = { "Don't hog the wardrobe. Get out before the pink bar fills, or Janice will drag you out.", "Jumbo Janice threw you out at a bad moment. Leave the wardrobe as soon as Jeff has gone past." },
	bigjohn = { "When Big John's eyes appear on the walls, get ready to run. Don't stop for drawers.", "In a chase, weave around the tables and keep going through the doors." },
}

return function(gui, ctx)
	local UI, LS = ctx.UI, ctx.LS
	local j = Z.janitor()
	ctx.lock(true)
	----------------------------------------------------------------- sounds (made with the website's tone()/noise())
	local loops = {}
	local function loopStop(k) local l = loops[k]; if l then for _, s in ipairs(l.srcs) do s:stop() end loops[k] = nil end end
	local SFX = {}
	function SFX.door() noise(.35, .12, 700); tone(190, 150, .45, "sawtooth", .025); tone(260, 210, .3, "triangle", .02, .12) end
	function SFX.slam() W.rumble(.6, .2); noise(.3, .6, 500); tone(80, 40, .3, "sine", .5) end
	function SFX.rattle() for i = 0, 2 do noise(.06, .25, 2500, 1, i * .09); tone(900, 700, .04, "square", .02, i * .09) end end
	function SFX.unlock() tone(1200, 1200, .05, "square", .05); tone(900, 900, .08, "square", .05, .07) end
	function SFX.drawer() noise(.22, .18, 1400); tone(300, 240, .12, "triangle", .04) end
	function SFX.coin() tone(1320, 1320, .06, "triangle", .06); tone(1760, 1760, .12, "triangle", .06, .06) end
	function SFX.key() for i, f in ipairs({ 1047, 1319, 1568 }) do tone(f, f, .12, "triangle", .08, (i - 1) * .07) end end
	function SFX.batt() tone(600, 900, .12, "square", .04) end
	function SFX.click() tone(2200, 2000, .03, "square", .05) end
	function SFX.wardrobe() noise(.25, .25, 500, 2); tone(110, 80, .2, "sine", .2) end
	function SFX.knob() tone(300, 200, .1, "square", .04) end
	function SFX.tick() tone(2400, 2400, .02, "square", .03) end
	function SFX.ding() tone(1568, 1568, 1.4, "sine", .15); tone(2093, 2093, 1.2, "sine", .08, .02) end
	function SFX.buzz() tone(120, 118, .07, "square", .03) end
	function SFX.rumble() tone(60, 40, 2.6, "sawtooth", .06); noise(2.5, .12, 200) end
	function SFX.eyes() tone(48, 30, 1.6, "sine", .35); tone(1800, 1500, 1.2, "sine", .01) end
	function SFX.giggle() tone(700, 950, .09, "triangle", .04); tone(760, 1000, .09, "triangle", .035, .12) end
	function SFX.janice() W.rumble(.5, .25); tone(500, 200, .35, "square", .08); noise(.3, .35, 900) end
	function SFX.step(run) noise(.2, run and .22 or .12, 400, 3) end
	function SFX.stomp(v) W.rumble(v * .45, .12); noise(.25, .5 * v, 220, 3); tone(70, 40, .2, "sine", .4 * v) end
	function SFX.scare() W.rumble(1, .6); noise(1.3, 1, 7000); tone(900, 110, 1.2, "sawtooth", .4); tone(1350, 180, 1.1, "square", .2); tone(60, 40, 1, "sine", .6) end
	function SFX.win() for i, f in ipairs({ 523, 659, 784, 1047, 784, 1047 }) do tone(f, f, .8, "triangle", .15, (i - 1) * .3) end end
	function SFX.creak() tone(160, 95, 1.6, "sawtooth", .02); noise(1.2, .05, 300) end
	function SFX.humOn()
		if loops.hum or not Snd.on then return end
		local o, g = Snd.osc("sine", 60), Snd.gain(.012); Snd.connect(o, g); o:start()
		local n, f, ng = Snd.buffer(2, nil, true), Snd.filter("lowpass", 200), Snd.gain(.06); Snd.connect(n, f, ng); n:start()
		loops.hum = { srcs = { o, n } }
	end
	function SFX.rushOn()
		if loops.rush or not Snd.on then return end
		local o, f, g = Snd.osc("sawtooth", 70), Snd.filter("lowpass", 500), Snd.gain(0); Snd.connect(o, f, g); o:start()
		local o2 = Snd.osc("square", 104); Snd.connect(o2, f, g); o2:start()
		local n, nf, ng = Snd.buffer(2, nil, true), Snd.filter("bandpass", 600, .8), Snd.gain(0); Snd.connect(n, nf, ng); n:start()
		loops.rush = { srcs = { o, o2, n }, g = g, ng = ng, o = o }
	end
	function SFX.rushNear(d)
		local l = loops.rush; if not l then return end
		local k = math.clamp(1 - d / 28, 0, 1)
		l.g.gain:setTargetAtTime(.25 * k * k, Snd.now(), .05); l.ng.gain:setTargetAtTime(.9 * k * k, Snd.now(), .05); l.o.frequency:setTargetAtTime(60 + k * 50, Snd.now(), .1)
	end
	function SFX.chaseOn()
		if loops.chase or not Snd.on then return end
		local c1, c2, cl, cg = Snd.osc("sawtooth", 55), Snd.osc("sawtooth", 58.3), Snd.filter("lowpass", 400), Snd.gain(0)
		Snd.connect(c1, cl, cg); Snd.connect(c2, cl, cg); c1:start(); c2:start(); cg.gain:setTargetAtTime(.09, Snd.now(), .4)
		loops.chase = { srcs = { c1, c2 } }
	end
	function SFX.stopLoops() for k in pairs(loops) do loopStop(k) end end
	j:add(SFX.stopLoops)
	local K = W.K
	local O = Z.origin("Doors")
	local F = Instance.new("Folder"); F.Name = "Doors"; F.Parent = workspace; j:add(F)
	local B = W.builder(F, O, K)
	local function toWorld(p) return O + p * K end
	local Cam = W.camera(j, 72)
	local cam = Cam.cam
	W.lights(j, { fog = { 0x0a0608, 5, 30 }, S = K, hemi = { 0x9a8070, 0x150a08, .35 } })
	local stats = LS.get("bj_doors", nil) or { best = 0, wins = 0, coins = 0, runs = 0 }
	stats.coins = stats.coins or 0

	----------------------------------------------------------------- rooms
	local rooms = {}
	local geo = {} -- where each room built so far sits, so any room can be rebuilt the same
	local seed = math.random(1, 999999)
	local M = nil -- the online room, when playing with friends
	local P = { x = 0, z = -2, yaw = 0, pitch = 0, batt = 1, light = false, hidden = nil, hideT = 0, keys = {}, coins = 0, bob = 0 }
	local mode = "menu"
	local doorN = 0
	local roomI = 1
	local jeffCool = 3
	local function partIn(f, x, y, z, w, h, d, col, props) local p = B.box(x, y, z, w, h, d, col, props); p.Parent = f return p end
	local function wallTex(p, faces, len)
		for _, face in ipairs(faces) do
			local t = Instance.new("Texture"); t.Texture = Tex.TEX.hotel_wall; t.Face = face
			local sz = p.Size
			local u = (face == Enum.NormalId.Left or face == Enum.NormalId.Right) and sz.Z or sz.X
			t.StudsPerTileU = u / math.max(1, math.floor(len / 2.5 + .5)); t.StudsPerTileV = sz.Y; t.Parent = p
		end
	end
	local function floorTex(p, name, tile) local t = Instance.new("Texture"); t.Texture = Tex.TEX[name]; t.Face = Enum.NormalId.Top; t.StudsPerTileU = tile * K; t.StudsPerTileV = tile * K; t.Parent = p end
	local function plaque(f, x, y, z, text, ry)
		local p = partIn(f, x, y, z, .8, .3, .05, Color3.fromRGB(200, 160, 60), { Material = Enum.Material.Metal })
		p.CFrame = CFrame.new(B.pos(x, y, z)) * CFrame.Angles(0, ry or 0, 0)
		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.CanvasSize = Vector2.new(160, 60); sg.LightInfluence = 1; sg.Parent = p
			local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Text = text; l.TextColor3 = Color3.fromRGB(40, 25, 10); l.FontFace = UI.H; l.TextSize = 40; l.Parent = sg
		end
		return p
	end
	local KINDS = { "room", "room", "hall", "dining", "storage", "room", "hall" }
	local function newRoom(i)
		-- every room comes from the shared seed and its own number, so every player gets the same hotel,
		-- and a room can be pulled down and rebuilt exactly (for spectating and revives)
		local rng = Random.new(seed * 7919 + i * 104729)
		local function rr(a, b) if a == nil then return rng:NextNumber() elseif b == nil then return rng:NextInteger(1, a) else return rng:NextInteger(a, b) end end
		local function rnd(a, b) return a + rng:NextNumber() * (b - a) end
		local function pick(t) return t[rng:NextInteger(1, #t)] end
		local first = geo[i] == nil
		local prev = geo[i - 1]
		local n = i - 1 -- the door number you walk through to leave this room is n + 1
		local entryX, z0 = prev and prev.exitX or 0, prev and prev.z1 or 0
		local chase = chaseAt(n + 1)
		local preChase = (chaseAt(n + 2) or chaseAt(n + 3)) and not chase
		local kind
		if n == 0 then kind = "lobby"
		elseif n + 1 == LAST then kind = "final"
		elseif chase then kind = "chase"
		elseif preChase then kind = "hall"
		elseif n >= 8 and rr() < .16 then kind = "kitchen"
		else kind = pick(KINDS) end
		local w = kind == "hall" and rnd(4.5, 6) or kind == "chase" and rnd(6, 8) or kind == "lobby" and 14 or rnd(9, 14)
		local L = kind == "hall" and rnd(16, 24) or kind == "chase" and rnd(28, 36) or kind == "lobby" and 14 or rnd(9, 15)
		local cx = entryX + rnd(-(w / 2 - 1.8), w / 2 - 1.8)
		local x0, x1, z1 = cx - w / 2, cx + w / 2, z0 - L
		local exitX = rnd(x0 + 1.8, x1 - 1.8)
		local f = Instance.new("Folder"); f.Name = "Room" .. n; f.Parent = F
		local r = { i = i, n = n, kind = kind, x0 = x0, x1 = x1, z0 = z0, z1 = z1, cx = cx, w = w, L = L, entryX = entryX, exitX = exitX, f = f, boxes = {}, wardrobes = {}, drawers = {}, lamps = {}, dark = false, chase = chase ~= nil, preChase = preChase }
		local function solid(x, y, z, sw, sh, sd, col, props)
			local p = partIn(f, x, y, z, sw, sh, sd, col, props)
			table.insert(r.boxes, { x0 = x - sw / 2, x1 = x + sw / 2, z0 = z - sd / 2, z1 = z + sd / 2 })
			return p
		end
		-- floor, ceiling, walls
		local carpet = kind == "kitchen" and "hotel_tile" or (kind == "dining" or kind == "storage") and "hotel_wood" or "hotel_carpet"
		local fl = partIn(f, cx, -.05, z0 - L / 2, w, .1, L, 0xffffff); floorTex(fl, carpet, carpet == "hotel_tile" and 2 or 3)
		partIn(f, cx, H + .05, z0 - L / 2, w, .1, L, 0x1a1618)
		for _, s in ipairs({ -1, 1 }) do local wl = solid(cx + s * (w / 2 + .1), H / 2, z0 - L / 2, .2, H, L, 0xffffff); wallTex(wl, { s < 0 and Enum.NormalId.Right or Enum.NormalId.Left }, L) end
		local function frontWall(z, gapX, faceIn)
			local a, b = x0 - .2, x1 + .2
			local g0, g1 = gapX - DOORW / 2 - .1, gapX + DOORW / 2 + .1
			if g0 > a then local wl = solid((a + g0) / 2, H / 2, z, g0 - a, H, .2, 0xffffff); wallTex(wl, { faceIn }, g0 - a) end
			if b > g1 then local wl = solid((g1 + b) / 2, H / 2, z, b - g1, H, .2, 0xffffff); wallTex(wl, { faceIn }, b - g1) end
			local top = partIn(f, gapX, (2.4 + H) / 2, z, g1 - g0, H - 2.4, .2, 0xffffff); wallTex(top, { faceIn }, 1)
			for _, s in ipairs({ -1, 1 }) do partIn(f, gapX + s * (DOORW / 2 + .05), 1.2, z, .1, 2.4, .26, 0x3e2a1d) end
		end
		frontWall(z0 - .1, entryX, Enum.NormalId.Front)
		if n == 0 then solid(entryX, 1.2, z0 - .1, DOORW, 2.4, .12, Color3.fromRGB(110, 70, 40)) end
		frontWall(z1 + .1, exitX, Enum.NormalId.Back)
		-- the exit door (hinged on its left edge)
		local locked = n >= 6 and not chase and kind ~= "final" and kind ~= "lobby" and rr() < .2
		local door = partIn(f, exitX, 1.2, z1, DOORW, 2.4, .12, Color3.fromRGB(110, 70, 40))
		local knob = partIn(f, exitX + DOORW / 2 - .25, 1.1, z1 + .09, .1, .1, .1, Color3.fromRGB(200, 170, 80), { Material = Enum.Material.Metal })
		local plate = plaque(f, exitX, 2.65, z1 + .14, string.format("%04d", n + 1))
		r.door = { p = door, knob = knob, x = exitX, z = z1, open = 0, want = 0, locked = locked }
		if locked then r.lockPart = partIn(f, exitX + DOORW / 2 - .25, 1.0, z1 + .12, .22, .26, .06, Color3.fromRGB(230, 200, 80), { Material = Enum.Material.Metal }) end
		r.doorBox = { x0 = exitX - DOORW / 2, x1 = exitX + DOORW / 2, z0 = z1 - .1, z1 = z1 + .1, door = true }
		table.insert(r.boxes, r.doorBox)
		-- lights
		local nLamps = math.max(1, math.floor(L / 8))
		r.dark = n >= 15 and not chase and kind ~= "final" and rr() < .15
		for k = 1, nLamps do
			local lz = z0 - L * (k - .5) / nLamps
			local panel = partIn(f, cx, H - .03, lz, 1.4, .05, .7, Color3.fromRGB(255, 230, 180), { Material = Enum.Material.Neon })
			local pl = Instance.new("PointLight"); pl.Color = Color3.fromRGB(255, 214, 170); pl.Range = 11 * K; pl.Brightness = 1.4; pl.Shadows = not UIS.TouchEnabled; pl.Parent = panel
			table.insert(r.lamps, { p = panel, l = pl, base = 1.4 })
		end
		if r.dark then for _, lp in ipairs(r.lamps) do lp.l.Brightness = 0; lp.p.Color = Color3.fromRGB(60, 55, 50); lp.p.Material = Enum.Material.SmoothPlastic; lp.base = 0 end end
		-- furniture
		local function wardrobe(side, z)
			local x = side < 0 and x0 + .5 or x1 - .5
			local wp = solid(x, 1.2, z, .9, 2.4, 1.4, Color3.fromRGB(90, 58, 34))
			for _, s in ipairs({ -1, 1 }) do partIn(f, x - side * .46, 1.2, z + s * .35, .02, 2.2, .66, Color3.fromRGB(110, 74, 44)) end
			partIn(f, x - side * .48, 1.2, z, .03, 2.2, .02, Color3.fromRGB(30, 20, 12))
			table.insert(r.wardrobes, { x = x, z = z, side = side, p = wp, inX = x, outX = x - side * 1.1 })
		end
		local function dresser(side, z, contents)
			local x = side < 0 and x0 + .35 or x1 - .35
			solid(x, .45, z, .6, .9, 1.2, Color3.fromRGB(120, 80, 48))
			local fronts = {}
			for k = 0, 1 do table.insert(fronts, partIn(f, x - side * .31, .25 + k * .4, z, .03, .3, 1.05, Color3.fromRGB(140, 95, 58))) end
			table.insert(r.drawers, { x = x, z = z, side = side, fronts = fronts, opened = false, contents = contents, idx = #r.drawers + 1 })
		end
		local function table_(x, z, hats)
			solid(x, .38, z, 1.8, .76, 1, Color3.fromRGB(62, 42, 29))
			partIn(f, x, .78, z, 1.9, .06, 1.1, Color3.fromRGB(236, 236, 236))
			if hats then for k = -1, 1 do local hp = B.cyl(x + k * .5, .92, z, .06, .22, pick({ 0xff3d7f, 0x3dd1ff, 0xffd23f, 0x7cff6b })); hp.Parent = f end end
		end
		local function poster(side, z, name)
			local x = side < 0 and x0 + .01 or x1 - .01
			local p = partIn(f, x, 1.85, z, .02, 1.0, 1.28, 0xffffff, { Transparency = 1 })
			B.decal(p, name, side < 0 and Enum.NormalId.Right or Enum.NormalId.Left)
		end
		local wantWardrobe = false
		-- will Jeff come through here? decided now so there's always somewhere to hide
		local jr = rr()
		if not first then r.jeff = geo[i].jeff; wantWardrobe = r.jeff == true
		elseif n >= 4 and not chase and not preChase and kind ~= "final" and jeffCool <= 0 and jr < .14 + n * .002 then r.jeff = true; jeffCool = 3; wantWardrobe = true else jeffCool -= 1 end
		local keyPlaced = false
		local function contents()
			if locked and not keyPlaced then keyPlaced = true; return { key = true } end
			local q = rr()
			if q < .45 then return { coins = rr(3, 12) } elseif q < .65 then return { batt = .35 } else return {} end
		end
		if kind == "lobby" then
			solid(cx, .55, z0 - 9, 5, 1.1, 1.2, Color3.fromRGB(90, 30, 30))
			local sign = partIn(f, cx, 2.6, z0 - 13.85, 6, 1, .05, Color3.fromRGB(29, 20, 22))
			local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Back; sg.CanvasSize = Vector2.new(600, 100); sg.Parent = sign
			local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Text = "BIG JOHN'S HOTEL"; l.TextColor3 = Color3.fromRGB(255, 77, 102); l.FontFace = UI.H; l.TextSize = 70; l.Parent = sg
			poster(-1, z0 - 6, "paint_founder"); poster(1, z0 - 6, "paint_hills")
			-- reception desk and a couple of plants
			solid(cx - 4.5, .55, z0 - 9, .8, 1.1, 3, Color3.fromRGB(80, 50, 30))
			for _, px in ipairs({ x0 + .6, x1 - .6 }) do local pot = B.cyl(px, .25, z0 - 12.5, .3, .5, 0x8a5a32); pot.Parent = f; local leaf = B.ball(px, .9, z0 - 12.5, .45, 0x3f7a3a); leaf.Parent = f end
			local statue = W.puppet(f, "bj", 1.1); statue.at(B.pos(cx + 4.5, 0, z0 - 4), -math.pi / 2); statue.arms(-.3, -2.6)
			table.insert(r.boxes, { x0 = cx + 4, x1 = cx + 5, z0 = z0 - 4.5, z1 = z0 - 3.5 })
			wardrobe(-1, z0 - 4); dresser(-1, z0 - 9, { coins = 5 })
		elseif kind == "room" then
			local bs = rr() < .5 and -1 or 1
			solid(bs < 0 and x0 + 1.1 or x1 - 1.1, .3, z0 - L * .35, 2, .6, 2.4, Color3.fromRGB(150, 30, 40))
			partIn(f, bs < 0 and x0 + 1.1 or x1 - 1.1, .65, z0 - L * .35 - .9, 1.6, .2, .5, Color3.fromRGB(240, 236, 228))
			dresser(-bs, z0 - L * .3, contents())
			if rr() < .7 or wantWardrobe then wardrobe(bs, z0 - L * .75) end
			if rr() < .4 then wardrobe(-bs, z0 - L * .72) end
			if rr() < .5 then dresser(bs, z0 - L * .55, contents()) end
			poster(-bs, z0 - L * .5, pick(PAINT))
		elseif kind == "hall" then
			for k = 1, math.floor(L / 6) do poster(k % 2 == 0 and -1 or 1, z0 - k * 5.5, pick(PAINT)) end
			if wantWardrobe or rr() < .6 then wardrobe(rr() < .5 and -1 or 1, z0 - L * rnd(.3, .7)) end
			if locked or rr() < .4 then dresser(rr() < .5 and -1 or 1, z0 - L * rnd(.2, .5), contents()) end
		elseif kind == "dining" then
			for k = 1, rr(2, 4) do table_(cx + rnd(-w / 2 + 1.5, w / 2 - 1.5), z0 - L * k / 5, true) end
			wardrobe(-1, z0 - L * .6); if wantWardrobe or rr() < .5 then wardrobe(1, z0 - L * .4) end
			dresser(1, z0 - L * .8, contents())
			-- a chandelier
			local cz = z0 - L / 2
			local hub = B.ball(cx, H - .5, cz, .18, 0xd8b04a); hub.Parent = f; hub.Material = Enum.Material.Metal
			partIn(f, cx, H - .2, cz, .04, .4, .04, Color3.fromRGB(216, 176, 74), { Material = Enum.Material.Metal })
			for a = 0, 5 do local ang = a / 6 * math.pi * 2; local bulb = B.ball(cx + math.cos(ang) * .45, H - .55, cz + math.sin(ang) * .45, .09, 0xfff2c8); bulb.Parent = f; bulb.Material = Enum.Material.Neon end
			poster(-1, z0 - L * .3, pick(PAINT)); poster(1, z0 - L * .75, pick(PAINT))
		elseif kind == "storage" then
			for k = 1, math.floor(L / 3) do
				local s = k % 2 == 0 and -1 or 1
				solid(s < 0 and x0 + .4 or x1 - .4, 1, z0 - k * 3, .7, 2, 1.8, Color3.fromRGB(62, 42, 29))
				for b2 = 0, 1 do partIn(f, s < 0 and x0 + .4 or x1 - .4, .7 + b2 * .9, z0 - k * 3 + rnd(-.4, .4), .5, .35, .5, Color3.fromRGB(190, 150, 100)) end
			end
			dresser(-1, z0 - L * .9, contents()); dresser(1, z0 - L * .5, contents())
			if wantWardrobe then wardrobe(rr() < .5 and -1 or 1, z0 - L * .7) end
		elseif kind == "kitchen" then
			for k = 1, math.floor(L / 3) do solid(x1 - .45, .47, z0 - k * 2.6, .8, .95, 2.4, Color3.fromRGB(125, 128, 136)) end
			solid(x0 + .55, .8, z0 - L * .5, 1, 1.6, 2, Color3.fromRGB(51, 51, 51))
			r.ovenGlow = partIn(f, x0 + 1.06, .8, z0 - L * .5, .02, .5, 1.2, Color3.fromRGB(60, 20, 10), { Material = Enum.Material.Neon })
			r.ovenKnob = { x = x0 + 1.1, z = z0 - L * .5 + .7, p = partIn(f, x0 + 1.07, 1.35, z0 - L * .5 + .7, .08, .14, .14, Color3.fromRGB(200, 40, 40), { Material = Enum.Material.Neon }) }
			r.oven = n >= 8 and rr() < .6
			r.ovenT = 14
			dresser(1, z0 - L * .85, contents())
			if wantWardrobe then wardrobe(-1, z0 - L * .2) end
		elseif kind == "chase" then
			for k = 1, math.floor(L / 6) do
				local ox = cx + (k % 2 == 0 and -1 or 1) * rnd(w * .12, w * .28)
				table_(ox, z0 - k * 5.5 - rnd(-1, 1), false)
			end
			-- guiding lights along the floor
			for k = 1, math.floor(L / 3) do partIn(f, cx + math.sin(k) * w * .3, .03, z0 - k * 3, .4, .02, .4, Color3.fromRGB(120, 200, 255), { Material = Enum.Material.Neon }) end
		elseif kind == "final" then
			local sign = partIn(f, exitX, 2.85, z1 + .3, 3.5, .5, .05, Color3.fromRGB(0, 102, 51), { Material = Enum.Material.Neon })
			local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Back; sg.CanvasSize = Vector2.new(400, 60); sg.LightInfluence = 0; sg.Parent = sign
			local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Text = "WAY OUT"; l.TextColor3 = Color3.fromRGB(200, 255, 220); l.FontFace = UI.H; l.TextSize = 44; l.Parent = sg
		end
		if locked and not keyPlaced then dresser(rr() < .5 and -1 or 1, z0 - L * .5, { key = true }) end
		-- Big John's eyes on the walls before a chase
		if preChase or chase then
			local face = Tex.FACE["c8102e"]
			for _ = 1, chase and 6 or 3 do
				local s = rr() < .5 and -1 or 1
				local e = partIn(f, s < 0 and x0 + .01 or x1 - .01, rnd(.8, 2.6), z0 - rnd(1, L - 1), .02, .7, .8, 0xffffff, { Transparency = 1 })
				local d = Instance.new("Decal"); d.Texture = face.creepy; d.Face = s < 0 and Enum.NormalId.Right or Enum.NormalId.Left; d.Transparency = .15; d.Parent = e
			end
		end
		if first then geo[i] = { exitX = exitX, z1 = z1, z0 = z0, jeff = r.jeff } end
		-- things teammates have already done in this room
		if M then
			if M.opened[i] then r.door.want = 1 end
			if M.unlocked[i] then r.door.locked = false; if r.lockPart then r.lockPart:Destroy(); r.lockPart = nil end end
			for _, dr in ipairs(r.drawers) do if M.drawers[i .. ":" .. dr.idx] then dr.opened = true; for _, fr in ipairs(dr.fronts) do fr.CFrame = fr.CFrame + Vector3.new(-dr.side * .35 * K, 0, 0) end end end
			if M.jeffDone[i] then r.jeffDone = true end
			if M.ovenOff[i] then r.oven = false end
		end
		rooms[i] = r
		return r
	end
	local function clearRooms() for k, r in pairs(rooms) do r.f:Destroy(); rooms[k] = nil end table.clear(geo) end
	-- build any missing rooms from lo to hi (rooms are always first built in order, so the chain of positions is known)
	local function ensureRooms(lo, hi)
		lo = math.max(1, lo); hi = math.min(hi, LAST)
		for i = 1, hi do
			if not geo[i] then newRoom(i); if i < lo then rooms[i].f:Destroy(); rooms[i] = nil end
			elseif i >= lo and not rooms[i] then newRoom(i) end
		end
	end
	local function cullRooms(lo, hi) for k, rm in pairs(rooms) do if k < lo or k > hi then rm.f:Destroy(); rooms[k] = nil end end end
	local function roomIndexAt(z) for i, g in pairs(geo) do if z <= g.z0 and z > g.z1 then return i end end end
	local function roomAt(z) for i, r in pairs(rooms) do if z <= r.z0 and z > r.z1 then return r, i end end end

	----------------------------------------------------------------- entities
	local jeff = W.puppet(F, "cowboy", 1); jeff.show(false); jeff.face("scream")
	local bigjohn = W.puppet(F, "bj", 1.25); bigjohn.show(false); bigjohn.face("creepy")
	local johnny = W.puppet(F, "chef", 1); johnny.show(false); johnny.face("scream")
	local janice = W.puppet(F, "party", 1); janice.show(false); janice.face("creepy")
	local rush = nil -- { phase = "flicker"/"run", t, path, idx, x, z }
	local chase = nil -- { x, z, trail, speed }
	local janiceT = 0
	local shake = 0

	----------------------------------------------------------------- HUD
	local hudF = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 29 }, gui); j:add(hudF)
	local doorL = W.hudText(hudF, 30, { Position = UDim2.new(0, 16, 0, 64), TextXAlignment = Enum.TextXAlignment.Left })
	local sliceL = UI.label(hudF, "", 16, { Position = UDim2.new(0, 16, 0, 98), Size = UDim2.fromOffset(300, 20), TextXAlignment = Enum.TextXAlignment.Left, FontFace = UI.H, TextColor3 = Color3.fromRGB(255, 211, 107), TextStrokeTransparency = .3, ZIndex = 30 })
	local keyL = UI.label(hudF, "KEY", 15, { Position = UDim2.new(0, 16, 0, 122), Size = UDim2.fromOffset(60, 24), FontFace = UI.H, TextColor3 = UI.DARK, BackgroundColor3 = UI.HI, Visible = false, ZIndex = 30 }); UI.corner(keyL, 6)
	local promptL = UI.label(hudF, "", 18, { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, .58, 0), Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .35, FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), Visible = false, ZIndex = 31, TextWrapped = false })
	UI.corner(promptL, 10); UI.pad(promptL, 0, 14)
	local cross = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(4, 4), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = .3, ZIndex = 30 }, hudF); UI.corner(cross, 2)
	local function meter(y, col)
		local bg = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, y), Size = UDim2.fromOffset(240, 10), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .4, Visible = false, ZIndex = 31 }, hudF); UI.corner(bg, 5)
		local fill = UI.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = col, ZIndex = 32 }, bg); UI.corner(fill, 5)
		return bg, fill
	end
	local hideBg, hideFill = meter(-60, Color3.fromRGB(255, 120, 190))
	local battBg, battFill = meter(-40, Color3.fromRGB(255, 240, 180))
	local hintL = W.hudText(gui, 22, { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, .82, 0), Size = UDim2.new(1, -40, 0, 50), TextWrapped = true, TextColor3 = Color3.fromRGB(150, 210, 255), Visible = false, ZIndex = 33 }); j:add(hintL)
	local hN = 0
	local function hint(t, secs) hN += 1; local my = hN; hintL.Text = t; hintL.Visible = true; task.delay(secs or 3, function() if hN == my then hintL.Visible = false end end) end
	local slits = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 28 }, gui); j:add(slits)
	UI.new("Frame", { Size = UDim2.new(1, 0, .38, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 28 }, slits)
	UI.new("Frame", { Position = UDim2.fromScale(0, .62), Size = UDim2.new(1, 0, .38, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 28 }, slits)
	for k = 0, 3 do UI.new("Frame", { Position = UDim2.fromScale(0, .41 + k * .055), Size = UDim2.new(1, 0, .025, 0), BackgroundColor3 = Color3.fromRGB(30, 20, 12), BorderSizePixel = 0, ZIndex = 28 }, slits) end
	local pinkF = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 80, 160), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 27 }, gui); j:add(pinkF)
	local fx = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 44 }, gui); j:add(fx)
	local vig = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 27 }, gui); j:add(vig)
	UI.new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.25, 1), NumberSequenceKeypoint.new(.75, 1), NumberSequenceKeypoint.new(1, 0) }) }, vig)
	local function mouseFree(free) UIS.MouseBehavior = free and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter; UIS.MouseIconEnabled = free end
	j:add(function() mouseFree(true) end)
	local torchPart = B.box(0, 0, 0, .02, .02, .02, 0, { Transparency = 1 })
	local torch = Instance.new("SpotLight"); torch.Range = 50; torch.Angle = 55; torch.Brightness = 0; torch.Color = Color3.fromRGB(255, 246, 224); torch.Face = Enum.NormalId.Front; torch.Shadows = true; torch.Parent = torchPart

	local card
	local function setCard(c) if card then card:Destroy() end card = c; if c then j:add(c) end end
	local showMenu, start, friendsMenu

	----------------------------------------------------------------- death and winning
	local function saveStats() LS.set("bj_doors", stats) end
	local function die(who, why)
		if mode ~= "play" then return end
		mode = "dead"; mouseFree(true); hudF.Visible = false; slits.Visible = false; pinkF.BackgroundTransparency = 1; SFX.stopLoops(); SFX.scare()
		local pj = who == "jeff" and jeff or who == "johnny" and johnny or who == "janice" and janice or bigjohn
		pj.show(true); pj.face("scream")
		local cf = cam.CFrame
		local t0 = os.clock()
		task.spawn(function()
			while os.clock() - t0 < 1.1 and mode == "dead" do
				local k = os.clock() - t0
				local flat = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit
				local pos = cf.Position + flat * math.max(2.4, 7 - k * 14) - Vector3.new(0, 5.95 * pj.scale, 0)
				pj.cf(CFrame.lookAt(pos, Vector3.new(cf.Position.X, pos.Y, cf.Position.Z)) * CFrame.Angles(0, math.pi, 0))
				pj.arms(-1.9 + math.sin(k * 25) * .2, -1.9 + math.sin(k * 25 + 1) * .2)
				cam.CFrame = cf * CFrame.new((math.random() - .5) * .3, (math.random() - .5) * .3, 0)
				task.wait()
			end
		end)
		task.spawn(function()
			for _, st in ipairs({ { .1, Color3.new(1, 1, 1), .1 }, { .15, W.hex(0xc8102e), .3 }, { .3, Color3.new(0, 0, 0), .6 }, { .5, Color3.new(0, 0, 0), 0 } }) do fx.BackgroundColor3 = st[2]; fx.BackgroundTransparency = st[3]; task.wait(st[1]) end
		end)
		stats.best = math.max(stats.best, doorN); stats.coins += P.coins; saveStats()
		if M then M.deadI = roomI; M.send("e", { t = "dead", x = P.x, z = P.z }) end
		task.delay(1.4, function()
			fx.BackgroundTransparency = 1
			if M then M.afterDeath() return end
			local names = { jeff = "Jeff", johnny = "Johnny Johnson", janice = "Jumbo Janice", bigjohn = "Big John" }
			setCard(W.card(gui, ctx, { title = "YOU DIED", h2 = true, text = "Door " .. doorN .. " · " .. names[who] .. " got you." .. (why and ("\n" .. why) or "") .. '\n<font color="#96d2ff">' .. pick(TIPS[who]) .. "</font>",
				buttons = { { "Try again", function() start() end, go = true }, { "Menu", function() showMenu() end } }, small = "Best: Door " .. stats.best }))
		end)
	end
	local function win(fromFriend, who)
		mode = "won"; mouseFree(true); hudF.Visible = false; SFX.stopLoops(); SFX.win()
		stats.best = LAST; stats.wins += 1; stats.coins += P.coins; saveStats()
		if M then
			if not fromFriend then M.send("e", { t = "won" }) end
			setCard(W.card(gui, ctx, { title = "YOU ALL ESCAPED!", h2 = true, text = (fromFriend and (who .. " got through door 100") or "You got through door 100") .. ", so the whole team escapes Big John's Hotel.\nYou found " .. P.coins .. " gold coins.", buttons = M.endButtons(), small = M.host and "" or "Waiting for the host to start again…" }))
			return
		end
		setCard(W.card(gui, ctx, { title = "YOU ESCAPED!", h2 = true, text = "You got through all 100 doors of Big John's Hotel with " .. P.coins .. " gold coins.\nBig John says: come back soon. He means it.",
			buttons = { { "Play again", function() start() end, go = true }, { "Menu", function() showMenu() end } }, small = "Escapes: " .. stats.wins }))
	end

	----------------------------------------------------------------- events
	local function lampsAround(fn) for k = roomI - 2, roomI + 1 do local r = rooms[k]; if r then for _, lp in ipairs(r.lamps) do fn(lp, r) end end end end
	local function startRush(anchor)
		rush = { phase = "flicker", t = rnd(2.6, 3.6), anchor = anchor or roomI }; SFX.rumble()
		shake = 3.2
	end
	local function rushPath()
		local path = {}
		local a = rush.anchor or roomI
		local from = math.max(1, a - 2)
		while from <= a + 1 and not rooms[from] do from += 1 end
		local first = rooms[from]
		if not first then return { V(P.x, 0, P.z + 200) } end
		table.insert(path, V(first.entryX, 0, first.z0 + .5))
		for k = from, a + 1 do
			local r = rooms[k]
			if r then table.insert(path, V(r.cx, 0, (r.z0 + r.z1) / 2)); table.insert(path, V(r.exitX, 0, r.z1 - .3)) end
		end
		return path
	end
	local function rushStep(dt)
		if not rush then return end
		if rush.phase == "flicker" then
			rush.t -= dt
			lampsAround(function(lp) lp.l.Brightness = math.random() < .5 and lp.base or lp.base * .05 end)
			if math.random() < .15 then SFX.buzz() end
			if rush.t <= 0 then
				rush.phase = "run"; rush.path = rushPath(); rush.idx = 1; rush.x, rush.z = rush.path[1].X, rush.path[1].Z
				jeff.show(true); jeff.face("scream"); SFX.rushOn()
			end
		else
			local tgt = rush.path[rush.idx + 1]
			if not tgt then
				jeff.show(false); rush = nil; loopStop("rush")
				-- the lights he ran past are broken now
				lampsAround(function(lp) lp.base = lp.base * .25; lp.l.Brightness = lp.base end)
				hint("He's gone. For now.", 2)
				return
			end
			local dx, dz = tgt.X - rush.x, tgt.Z - rush.z; local d = hypot(dx, dz)
			local step = 26 * dt
			if d <= step then rush.x, rush.z = tgt.X, tgt.Z; rush.idx += 1 else rush.x += dx / d * step; rush.z += dz / d * step end
			local yaw = math.atan2(dx, dz)
			local sw = math.sin(os.clock() * 30)
			jeff.at(B.pos(rush.x, math.abs(sw) * .1, rush.z), yaw); jeff.arms(1.2 + sw * .4, 1.2 - sw * .4); jeff.lean(.5)
			lampsAround(function(lp) lp.l.Brightness = math.random() < .7 and lp.base or 0 end)
			shake = .6; SFX.rushNear(hypot(rush.x - P.x, rush.z - P.z))
			if not P.hidden and math.abs(rush.z - P.z) < 1.6 then die("jeff", "Jeff ran right through the room you were in.") end
		end
	end
	local function startChase(r)
		local back = rooms[roomI - 1] or r
		chase = { x = back.entryX, z = back.z0 - .5, trail = { V(P.x, 0, P.z) }, speed = 4.9, endN = chaseAt(doorN + 1)[2] }
		bigjohn.show(true); bigjohn.face("creepy")
		hint("RUN!", 2); shake = 1.2; SFX.chaseOn()
	end
	local function chaseStep(dt)
		if not chase then return end
		local last = chase.trail[#chase.trail]
		if hypot(last.X - P.x, last.Z - P.z) > .8 then table.insert(chase.trail, V(P.x, 0, P.z)) end
		chase.speed = math.min(5.6, chase.speed + dt * .02)
		local step = chase.speed * dt
		while step > 0 and #chase.trail > 0 do
			local t = chase.trail[1]
			local dx, dz = t.X - chase.x, t.Z - chase.z; local d = hypot(dx, dz)
			if d <= step then chase.x, chase.z = t.X, t.Z; step -= d; table.remove(chase.trail, 1)
			else chase.x += dx / d * step; chase.z += dz / d * step; chase.yaw = math.atan2(dx, dz); step = 0 end
		end
		local dx, dz = P.x - chase.x, P.z - chase.z
		if #chase.trail == 0 then local d = hypot(dx, dz); if d > 0 then chase.x += dx / d * math.min(d, chase.speed * dt); chase.z += dz / d * math.min(d, chase.speed * dt) end chase.yaw = math.atan2(dx, dz) end
		local sw = math.sin(os.clock() * 11)
		chase.stepT = (chase.stepT or 0) - dt; if chase.stepT <= 0 then chase.stepT = .42; SFX.stomp(math.clamp(1 - hypot(P.x - chase.x, P.z - chase.z) / 20, .15, 1)) end
		bigjohn.at(B.pos(chase.x, math.abs(sw) * .08, chase.z), chase.yaw or 0); bigjohn.arms(-1.5 + sw * .3, -1.5 - sw * .3)
		local d = hypot(P.x - chase.x, P.z - chase.z)
		vig.BackgroundTransparency = 1 - math.clamp(1 - d / 14, 0, .9)
		shake = math.max(shake, .2)
		if d < 1.2 then die("bigjohn") end
	end
	local function enterRoom(r)
		if r.jeff and not r.jeffDone then r.jeffDone = true; task.delay(rnd(.6, 2.5), function() if mode == "play" and not rush and not chase and not (M and M.jeffDone[r.i]) then startRush(r.i); if M then M.jeffDone[r.i] = true; M.send("e", { t = "rush", i = r.i }) end end end) end
		if r.kind == "kitchen" and r.oven and not r.ovenStarted then r.ovenStarted = true; if M then M.send("e", { t = "oven", i = r.i }) end hint("Something is ticking in the oven…", 2.5) end
		if r.chase and not chase and doorN >= chaseAt(doorN + 1)[1] - 1 then startChase(r) end
		if r.preChase and not r.eyesHint then r.eyesHint = true; SFX.eyes(); hint("Big John's eyes are on the walls…", 2.5) end
	end
	local function ovenStep(dt)
		for _, r in pairs(rooms) do
			if r.ovenStarted and r.oven then
				r.ovenT -= dt
				r.tickT = (r.tickT or 0) - dt; if r.tickT <= 0 then r.tickT = math.max(.12, r.ovenT / 14 * .8); SFX.tick() end
				r.ovenGlow.Color = Color3.fromRGB(255, 90 + math.floor((math.sin(os.clock() * (16 - r.ovenT)) + 1) * 40), 30)
				if r.ovenT <= 0 then
					r.oven = false; r.ovenGlow.Color = Color3.fromRGB(60, 20, 10); SFX.ding()
					local inside = P.z <= r.z0 and P.z > r.z1
					if inside then
						johnny.show(true); johnny.at(B.pos(r.x0 + 1.4, 0, (r.z0 + r.z1) / 2), math.pi / 2)
						die("johnny", "The oven dinged with you still in the kitchen.")
					else hint("Ding! Good thing you left.", 2) end
				end
			end
		end
	end

	----------------------------------------------------------------- interaction
	local function interactables()
		local list = {}
		for k = roomI - 1, roomI + 1 do
			local r = rooms[k]
			if r then
				for _, wd in ipairs(r.wardrobes) do table.insert(list, { kind = "wardrobe", x = wd.outX, z = wd.z, obj = wd, r = r }) end
				for _, dr in ipairs(r.drawers) do if not dr.opened then table.insert(list, { kind = "drawer", x = dr.x - dr.side * .8, z = dr.z, obj = dr, r = r }) end end
				if r.oven and r.ovenStarted then table.insert(list, { kind = "oven", x = r.ovenKnob.x + .6, z = r.ovenKnob.z, obj = r, r = r }) end
				if r.door.locked then table.insert(list, { kind = "lock", x = r.door.x, z = r.door.z + .9, obj = r, r = r }) end
			end
		end
		if M then
			for _, p in pairs(M.peers) do if p.ghost and not p.alive then table.insert(list, { kind = "revive", x = p.ghost.x, z = p.ghost.z, peer = p }) end end
		end
		return list
	end
	local focus
	local function findFocus()
		if P.hidden then return { kind = "leave" } end
		local best, bd = nil, 1.6
		local fx, fz = -math.sin(P.yaw), -math.cos(P.yaw)
		for _, it in ipairs(interactables()) do
			local dx, dz = it.x - P.x, it.z - P.z; local d = hypot(dx, dz)
			if d < bd and (d < .5 or (dx * fx + dz * fz) / d > .2) then best = it; bd = d end
		end
		return best
	end
	local function interact()
		if mode == "spectate" and M then M.specI += 1 return end
		if mode ~= "play" then return end
		local it = focus; if not it then return end
		if it.kind == "revive" then
			local p = it.peer
			M.send("e", { t = "revive", target = p.id, x = P.x, z = P.z })
			if p.ghost then p.ghost.pj.destroy(); p.ghost = nil end
			SFX.key(); hint("You revived " .. p.name .. "!", 2)
			return
		end
		if it.kind == "leave" then
			SFX.wardrobe()
			local wd = P.hidden; P.hidden = nil; P.x = wd.outX; P.z = wd.z; P.yaw = wd.side < 0 and -math.pi / 2 or math.pi / 2; slits.Visible = false; pinkF.BackgroundTransparency = 1; hideBg.Visible = false
		elseif it.kind == "wardrobe" then
			SFX.wardrobe(); P.hidden = it.obj; P.hideT = 0; janiceT = 7.5 - math.min(3.5, doorN / 28) + rnd(0, 1.5); slits.Visible = true; hideBg.Visible = true
			P.yaw = it.obj.side < 0 and -math.pi / 2 or math.pi / 2; P.pitch = 0
		elseif it.kind == "drawer" then
			local dr = it.obj; dr.opened = true; SFX.drawer()
			if M then M.drawers[it.r.i .. ":" .. dr.idx] = true; M.send("e", { t = "drawer", i = it.r.i, d = dr.idx }) end
			for _, fr in ipairs(dr.fronts) do fr.CFrame = fr.CFrame + Vector3.new(-dr.side * .35 * K, 0, 0) end
			local c = dr.contents or {}
			if c.key then P.keys[it.r.i] = true; keyL.Visible = true; SFX.key(); hint("You found a key.", 2)
			elseif c.coins then P.coins += c.coins; SFX.coin(); hint("+" .. c.coins .. " gold coins", 1.5)
			elseif c.batt then P.batt = math.min(1, P.batt + c.batt); SFX.batt(); hint("Torch batteries", 1.5)
			else hint("Empty.", 1) end
		elseif it.kind == "oven" then
			SFX.knob(); if M then M.ovenOff[it.obj.i] = true; M.send("e", { t = "ovenoff", i = it.obj.i }) end it.obj.oven = false; it.obj.ovenGlow.Color = Color3.fromRGB(60, 20, 10); it.obj.ovenKnob.p.Color = Color3.fromRGB(60, 60, 60); hint("You turned the oven off. Phew.", 2)
		elseif it.kind == "lock" then
			if P.keys[it.r.i] then
				SFX.unlock(); if M then M.unlocked[it.r.i] = true; M.send("e", { t = "unlock", i = it.r.i }) end it.r.door.locked = false; P.keys[it.r.i] = nil; keyL.Visible = false
				if it.r.lockPart then it.r.lockPart:Destroy() end
				hint("Unlocked.", 1)
			else SFX.rattle(); hint("It's locked. The key is in a drawer in this room.", 2.5) end
		end
	end
	local function toggleLight() if P.batt <= 0 and not P.light then hint("The torch is dead.", 1.5) return end P.light = not P.light; SFX.click() end
	W.keys(j, function(k)
		if mode ~= "play" then return end
		if k == "e" then interact() end
		if k == "f" then toggleLight() end
		if k == "escape" or k == "p" then
			mode = "paused"; mouseFree(true)
			setCard(W.card(gui, ctx, { title = "PAUSED", h2 = true, buttons = { { "Resume", function() setCard(nil); mode = "play"; if not UIS.TouchEnabled then mouseFree(false) end end, go = true }, { "Give up", function() showMenu() end } } }))
		end
	end)
	W.touchPad(j, gui, { { "USE", "_use", function(on) if on then interact() end end }, { "TORCH", "_torch", function(on) if on and mode == "play" then toggleLight() end end } })
	local lookTouch
	j:add(UIS.TouchStarted:Connect(function(io, gp) if not gp and io.Position.X > workspace.CurrentCamera.ViewportSize.X * .4 then lookTouch = io end end))
	j:add(UIS.TouchEnded:Connect(function(io) if io == lookTouch then lookTouch = nil end end))
	j:add(UIS.TouchMoved:Connect(function(io) if io == lookTouch and mode == "play" then P.yaw -= io.Delta.X * .006; P.pitch = math.clamp(P.pitch - io.Delta.Y * .006, -1.3, 1.3) end end))

	----------------------------------------------------------------- flow
	function start(s)
		seed = s or math.random(1, 999999)
		SFX.stopLoops(); setCard(nil); clearRooms(); rush = nil; chase = nil; jeffCool = 3
		jeff.show(false); bigjohn.show(false); johnny.show(false); janice.show(false)
		P.x, P.z, P.yaw, P.pitch, P.batt, P.light, P.hidden, P.keys, P.coins = 0, -2, 0, 0, 1, false, nil, {}, 0
		doorN = 0; roomI = 1
		newRoom(1); newRoom(2)
		stats.runs += 1; saveStats()
		mode = "play"; hudF.Visible = true; slits.Visible = false; vig.BackgroundTransparency = 1
		if not UIS.TouchEnabled then mouseFree(false) end
		hint("Get through 100 doors. Walk into a door to open it.", 4); SFX.humOn()
	end
	function showMenu()
		if M then M.leave() end
		seed = math.random(1, 999999)
		SFX.stopLoops(); mode = "menu"; mouseFree(true); hudF.Visible = false; slits.Visible = false; rush = nil; chase = nil
		jeff.show(false); bigjohn.show(false); johnny.show(false); janice.show(false); vig.BackgroundTransparency = 1; pinkF.BackgroundTransparency = 1
		clearRooms(); doorN = 0; roomI = 1; jeffCool = 99; newRoom(1)
		setCard(W.card(gui, ctx, { title = "JOHN'S DOORS", text = "Big John's Hotel has 100 doors. Get through all of them.\nWhen the lights flicker, hide. Don't hog the wardrobe. Don't let the oven ding. And when his eyes are on the walls, run.",
			buttons = { { "Play alone", function() start() end, go = true }, { "With friends · online", function() friendsMenu() end, go = true }, { "Meet the hotel", function()
				setCard(W.card(gui, ctx, { title = "THE HOTEL", h2 = true, text = '<font color="#6fe08f">Jeff</font> rushes through when the lights flicker. Hide in a wardrobe.\n<font color="#ffd04a">Johnny Johnson</font> lives in the ovens. Turn the knob off or leave the kitchen.\n<font color="#ff8ac4">Jumbo Janice</font> wants the wardrobe. Don\'t stay inside too long.\n<font color="#ff6a7f">Big John</font> puts his eyes on the walls before he chases you. Run.\nSome rooms are dark (F for the torch). Locked doors need the key from a drawer in the same room.',
					buttons = { { "Back", function() showMenu() end } } }))
			end }, { "Big John home", function() ctx.back() end, newRow = true } },
			small = "Best: Door " .. stats.best .. " · Escapes: " .. stats.wins .. " · Gold coins found: " .. stats.coins .. "\nKeys: WASD move · mouse to look · E use · F torch · Esc pause." }))
	end


	----------------------------------------------------------------- with friends: up to 4 in a room, through the server's rooms
	-- Everyone builds the same hotel from one seed. Doors, keys, drawers, ovens and Jeff's rushes are shared; each player
	-- has their own Big John chase. If you get caught you watch a friend, and they can walk back and revive you.
	local Players = game:GetService("Players")
	local Look = require(BJ:WaitForChild("JohnLook"))
	local Room = BJ:WaitForChild("Remotes"):WaitForChild("Room")
	local myId = Players.LocalPlayer.UserId
	local plist = UI.label(gui, "", 15, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, UIS.TouchEnabled and 124 or 64), Size = UDim2.fromOffset(260, 0), AutomaticSize = Enum.AutomaticSize.Y, TextXAlignment = Enum.TextXAlignment.Right, FontFace = UI.B, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = .3, ZIndex = 30, Visible = false }); j:add(plist)
	local specL = W.hudText(gui, 22, { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 64), Size = UDim2.new(1, -40, 0, 30), TextWrapped = true, Visible = false, ZIndex = 33 }); j:add(specL)
	local function nameTag(model, text, col)
		local tag = Instance.new("BillboardGui"); tag.Size = UDim2.fromOffset(160, 26); tag.StudsOffsetWorldSpace = V(0, 2.3, 0); tag.AlwaysOnTop = true; tag.MaxDistance = 70; tag.Adornee = model:FindFirstChild("Head") or model.PrimaryPart; tag.Parent = model
		local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundColor3 = col or Color3.new(0, 0, 0); tl.BackgroundTransparency = .35; tl.TextColor3 = Color3.new(1, 1, 1); tl.TextScaled = true; tl.FontFace = UI.B; tl.Text = text; tl.Parent = tag
		Instance.new("UICorner", tl).CornerRadius = UDim.new(0, 8)
		return tl
	end
	local function makePeer(id, name, m)
		local a = type(m.a) == "table" and m.a or {}
		local look = Look.sanitize({ c = a[1], h = a[2], s = a[3] })
		local pj = W.puppet(F, look, 1)
		return { id = id, name = name, look = look, j = pj, tag = nameTag(pj.model, name), x = m.x or 0, z = m.z or 0, tx = m.x or 0, tz = m.z or 0, yaw = 0, tYaw = 0, alive = true, hid = false, ig = false, dn = 1, seen = os.clock(), walk = 0 }
	end
	local function createMP()
		local T = { peers = {}, roster = {}, host = false, code = "----", conns = {}, last = 0, started = false, specI = 1, deadI = 1,
			opened = {}, unlocked = {}, drawers = {}, jeffDone = {}, ovenOff = {} }
		function T.send(kind, obj) Room:FireServer({ t = "pub", k = kind, m = obj }) end
		function T.reset()
			T.opened, T.unlocked, T.drawers, T.jeffDone, T.ovenOff = {}, {}, {}, {}, {}
			for _, p in pairs(T.peers) do p.alive = true; if p.ghost then p.ghost.pj.destroy(); p.ghost = nil end end
		end
		function T.anyAlive() for _, p in pairs(T.peers) do if p.alive and p.ig then return true end end return false end
		function T.recalcHost() T.hostId = T.roster[1] and T.roster[1].id; T.host = T.hostId == myId end
		function T.startGame() if not T.host then return end local s = math.random(1, 999999); T.send("e", { t = "start", seed = s }); T.begin(s) end
		function T.begin(s) T.started = true; T.reset(); specL.Visible = false; start(s) end
		function T.leave()
			Room:FireServer({ t = "leave" })
			for _, c in ipairs(T.conns) do c:Disconnect() end
			for _, p in pairs(T.peers) do p.j.destroy(); if p.ghost then p.ghost.pj.destroy() end end
			T.peers = {}; plist.Visible = false; specL.Visible = false
			if M == T then M = nil end
		end
		function T.endButtons()
			local b = {}
			if T.host then table.insert(b, { "Play again", function() T.startGame() end, go = true }) end
			table.insert(b, { "Leave room", function() showMenu() end })
			return b
		end
		-- a friend who got caught lies where they fell until someone revives them
		function T.ghost(p, x, z)
			if p.ghost then p.ghost.pj.destroy() end
			local pj = W.puppet(F, p.look, 1); pj.face("scream")
			pj.cf(CFrame.new(B.pos(x, .3, z)) * CFrame.Angles(-math.pi / 2, 0, 0))
			nameTag(pj.model, "Revive " .. p.name, Color3.fromRGB(31, 157, 85))
			p.ghost = { pj = pj, x = x, z = z }
		end
		function T.afterDeath()
			chase = nil; bigjohn.show(false); jeff.show(false); johnny.show(false); janice.show(false); vig.BackgroundTransparency = 1
			if T.anyAlive() then
				mode = "spectate"; specL.Visible = true; T.specI = 1; SFX.humOn()
				hint("A friend can walk back and revive you where you fell.", 4)
			else T.wipe() end
		end
		function T.wipe()
			mode = "wiped"; specL.Visible = false; SFX.stopLoops()
			setCard(W.card(gui, ctx, { title = "TEAM WIPED", h2 = true, text = "Big John's Hotel got all of you. Furthest door this run: " .. doorN .. ".", buttons = T.endButtons(), small = T.host and "" or "Waiting for the host to start again…" }))
		end
		function T.target()
			local list = {}
			for _, p in pairs(T.peers) do if p.alive and p.ig then table.insert(list, p) end end
			table.sort(list, function(a, b) return a.id < b.id end)
			if #list == 0 then return nil end
			return list[(T.specI - 1) % #list + 1]
		end
		function T.spectateStep(dt)
			local p = T.target()
			if not p then return end
			specL.Text = "You're down. Watching " .. p.name .. " · " .. (UIS.TouchEnabled and "tap USE" or "E or X") .. " to switch"
			-- keep the rooms around them built, and the room you fell in so you can be revived there
			ensureRooms(p.dn - 2, p.dn + 1)
			for k, rm in pairs(rooms) do
				if not (k >= p.dn - 2 and k <= p.dn + 2) and not (k >= T.deadI - 1 and k <= T.deadI + 1) then rm.f:Destroy(); rooms[k] = nil end
			end
			roomI = p.dn
			for _, rm in pairs(rooms) do
				local d = rm.door
				if math.abs(d.want - d.open) > .001 then
					d.open += (d.want - d.open) * math.min(1, dt * 6)
					local hinge = CFrame.new(B.pos(d.x - DOORW / 2, 1.2, d.z)) * CFrame.Angles(0, -d.open * 1.7, 0)
					d.p.CFrame = hinge * CFrame.new(DOORW / 2 * K, 0, 0); d.knob.CFrame = hinge * CFrame.new((DOORW - .25) * K, -.1 * K, .09 * K)
				end
			end
			rushStep(dt)
			local sx, sz = math.sin(p.yaw), math.cos(p.yaw)
			local eye = toWorld(V(p.x + sx * 2.4, 2.4, p.z + sz * 2.4))
			cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(eye, toWorld(V(p.x, 1.4, p.z))), math.min(1, dt * 8))
		end
		function T.revived(x, z, by)
			x = x or P.x; z = z or P.z
			local i = roomIndexAt(z) or T.deadI
			ensureRooms(i - 2, i + 1); cullRooms(i - 2, LAST)
			roomI = i; P.x, P.z = x, z; P.hidden = nil; P.batt = math.max(P.batt, .5); chase = nil
			bigjohn.show(false); jeff.show(false); johnny.show(false); janice.show(false); vig.BackgroundTransparency = 1
			mode = "play"; setCard(nil); specL.Visible = false; hudF.Visible = true
			if not UIS.TouchEnabled then mouseFree(false) end
			SFX.humOn(); SFX.key(); hint((by or "A friend") .. " revived you!", 3)
		end
		function T.onP(from, name, m)
			local p = T.peers[from]
			if not p then
				local n = 0 for _ in pairs(T.peers) do n += 1 end
				if n >= 3 then return end
				p = makePeer(from, name, m); T.peers[from] = p
				if T.started then hint(name .. " joined.", 2) end
			end
			p.seen = os.clock(); p.tx = tonumber(m.x) or p.tx; p.tz = tonumber(m.z) or p.tz; p.tYaw = tonumber(m.yaw) or 0
			p.alive = m.al == 1; p.hid = m.hd == 1; p.ig = m.ig == 1; p.dn = math.clamp(tonumber(m.dn) or p.dn, 1, LAST)
		end
		function T.onE(from, name, m)
			local p = T.peers[from]
			if m.t == "start" then T.begin(tonumber(m.seed) or 1) return end
			if not T.started then return end
			local i = tonumber(m.i)
			if m.t == "door" and i then
				T.opened[i] = true
				local r = rooms[i]
				if r and r.door.want == 0 then
					r.door.want = 1; if math.abs(r.door.z - P.z) < 25 then SFX.door() end
					if not rooms[i + 1] and i + 1 <= roomI + 2 then ensureRooms(i + 1, i + 1) end
				end
			elseif m.t == "unlock" and i then
				T.unlocked[i] = true
				local r = rooms[i]; if r then r.door.locked = false; if r.lockPart then r.lockPart:Destroy(); r.lockPart = nil end end
			elseif m.t == "drawer" and i then
				local d = tonumber(m.d) or 0
				T.drawers[i .. ":" .. d] = true
				local r = rooms[i]; local dr = r and r.drawers[d]
				if dr and not dr.opened then dr.opened = true; for _, fr in ipairs(dr.fronts) do fr.CFrame = fr.CFrame + Vector3.new(-dr.side * .35 * K, 0, 0) end end
			elseif m.t == "rush" and i then
				T.jeffDone[i] = true; if rooms[i] then rooms[i].jeffDone = true end
				if (mode == "play" or mode == "spectate") and not rush then startRush(i) end
			elseif m.t == "oven" and i then
				local r = rooms[i]; if r and r.oven and not r.ovenStarted then r.ovenStarted = true end
			elseif m.t == "ovenoff" and i then
				T.ovenOff[i] = true
				local r = rooms[i]; if r and r.oven then r.oven = false; r.ovenGlow.Color = Color3.fromRGB(60, 20, 10) end
			elseif m.t == "dead" then
				if p then p.alive = false; T.ghost(p, tonumber(m.x) or p.x, tonumber(m.z) or p.z); hint(p.name .. " got caught. Go back and revive them!", 3) end
				if mode == "spectate" and not T.anyAlive() then T.wipe() end
			elseif m.t == "revive" then
				if m.target == myId and mode == "spectate" then T.revived(tonumber(m.x), tonumber(m.z), name) end
			elseif m.t == "won" then
				if mode == "play" or mode == "spectate" then win(true, name) end
			end
		end
		function T.tick(dt)
			local now = os.clock()
			if T.started and now - T.last > .1 then
				T.last = now
				local lk = W.myLook()
				T.send("p", { a = { lk.c, lk.h, lk.s }, x = math.floor(P.x * 100) / 100, z = math.floor(P.z * 100) / 100, yaw = math.floor(P.yaw * 100) / 100,
					al = mode == "play" and 1 or 0, hd = P.hidden and 1 or 0, ig = (mode == "play" or mode == "spectate") and 1 or 0, dn = roomI })
			end
			local lines = {}
			for id, p in pairs(T.peers) do
				if now - p.seen > 6 then
					p.j.destroy(); if p.ghost then p.ghost.pj.destroy() end
					T.peers[id] = nil; hint(p.name .. " left.", 2)
					if mode == "spectate" and not T.anyAlive() then T.wipe() end
				else
					local ox, oz = p.x, p.z
					p.x += (p.tx - p.x) * math.min(1, dt * 10); p.z += (p.tz - p.z) * math.min(1, dt * 10)
					local a = p.tYaw - p.yaw
					while a > math.pi do a -= 2 * math.pi end
					while a < -math.pi do a += 2 * math.pi end
					p.yaw += a * math.min(1, dt * 10)
					local sp = math.sqrt((p.x - ox) ^ 2 + (p.z - oz) ^ 2) / math.max(dt, 1e-3)
					p.walk += sp * dt * 2.2
					local sw = sp > .5 and math.sin(p.walk) * .7 or 0
					p.j.at(B.pos(p.x, 0, p.z), p.yaw + math.pi); p.j.arms(sw, -sw)
					p.j.show(p.alive and p.ig and not p.hid and rooms[p.dn] ~= nil)
					if p.alive and p.ghost then p.ghost.pj.destroy(); p.ghost = nil end
					table.insert(lines, p.name .. (p.alive and (" · door " .. string.format("%04d", math.max(1, p.dn))) or " · needs a revive"))
				end
			end
			plist.Text = table.concat(lines, "\n")
			plist.Visible = T.started and #lines > 0 and (mode == "play" or mode == "spectate")
		end
		table.insert(T.conns, Room.OnClientEvent:Connect(function(from, name, kind, m)
			if type(m) ~= "table" or M ~= T then return end
			if kind == "sys" then
				if m.t == "joined" then T.code = m.code; T.lobby()
				elseif m.t == "joinFail" then hint(m.why or "Couldn't join.", 3); showMenu()
				elseif m.t == "roster" then T.roster = m.list or {}; T.recalcHost(); if T.lobbyRefresh then T.lobbyRefresh() end end
			elseif kind == "p" then T.onP(from, name, m)
			elseif kind == "e" then T.onE(from, name, m) end
		end))
		function T.lobby()
			local c, parts = W.card(gui, ctx, { title = "ROOM " .. T.code, h2 = true, text = "Tell your friends this code. They join from With friends → Join room.",
				buttons = { { "Start", function() if T.host then T.startGame() else hint("Only the host can start.", 2) end end, go = true }, { "Leave", function() showMenu() end } } })
			setCard(c)
			local listL = UI.label(parts.text.Parent, "", 16, { LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, FontFace = UI.B, TextColor3 = Color3.new(1, 1, 1), ZIndex = 42 })
			function T.lobbyRefresh()
				if not listL.Parent then return end
				local names = {}
				for k, r in ipairs(T.roster) do table.insert(names, r.name .. (k == 1 and " (host)" or "")) end
				listL.Text = table.concat(names, "\n") .. "\n" .. #T.roster .. "/4 players" .. (T.host and "" or "\nWaiting for the host to start…")
			end
			T.lobbyRefresh()
		end
		return T
	end
	local function openRoom(how, code)
		if M then M.leave() end
		M = createMP()
		setCard(W.card(gui, ctx, { title = "Connecting…", h2 = true }))
		if how == "quick" then Room:FireServer({ t = "quick", game = "doors" })
		elseif how == "create" then Room:FireServer({ t = "create", game = "doors", public = false })
		else Room:FireServer({ t = "join", game = "doors", code = code }) end
	end
	function friendsMenu()
		local c, parts = W.card(gui, ctx, { title = "WITH FRIENDS", h2 = true, text = "Up to 4 players in the same hotel. Doors, keys and drawers are shared, and Jeff comes for everyone. If someone gets caught, walk back and revive them.",
			buttons = { { "Quick play", function() openRoom("quick") end, go = true }, { "Create room", function() openRoom("create") end, go = true }, { "Back", function() showMenu() end, newRow = true } },
			small = "Playing as " .. Players.LocalPlayer.DisplayName })
		setCard(c)
		local row = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, LayoutOrder = 50, ZIndex = 42 }, parts.text.Parent)
		UI.list(row, Enum.FillDirection.Horizontal, 8)
		local box = UI.new("TextBox", { PlaceholderText = "CODE", Text = "", FontFace = UI.H, TextSize = 20, TextColor3 = UI.INK, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(120, 44), ClearTextOnFocus = false, ZIndex = 43, Selectable = true }, row)
		UI.corner(box, 10)
		box:GetPropertyChangedSignal("Text"):Connect(function() local t = box.Text:upper():gsub("[^A-Z0-9]", ""):sub(1, 4); if t ~= box.Text then box.Text = t end end)
		local jb = UI.new("TextButton", { Text = "Join room", FontFace = UI.H, TextSize = 16, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .5, Size = UDim2.fromOffset(130, 44), ZIndex = 43, Selectable = true }, row)
		UI.corner(jb, 12); UI.stroke(jb, Color3.new(1, 1, 1), 2).Transparency = .5; UI.ring(jb, 12)
		jb.Activated:Connect(function() if #box.Text == 4 then openRoom("join", box.Text) else hint("Room codes are 4 letters.", 2) end end)
	end
	j:add(function() if M then M.leave() end end)

	----------------------------------------------------------------- loop
	local real = W.body(j); real.setHidden(true)
	local PR = .3
	local menuA, t = 0, 0
	W.loop(j, function(dt)
		dt = math.min(.05, dt); t += dt
		real.set(O + V(0, -200, 0), 0)
		if mode == "menu" then
			menuA += dt * .1
			local r = rooms[1]
			if r then cam.CFrame = CFrame.lookAt(toWorld(V(r.cx + math.sin(menuA) * 3, 1.7, r.z0 - 7 + math.cos(menuA) * 3)), toWorld(V(r.cx + 4.5, 1.8, r.z0 - 4))) end
			return
		end
		if M then M.tick(dt) end
		if mode == "spectate" and M then M.spectateStep(dt) return end
		if mode ~= "play" then return end
		-- look
		local rx, ry = W.rstick(); P.yaw -= rx * 2.6 * dt; P.pitch = math.clamp(P.pitch + ry * 2 * dt, -1.3, 1.3)
		if UIS.MouseBehavior == Enum.MouseBehavior.LockCenter then local md = UIS:GetMouseDelta(); P.yaw -= md.X * .0022; P.pitch = math.clamp(P.pitch - md.Y * .0022, -1.3, 1.3) end
		if W.held("arrowleft") then P.yaw += 2.2 * dt end
		if W.held("arrowright") then P.yaw -= 2.2 * dt end
		local cur, ci = roomAt(P.z)
		if not P.hidden then
			local f = (W.held("w") or W.held("arrowup")) and 1 or (W.held("s") or W.held("arrowdown")) and -1 or 0
			local r = (W.held("d") and 1 or 0) - (W.held("a") and 1 or 0)
			local sf, sr = W.stick(); if sf ~= 0 or sr ~= 0 then f, r = sf, sr end
			local sp = chase and 5.8 or 4.4
			local l = math.min(1, hypot(f, r)); local n = hypot(f, r); if n == 0 then n = 1 end
			local sx, cz = math.sin(P.yaw), math.cos(P.yaw)
			local mx, mz = (-f * sx + r * cz) / n * l, (-f * cz - r * sx) / n * l
			P.x += mx * sp * dt; P.z += mz * sp * dt
			if l > .1 then local was = math.sin(P.bob); P.bob += dt * sp * 2.2; if was < 0 and math.sin(P.bob) >= 0 then SFX.step(chase ~= nil) end end
			P.ambT = (P.ambT or 10) - dt; if P.ambT <= 0 then P.ambT = 10 + math.random() * 12; SFX.creak() end
			-- doors open when you walk up to them
			for k = roomI - 1, roomI + 1 do
				local rm = rooms[k]
				if rm and rm.door.open < .05 and rm.door.want == 0 and hypot(P.x - rm.door.x, P.z - rm.door.z) < 1.5 then
					if rm.door.locked then SFX.rattle(); if not rm.lockHint then rm.lockHint = true; hint("It's locked. The key is in a drawer in this room.", 2.5) end
					elseif not (rm.n + 1 == LAST and false) then
						rm.door.want = 1; SFX.door(); if M then M.opened[k] = true; M.send("e", { t = "door", i = k }) end
						if not rooms[k + 1] and rm.n + 1 < LAST then newRoom(k + 1) end
					end
				end
			end
			-- collide with the walls and furniture of the rooms around you
			for _ = 1, 2 do
				for k = roomI - 1, roomI + 1 do
					local rm = rooms[k]
					if rm then
						for _, b in ipairs(rm.boxes) do
							if not (b.door and rm.door.open > .6) then
								local nx, nz = math.clamp(P.x, b.x0, b.x1), math.clamp(P.z, b.z0, b.z1)
								local dx, dz = P.x - nx, P.z - nz; local d = hypot(dx, dz)
								if d < PR then if d < 1e-5 then P.z += PR else P.x = nx + dx / d * PR; P.z = nz + dz / d * PR end end
							end
						end
					end
				end
			end
		else
			P.hideT += dt
			local k = P.hideT / janiceT
			hideFill.Size = UDim2.fromScale(math.min(1, k), 1)
			pinkF.BackgroundTransparency = 1 - math.clamp((k - .6) * .6, 0, .3)
			if k > .6 then P.gigT = (P.gigT or 0) - dt; if P.gigT <= 0 then P.gigT = 1.4 - k; SFX.giggle() end end
			if k >= 1 then
				local wd = P.hidden
				P.hidden = nil; slits.Visible = false; hideBg.Visible = false; pinkF.BackgroundTransparency = 1
				P.x = wd.outX; P.z = wd.z
				janice.show(true); janice.at(B.pos(wd.outX - wd.side * .9, 0, wd.z), wd.side < 0 and -math.pi / 2 or math.pi / 2); janice.arms(-1.5, -1.5)
				task.delay(1.5, function() janice.show(false) end)
				SFX.janice(); hint("Jumbo Janice wanted the wardrobe.", 2.5)
				shake = .8
				if rush and rush.phase == "run" and hypot(rush.x - P.x, rush.z - P.z) < 12 then task.delay(.05, function() end) end
			end
		end
		-- which room are you in, and which door have you passed?
		cur, ci = roomAt(P.z)
		if ci and ci ~= roomI then
			if ci > roomI then
				roomI = ci
				local passed = cur.n
				if passed > doorN then doorN = passed end
				enterRoom(cur)
				cullRooms(roomI - 2, LAST)
				-- during a chase, the next door is already open
				if cur.chase then cur.door.want = 1; SFX.door(); if not rooms[ci + 1] and cur.n + 1 < LAST then newRoom(ci + 1) end end
				if chase and doorN > chase.endN then
					chase = nil; bigjohn.show(false); vig.BackgroundTransparency = 1; loopStop("chase")
					local back = rooms[ci - 1]; if back then back.door.want = 0; SFX.slam() end
					hint("The door slammed behind you. You lost him.", 3)
				end
			else roomI = ci end
		end
		-- the last door
		local lastR = rooms[roomI]
		if lastR and lastR.kind == "final" and P.z < lastR.z1 + .6 and math.abs(P.x - lastR.exitX) < 1 and lastR.door.open > .5 then return win() end
		-- doors swing
		for _, rm in pairs(rooms) do
			local d = rm.door
			if math.abs(d.want - d.open) > .001 then
				d.open += (d.want - d.open) * math.min(1, dt * 6)
				local hinge = CFrame.new(B.pos(d.x - DOORW / 2, 1.2, d.z)) * CFrame.Angles(0, -d.open * 1.7, 0)
				d.p.CFrame = hinge * CFrame.new(DOORW / 2 * K, 0, 0)
				d.knob.CFrame = hinge * CFrame.new((DOORW - .25) * K, -.1 * K, .09 * K)
			end
		end
		rushStep(dt); chaseStep(dt); ovenStep(dt)
		if not rush then for k = roomI - 1, roomI + 1 do local rm = rooms[k]; if rm then for _, lp in ipairs(rm.lamps) do lp.l.Brightness = lp.base * (math.random() < .005 and .3 or 1) end end end end
		-- torch
		if P.light then P.batt = math.max(0, P.batt - dt / 120); if P.batt <= 0 then P.light = false; hint("The torch is dead.", 1.5) end end
		torch.Brightness = P.light and 2.5 or 0
		battBg.Visible = P.light or P.batt < 1; battFill.Size = UDim2.fromScale(P.batt, 1)
		-- HUD
		doorL.Text = "Door " .. string.format("%04d", math.max(1, doorN + 1))
		sliceL.Text = P.coins .. " gold coins"
		focus = findFocus()
		local key = UIS.TouchEnabled and "USE" or (UIS:GetLastInputType().Name:find("Gamepad") and "X" or "E")
		if focus then
			promptL.Visible = true
			promptL.Text = key .. "  " .. (focus.kind == "revive" and ("Revive " .. focus.peer.name) or focus.kind == "leave" and "Get out" or focus.kind == "wardrobe" and "Hide" or focus.kind == "drawer" and "Search" or focus.kind == "oven" and "Turn the oven off" or (P.keys[focus.r.i] and "Unlock" or "Locked"))
		else promptL.Visible = false end
		-- camera
		shake = math.max(0, shake - dt)
		local sh = math.min(1, shake) * .06
		local bob = (not P.hidden and math.sin(P.bob) * .035) or 0
		local cx, cz, cy = P.x, P.z, 1.6 + bob
		if P.hidden then cx = P.hidden.x - P.hidden.side * .25; cz = P.hidden.z; cy = 1.55 end
		cam.CFrame = CFrame.new(toWorld(V(cx + (math.random() - .5) * sh, cy + (math.random() - .5) * sh, cz))) * CFrame.fromEulerAnglesYXZ(P.pitch, P.yaw, (math.random() - .5) * sh * .5)
		torchPart.CFrame = cam.CFrame * CFrame.new(.15 * K, -.12 * K, 0)
	end, .05)
	showMenu()
	return { stop = function() j:clean() end, debug = { start = start, P = P, rooms = rooms, interact = interact, startRush = startRush, state = function() return { mode = mode, door = doorN, room = roomI, rush = rush and rush.phase, chase = chase ~= nil, hidden = P.hidden ~= nil, x = P.x, z = P.z } end } }
end
