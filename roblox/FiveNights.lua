-- 5 Nights at John's: a port of the website's five-nights/game.js and models.js. Same pizzeria (rooms, walls with door gaps,
-- stage, tables, posters, kitchen, backstage heads, party room, office), same coloured point lights, same four animatronics
-- with their paths, AI levels per night, timers, Jeff's curtain, power use, doors, lights, cameras, phone calls, power-out
-- music box, jump scares, hallucinations and the menu scene. All characters are the site's own crew.
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Z = require(BJ:WaitForChild("Zone"))
local W = require(BJ:WaitForChild("Web3D"))
local Snd = require(BJ:WaitForChild("Snd"))
local tone, noise = Snd.tone, Snd.noise
local Tex = require(BJ:WaitForChild("Tex3D"))

local V = Vector3.new
local MONO = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Regular)

return function(gui, ctx)
	local UI, LS = ctx.UI, ctx.LS
	local j = Z.janitor()
	ctx.lock(true)
	local S = W.K
	local O = Z.origin("FiveNights")
	local F = Instance.new("Folder"); F.Name = "FiveNights"; F.Parent = workspace; j:add(F)
	local B = W.builder(F, O, S)
	local function toWorld(p) return O + p * S end
	W.lights(j, { fog = { 0x020102, 6, 30 }, S = S, amb = { 0x6a6080, .35 }, hemi = { 0x8890ff, 0x201010, .25 } })
	local C = W.camera(j, 72)
	local save = LS.get("bj_5n2", nil) or { night = 1, stars = 0, soft = false }
	-- game.js sounds: its own tone() fades in over 10 ms
	local function tone(f1, f2, dur, type, vol, pan, delay)
		if not Snd.on then return end
		local t = Snd.now() + (delay or 0)
		local o, g = Snd.osc(type or "sine"), Snd.gain(0)
		o.frequency:setValueAtTime(f1, t); o.frequency:exponentialRampToValueAtTime(math.max(20, f2), t + dur)
		g.gain:setValueAtTime(.0001, t); g.gain:exponentialRampToValueAtTime(vol or .15, t + .01); g.gain:exponentialRampToValueAtTime(.0001, t + dur)
		Snd.connect(o, g); o:start(t); o:stop(t + dur + .05)
	end
	local function noise(dur, vol, lp) Snd.noise(dur, vol, lp or 2000) end
	local SFX = {
		door = function() noise(.3, .55, 500); tone(90, 40, .3, "sine", .45) end, light = function() tone(120, 120, .08, "square", .03) end, cam = function() noise(.12, .12, 4000); tone(1800, 1200, .05, "square", .03) end,
		step = function() noise(.09, .25, 260); task.delay(.42, function() noise(.09, .2, 260) end) end, clank = function() tone(800, 600, .25, "triangle", .06); noise(.1, .1, 3000) end,
		bang = function() for i = 0, 2 do task.delay(i * .26, function() W.rumble(.5, .15); noise(.2, .8, 600); tone(70, 40, .2, "sine", .6) end) end end,
		scare = function() W.rumble(save.soft and .3 or 1, .7); if save.soft then tone(500, 200, .5, "square", .12) return end noise(1.3, 1, 7000); tone(900, 110, 1.2, "sawtooth", .4); tone(1350, 180, 1.1, "square", .2); tone(60, 40, 1, "sine", .6) end,
		chime = function() for i, f in ipairs({ 523, 659, 784, 1047, 784, 1047 }) do tone(f, f, .9, "triangle", .18, 0, (i - 1) * .32) end end,
		out = function() tone(220, 30, 1.6, "sawtooth", .25) end,
		musicBox = function() for i, f in ipairs({ 784, 659, 523, 659, 784, 784, 784, 698, 659, 587, 659, 523 }) do tone(f, f * .995, .5, "triangle", .07, -.7, (i - 1) * .38) end end,
		laugh = function() for _, d in ipairs({ 0, .18, .36 }) do tone(300, 170, .16, "square", .05, 0, d) end end,
	}
	local hum
	local SND = { drone = nil, whirr = {}, next = 8, beat = 0, revealed = {} }
	local function droneOn()
		if SND.drone or not Snd.on then return end
		local g = Snd.gain(0); local lp = Snd.filter("lowpass", 260)
		local lfo, lg = Snd.osc("sine", .07), Snd.gain(120); lp.frequency:addMod(lfo, lg); lfo:start()
		local os_ = {}
		for i, f in ipairs({ 55, 55.6, 82.4 }) do local o = Snd.osc(i == 3 and "sine" or "sawtooth", f); Snd.connect(o, lp, g); o:start(); os_[i] = o end
		local ns, bp, ng = Snd.buffer(3, nil, true), Snd.filter("bandpass", 500, .6), Snd.gain(.25); Snd.connect(ns, bp, ng, g); ns:start()
		SND.drone = { g = g, os = os_, lfo = lfo, ns = ns }
		for _, side in ipairs({ "L", "R" }) do
			local o, f, gg, m, mg = Snd.osc("square", side == "L" and 92 or 104), Snd.filter("bandpass", 900, 3), Snd.gain(0), Snd.osc("sine", 7), Snd.gain(60)
			o.frequency:addMod(m, mg); Snd.connect(o, f, gg); o:start(); m:start(); SND.whirr[side] = { o = o, m = m, gg = gg }
		end
	end
	local function droneOff()
		local d = SND.drone; if not d then return end
		for _, o in ipairs(d.os) do o:stop() end d.ns:stop()
		for _, w in pairs(SND.whirr) do w.o:stop() end
		SND.drone = nil; SND.whirr = {}
	end
	local function startHum()
		droneOn(); if hum or not Snd.on then return end
		local o, g, o2 = Snd.osc("sawtooth", 60), Snd.gain(.014), Snd.osc("sine", 43)
		Snd.connect(o, g); Snd.connect(o2, g); o:start(); o2:start(); hum = { o = o, o2 = o2, g = g }
	end
	local function stopHum() droneOff(); if hum then hum.o:stop(); hum.o2:stop(); hum = nil end end
	j:add(stopHum)
	local AMBIENT = {
		function() tone(160, 95, 1.6, "sawtooth", .025); noise(1.2, .05, 300) end,
		function() noise(.15, .25, 900); task.delay(.18, function() noise(.25, .18, 500) end) end,
		function() for i, f in ipairs({ 784, 659, 523, 659 }) do tone(f, f * .97, .6, "triangle", .025, 0, (i - 1) * .5) end end,
		function()
			if not Snd.on then return end
			local s = Snd.buffer(1.4, function(k) return math.sin(k * math.pi) * (.5 + .5 * math.sin(k * 1.4 * 48000 / 900)) end)
			local f, g = Snd.filter("bandpass", 1800, 4), Snd.gain(.25); Snd.connect(s, f, g); s:start()
		end,
		function() for i = 0, 3 do task.delay(i * .52, function() noise(.08, .15, 220) end) end end,
		function() tone(55, 30, 2.2, "sine", .3) end,
	}
	local function heartbeat(v) tone(70, 40, .12, "sine", .5 * v); task.delay(.17, function() tone(62, 38, .14, "sine", .4 * v) end) end
	local function rnd(n) return math.random(0, n - 1) end

	----------------------------------------------------------------- the pizzeria (models.js buildPizzeria)
	local H = 3.2
	local floor = B.box(0, -.05, -14, 60, .1, 60, 0xffffff); B.tex(floor, "fn_floor", { Enum.NormalId.Top }, { 30, 30 })
	B.box(0, H + .05, -14, 60, .1, 60, 0x1a1618)
	local function wall(x1, z1, x2, z2, gaps, h, gh)
		gaps = gaps or {}; h = h or H; gh = gh or 2.5
		local alongX = z1 == z2
		local a = alongX and math.min(x1, x2) or math.min(z1, z2)
		local b = alongX and math.max(x1, x2) or math.max(z1, z2)
		table.sort(gaps, function(p, q) return p[1] < q[1] end)
		local segs, cur = {}, a
		for _, g in ipairs(gaps) do
			if g[1] > cur then table.insert(segs, { cur, g[1], 0, h }) end
			table.insert(segs, { g[1], g[2], gh, h }); cur = g[2]
		end
		if cur < b then table.insert(segs, { cur, b, 0, h }) end
		for _, s in ipairs(segs) do
			local len, hh = s[2] - s[1], s[4] - s[3]
			if len > 0 and hh > 0 then
				local p
				if alongX then p = B.box((s[1] + s[2]) / 2, s[3] + hh / 2, z1, len, hh, .2, 0xffffff); B.tex(p, "fn_wall", { Enum.NormalId.Front, Enum.NormalId.Back }, { math.max(1, math.floor(len / 2.5 + .5)), 1 })
				else p = B.box(x1, s[3] + hh / 2, (s[1] + s[2]) / 2, .2, hh, len, 0xffffff); B.tex(p, "fn_wall", { Enum.NormalId.Left, Enum.NormalId.Right }, { math.max(1, math.floor(len / 2.5 + .5)), 1 }) end
			end
		end
	end
	wall(-3, -2, 3, -2, { { -1.2, 1.2 } }, H, 1.1)
	wall(-3, 3, 3, 3); wall(-3, -2, -3, 3, { { -.9, .9 } }); wall(3, -2, 3, 3, { { -.9, .9 } })
	wall(-6, -14, -6, 3); wall(-6, 3, -3, 3); wall(-3, -14, -3, -2)
	wall(6, -14, 6, 3); wall(3, 3, 6, 3); wall(3, -14, 3, -2)
	wall(-10, -14, 10, -14, { { -6, -3 }, { 3, 6 } }); wall(-10, -30, 10, -30)
	wall(-10, -30, -10, -14, { { -28, -24.5 }, { -19, -15.5 } }); wall(10, -30, 10, -14, { { -28, -24.5 } })
	wall(-18, -30, -10, -30); wall(-18, -30, -18, -22); wall(-18, -22, -10, -22)
	wall(-18, -21, -10, -21); wall(-18, -21, -18, -13); wall(-18, -13, -10, -13)
	wall(10, -30, 18, -30); wall(18, -30, 18, -22); wall(10, -22, 18, -22)
	local function add(x, y, z, w, h, d, col, props) return B.box(x, y, z, w, h, d, col, props) end
	local function plane(x, y, z, w, h, ry, tex, face)
		local p = B.box(x, y, z, w, h, .02, 0xffffff, { Transparency = 1 })
		p.CFrame = CFrame.new(B.pos(x, y, z)) * CFrame.Angles(0, ry or 0, 0)
		B.decal(p, tex, face or Enum.NormalId.Back)
		return p
	end
	-- stage
	add(0, .4, -28, 12, .8, 4, 0x5a3d2a); add(0, .82, -28, 12.4, .12, 4.2, 0x2a1a10)
	for _, sx in ipairs({ -1, 1 }) do for i = 0, 4 do add(sx * (6.3 - i * .35), 1.6, -29.6 + i * .05, .4, 3.2, .3, 0x8a0d1e) end end
	add(0, 2.9, -29.5, 12, .6, .3, 0x8a0d1e)
	plane(0, 2.3, -29.8, 6, 1.2, 0, "fn_sign")
	for _, x in ipairs({ -4, 0, 4 }) do B.cyl(x, 2.9, -26.5, .05, .5, 0x3c3d42) end
	-- dining tables
	local hatCols = { 0xff3d7f, 0x3dd1ff, 0xffd23f, 0x7cff6b }
	for r = 0, 2 do for _, x in ipairs({ -6, 0, 6 }) do
		local z = -24 + r * 3.2
		add(x, .78, z, 3.6, .08, 1.3, 0xeeeeee); add(x, .38, z, 3.4, .76, .1, 0x3e2a1d)
		for k = 0, 3 do
			local px = x - 1.3 + k * .86
			B.cyl(px, .83, z + .35, .16, .02, 0xffffff)
			local ph = B.cyl(px, .94, z - .3, .06, .22, hatCols[(k + r) % 4 + 1]); ph.CFrame = ph.CFrame * CFrame.Angles((math.random() - .5) * .8, 0, 0)
		end
		for _, sz in ipairs({ -1, 1 }) do add(x, .22, z + sz * 1.0, 3.4, .45, .4, 0x8a1b2b) end
	end end
	-- posters and drawings
	plane(-9.88, 1.7, -17, 1.4, 1.9, math.pi / 2, "fn_p1")
	plane(9.88, 1.7, -17, 1.4, 1.9, -math.pi / 2, "fn_p2")
	plane(-5.88, 1.7, -8, 1.4, 1.9, math.pi / 2, "fn_p3")
	plane(5.88, 1.7, -8, 1.4, 1.9, -math.pi / 2, "fn_p4")
	for i = 0, 5 do local d = plane(-3.12, 1.4 + (i % 2) * .5, -6 - i * .9, .5, .4, -math.pi / 2, "fn_d" .. (i + 1)); d.CFrame = d.CFrame * CFrame.Angles(0, 0, (math.random() - .5) * .2) end
	-- kitchen
	for i = 0, 2 do add(11.8 + i * 2.6, .47, -29.4, 2.4, .95, .8, 0x7d8088) end
	add(16.8, .8, -25, 2, 1.6, 1, 0x333333)
	local ovenGlow = add(16.29, .8, -25, .02, .5, 1.2, 0xff6a1a, { Material = Enum.Material.Neon })
	for i = 0, 5 do add(12 + math.random() * 2, .98 + i * .06, -24 + math.random() * .2, .6, .06, .6, 0xd9c39a) end
	-- backstage shelves with spare heads
	for s = 0, 2 do add(-14, .6 + s * .9, -29.4, 5, .08, .9, 0x3e2a1d) end
	local kinds = { "bj", "party", "chef", "cowboy" }
	for s = 0, 2 do for i = 0, 4 do
		local k = kinds[(s + i) % 4 + 1]; local col = W.CREW[k].c
		local h = add(-16 + i * 1, .85 + s * .9 + .18, -29.2, .78 * .55, .66 * .55, .7 * .55, Color3.fromHex(col))
		h.CFrame = h.CFrame * CFrame.Angles(0, (math.random() - .5) * .5, 0)
		local face = Tex.FACE[col:sub(2)]; if face then local dcl = Instance.new("Decal"); dcl.Texture = math.random() < .5 and face.creepy or face.normal; dcl.Face = Enum.NormalId.Back; dcl.Parent = h end
	end end
	add(-11.5, .45, -24, 1.6, .9, 1.6, 0x3e2a1d)
	-- party room
	add(-16, .25, -17, 4, .5, 3, 0x5a3d2a)
	local curtL = add(-17, 1.8, -15.6, 2.1, 2.6, .15, 0x4b1f6b)
	local curtR = add(-15, 1.8, -15.6, 2.1, 2.6, .15, 0x4b1f6b)
	plane(-16, 3.0, -15.5, 1.8, .7, 0, "fn_sorry")
	for _ = 1, 10 do local st = add(-17.8 + math.random() * 7.6, 2.4 + math.random() * .6, -20.8 + math.random() * .1, .17, .17, .17, 0xffd23f); st.CFrame = st.CFrame * CFrame.Angles(.78, .78, 0) end
	-- office
	add(0, .9, -.9, 3.2, .08, 1.1, 0x5a3d2a); add(0, .45, -1.4, 3.1, .86, .1, 0x3e2a1d)
	add(-.8, 1.22, -1.1, .8, .55, .45, 0x222222); local screen = add(-.8, 1.24, -.87, .66, .42, .02, Color3.fromRGB(12, 42, 26), { Material = Enum.Material.Neon })
	add(-.15, 1.16, -1.15, .6, .45, .4, 0x222222)
	B.cyl(.9, .98, -1, .12, .08, 0x2a2a2a); B.cyl(.9, 1.15, -1, .025, .35, 0x2a2a2a)
	local blades = {}
	for i = 0, 2 do table.insert(blades, add(.9, 1.38, -.95, .05, .19, .01, 0x777777)) end
	local ring = B.cyl(.9, 1.38, -.95, .22, .02, 0x555555, { Transparency = .6 }); ring.CFrame = CFrame.new(B.pos(.9, 1.38, -.95)) * CFrame.Angles(0, math.pi / 2, 0)
	local tray = add(.3, .97, -.7, .5, .06, .5, 0xd9c39a); tray.CFrame = tray.CFrame * CFrame.Angles(0, .3, 0)
	B.cyl(1.35, 1.02, -.7, .05, .16, 0xc8102e)
	plane(-2.2, 1.9, -1.88, 1, 1.35, 0, "fn_p5")
	plane(2.2, 1.9, -1.88, .9, 1.2, 0, "fn_p6")
	add(0, 1.8, -2.09, 2.4, 1.4, .02, 0x05080a, { Transparency = .2 })
	local doorL = add(-2.92, 3.7, 0, .12, 2.5, 1.85, 0xffffff); B.tex(doorL, "fn_shutter", { Enum.NormalId.Left, Enum.NormalId.Right }, { 1, 1 })
	local doorR = add(2.92, 3.7, 0, .12, 2.5, 1.85, 0xffffff); B.tex(doorR, "fn_shutter", { Enum.NormalId.Left, Enum.NormalId.Right }, { 1, 1 })
	-- atmosphere: cobwebs, scratches, banner, balloons, lamps
	for _, w in ipairs({ { -2.85, 3.05, 2.85, math.pi / 2 }, { 2.85, 3.05, -1.85, -math.pi / 2 }, { -5.85, 3.05, -13.8, math.pi / 2 }, { 9.85, 3.05, -29.8, -math.pi / 2 }, { -9.85, 3.05, -29.8, math.pi / 2 }, { -17.8, 3.05, -21.2, math.pi / 2 } }) do plane(w[1], w[2], w[3], .9, .9, w[4], "fn_web") end
	for _, s in ipairs({ -1, 1 }) do plane(s * 3.11, 1.5, -1.3, .5, 1, -s * math.pi / 2, "fn_scratch") end
	plane(0, 2.7, -14.25, 8, 1, 0, "fn_bday")
	for _, b in ipairs({ { -16.8, -14.2, 0xff3d7f, false }, { -15.6, -13.8, 0x3dd1ff, false }, { -2, -15.2, 0xffd23f, true }, { 7.5, -27, 0xc8102e, false }, { -4.4, -3.5, 0xc8102e, true } }) do
		local y = b[4] and .5 or 2.7
		local p = B.box(b[1], y, b[2], .48, b[4] and .36 or .55, .48, b[3], { Shape = Enum.PartType.Ball, Reflectance = .1 }); p.Size = V(.48, .48, .48) * S
		B.cyl(b[1], b[4] and .25 or 1.9, b[2], .004, b[4] and .5 or 1.6, 0xdddddd)
	end
	local lamps = {}
	local function lamp(x, z, light, col)
		B.cyl(x, 3.2 - .25, z, .01, .5, 0x111111)
		B.cyl(x, 3.2 - .58, z, .28, .22, 0x2b2b2b)
		local bulb = B.ball(x, 3.2 - .66, z, .07, col, { Material = Enum.Material.Neon })
		table.insert(lamps, { bulb = bulb, light = light })
	end
	lamp(-6, -21, "dining", 0xd8e0ff); lamp(0, -21, "dining", 0xd8e0ff); lamp(6, -21, "dining", 0xd8e0ff); lamp(-4.5, -9, "wh", 0xb0b8d0); lamp(4.5, -9, "eh", 0xb0b8d0); lamp(0, .4, "office", 0xffd9a0)

	-- point lights (game.js L)
	local function pl(c, i, x, y, z, d)
		local a = B.box(x, y, z, .02, .02, .02, 0, { Transparency = 1 })
		local l = Instance.new("PointLight"); l.Color = W.hex(c); l.Range = math.min(60, (d or 14) * S); l.Brightness = i * .32; l.Shadows = false; l.Parent = a
		return l
	end
	local L = {
		office = pl(0xffd9a0, 7, 0, 2.8, .4, 9), dining = pl(0xd8e0ff, 5, 0, 3, -21, 18), stage = pl(0xffb0b0, 11, 0, 3.1, -25, 11),
		backstage = pl(0xa0a8ff, 3, -14, 3, -26, 9), kitchen = pl(0xfff0c0, 4, 14, 3, -26, 10), party = pl(0xd0a0ff, 5, -13, 3, -16, 9),
		wh = pl(0xb0b8d0, 1.6, -4.5, 3, -9, 8), eh = pl(0xb0b8d0, 1.6, 4.5, 3, -9, 8),
		doorL = pl(0xf0f4ff, 0, -4.4, 2.4, 0, 6), doorR = pl(0xf0f4ff, 0, 4.4, 2.4, 0, 6),
	}
	local baseI = {}; for k, l in pairs(L) do baseI[k] = l.Brightness end
	local scareLight = pl(0xffe6d0, 0, 0, 1.6, 1.6, 4)

	-- the crew
	local johns = {}
	for _, k in ipairs({ "bj", "party", "chef", "cowboy" }) do
		local p = W.puppet(F, k, 1); p.kind = k; p.headTurn = 0
		local eye = Instance.new("PointLight"); eye.Color = W.hex(0xff2030); eye.Range = 1.6 * S; eye.Brightness = 0; eye.Parent = p.model.Head
		p.eye = eye
		johns[k] = p
	end
	local peek = W.puppet(F, "bj", 1); peek.face("creepy"); peek.show(false); peek.at(B.pos(.3, -.55, -3.2), 0)

	----------------------------------------------------------------- rooms, cameras, paths
	local ROOMS = {
		stage = { cam = "1", name = "Show Stage", pos = { 1.5, 2.9, -21.5 }, look = { 0, 1.6, -28.3 } },
		dining = { cam = "2", name = "Dining Area", pos = { 8.5, 2.9, -14.6 }, look = { -3, .9, -22 } },
		backstage = { cam = "3", name = "Backstage", pos = { -10.6, 2.8, -22.6 }, look = { -15, 1, -28.5 } },
		kitchen = { cam = "4", name = "Kitchen", pos = { 10.6, 2.8, -22.6 }, look = { 15, 1, -27 } },
		partyRoom = { cam = "5", name = "Party Room", pos = { -10.6, 2.8, -13.6 }, look = { -16, 1.2, -17 } },
		westHall = { cam = "6A", name = "West Hall", pos = { -4.5, 2.9, -3.2 }, look = { -4.5, 1.1, -13 } },
		westCorner = { cam = "6B", name = "West Corner", pos = { -5.7, 2.95, -6.5 }, look = { -3.8, .8, 1 } },
		eastHall = { cam = "7A", name = "East Hall", pos = { 4.5, 2.9, -3.2 }, look = { 4.5, 1.1, -13 } },
		eastCorner = { cam = "7B", name = "East Corner", pos = { 5.7, 2.95, -6.5 }, look = { 3.8, .8, 1 } },
	}
	local ROOM_ORDER = { "stage", "dining", "backstage", "kitchen", "partyRoom", "westHall", "westCorner", "eastHall", "eastCorner" }
	local MAPPOS = { stage = { 36, 2, 28, 13 }, dining = { 30, 19, 40, 22 }, backstage = { 2, 4, 25, 15 }, partyRoom = { 2, 25, 25, 15 }, kitchen = { 73, 4, 25, 15 }, westHall = { 30, 45, 12, 22 }, westCorner = { 30, 70, 12, 12 }, eastHall = { 58, 45, 12, 22 }, eastCorner = { 58, 70, 12, 12 } }
	local SPOT = {
		stage = { bj = { 0, .82, -28.3 }, party = { -3, .82, -28 }, chef = { 3, .82, -28 } },
		dining = { bj = { -3, 0, -19.2 }, party = { 1.6, 0, -17.6 }, chef = { 5, 0, -20.6 } },
		backstage = { party = { -12.6, 0, -26 } }, kitchen = { chef = { 13.2, 0, -25.6 } },
		westHall = { bj = { -4.5, 0, -10.5 }, cowboy = { -4.5, 0, -9 } }, westCorner = { bj = { -4.7, 0, -2.6 } },
		eastHall = { party = { 4.4, 0, -10.5 }, chef = { 4.7, 0, -8 } }, eastCorner = { party = { 4.6, 0, -2.6 }, chef = { 5.3, 0, -1.4 } },
		DOOR_L = { bj = { -3.95, 0, 0 }, cowboy = { -3.95, 0, 0 } }, DOOR_R = { party = { 3.95, 0, -.2 }, chef = { 4.55, 0, .55 } },
	}
	local PATHS = { bj = { "stage", "dining", "westHall", "westCorner", "DOOR_L" }, party = { "stage", "backstage", "dining", "eastHall", "eastCorner", "DOOR_R" }, chef = { "kitchen", "dining", "eastHall", "eastCorner", "DOOR_R" } }
	local AI = { { bj = 2, party = 0, chef = 0, cowboy = 0 }, { bj = 3, party = 2, chef = 2, cowboy = 1 }, { bj = 5, party = 4, chef = 3, cowboy = 3 }, { bj = 7, party = 6, chef = 6, cowboy = 5 }, { bj = 9, party = 8, chef = 8, cowboy = 7 }, { bj = 13, party = 12, chef = 12, cowboy = 11 } }
	local HOUR = 45
	local G, camRoom, mode, yaw, yawT, scareT, scareWho = nil, LS.get("bj_5n_cam2", "stage"), "menu", 0, 0, 0, nil
	local function roomOf(k)
		if k == "cowboy" then return G.cow.run > 0 and (G.cow.run > 2.2 and "DOOR_L" or "westHall") or "partyRoom" end
		return PATHS[k][G.m[k].i + 1]
	end
	local function yawTo(fx, fz, tx, tz) return math.atan2(tx - fx, tz - fz) end
	local function placeAll()
		for k, jn in pairs(johns) do
			local r = roomOf(k)
			local p
			if k == "cowboy" and r == "partyRoom" then local st = G.cow.stage; p = st == 0 and { -16, .5, -17.6 } or st == 1 and { -15.3, .5, -16.6 } or { -13.8, 0, -15 }
			elseif k == "cowboy" and r == "westHall" then local f = math.min(1, G.cow.run / 2.2); p = { -4.5, 0, -13 + f * 10 }
			else p = SPOT[r][k] end
			local near = r == "DOOR_L" or r == "DOOR_R" or r == "westCorner" or r == "eastCorner"
			local yw
			if r == "DOOR_L" or r == "DOOR_R" then yw = yawTo(p[1], p[3], 0, .3)
			else local cam = ROOMS[r] and ROOMS[r].pos or { 0, 0, 0 }; yw = yawTo(p[1], p[3], cam[1], cam[3]) end
			if k == "cowboy" and r == "partyRoom" and G.cow.stage == 0 then yw = yawTo(p[1], p[3], -16, -10) end
			jn.pos = p; jn.yaw = yw; jn.at(B.pos(p[1], p[2], p[3]), yw)
			jn.face((near or (k == "cowboy" and (G.cow.stage >= 2 or G.cow.run > 0))) and "creepy" or (G.n >= 3 and math.random() < .3 and "creepy" or "normal"))
			jn.near = near
		end
		local st = G.cow.run > 0 and 3 or G.cow.stage
		curtL.CFrame = CFrame.new(B.pos(-17 - st * .35, 1.8, -15.6)); curtR.CFrame = CFrame.new(B.pos(-15 + st * .35, 1.8, -15.6))
	end

	----------------------------------------------------------------- HUD
	local hudF = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 29 }, gui); j:add(hudF)
	local vign = UI.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxasset://textures/ui/TopBar/WhiteOverlayAsset.png", ImageTransparency = 1, ZIndex = 29 }, hudF)
	local function mono(parent, text, size, props) local l = UI.label(parent, text, size, UI.merge({ FontFace = MONO, TextColor3 = Color3.fromRGB(238, 238, 238), TextStrokeTransparency = .2, TextWrapped = false, ZIndex = 31 }, props)) return l end
	local clockL = mono(hudF, "12 AM", 32, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(.97, 0, 0, 64), Size = UDim2.fromOffset(200, 34), TextXAlignment = Enum.TextXAlignment.Right })
	local nightL = mono(hudF, "Night 1", 22, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(.97, 0, 0, 98), Size = UDim2.fromOffset(200, 24), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Color3.fromRGB(187, 187, 187) })
	local powL = mono(hudF, "", 26, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(.03, 0, .96, -24), Size = UDim2.fromOffset(320, 28), TextXAlignment = Enum.TextXAlignment.Left })
	local useL = mono(hudF, "", 20, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(.03, 0, .96, 0), Size = UDim2.fromOffset(320, 22), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(187, 187, 187) })
	local useBars = {}
	for i = 1, 6 do local b = UI.new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(.03, 66 + (i - 1) * 12, .96, -3), Size = UDim2.fromOffset(8, 16), BackgroundColor3 = i <= 2 and Color3.fromRGB(80, 220, 90) or i <= 4 and Color3.fromRGB(230, 210, 60) or Color3.fromRGB(230, 60, 60), BorderSizePixel = 0, Visible = false, ZIndex = 31 }, hudF); useBars[i] = b end
	local ctrlBtns = {}
	local toggle, setCams
	local function ctrlCol(side)
		local f = UI.new("Frame", { AnchorPoint = Vector2.new(side == "l" and 0 or 1, 0), Position = side == "l" and UDim2.new(.012, 0, .28, 0) or UDim2.new(.988, 0, .28, 0), Size = UDim2.fromOffset(80, 180), BackgroundTransparency = 1, ZIndex = 31 }, hudF)
		UI.list(f, Enum.FillDirection.Vertical, 12)
		for i, kind in ipairs({ "door", "light" }) do
			local key = kind .. (side == "l" and "L" or "R")
			local b = UI.new("TextButton", { Text = kind:upper(), FontFace = UI.H, TextSize = 14, TextColor3 = Color3.fromRGB(204, 204, 204), BackgroundColor3 = Color3.fromRGB(38, 38, 38), Size = UDim2.fromOffset(76, 76), LayoutOrder = i, ZIndex = 32 }, f)
			UI.corner(b, 11); UI.stroke(b, Color3.fromRGB(68, 68, 68), 3)
			b.Activated:Connect(function() toggle(key) end)
			ctrlBtns[key] = b
		end
		return f
	end
	local ctrlL, ctrlR = ctrlCol("l"), ctrlCol("r")
	local camBtn = UI.new("TextButton", { Text = "^  CAMERAS  ^", FontFace = MONO, TextSize = 26, TextColor3 = Color3.fromRGB(221, 221, 221), BackgroundColor3 = Color3.fromRGB(40, 40, 40), BackgroundTransparency = .2, AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, .975, 0), Size = UDim2.new(.38, 0, .08, 0), ZIndex = 34 }, hudF)
	UI.corner(camBtn, 8); UI.stroke(camBtn, Color3.fromRGB(119, 119, 119), 2)
	local saveQuit = UI.new("TextButton", { Text = "SAVE & QUIT", FontFace = MONO, TextSize = 16, TextColor3 = Color3.fromRGB(200, 200, 200), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .5, Position = UDim2.new(.03, 0, 0, 64), Size = UDim2.fromOffset(130, 30), ZIndex = 34 }, hudF)
	UI.corner(saveQuit, 6)
	-- camera view UI
	local camUI = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 32 }, hudF)
	local staticF = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(140, 140, 140), BackgroundTransparency = .88, BorderSizePixel = 0, ZIndex = 30 }, gui); j:add(staticF)
	for i = 0, 40 do UI.new("Frame", { Position = UDim2.fromScale(0, i / 40), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .7, BorderSizePixel = 0, ZIndex = 30 }, staticF) end
	staticF.Visible = false
	local burstT = 0
	local function burst() burstT = .2 end
	local camLabel = mono(camUI, "", 34, { Position = UDim2.new(.03, 0, 0, 64), Size = UDim2.fromOffset(500, 36), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.new(1, 1, 1) })
	local rec = mono(camUI, "   REC", 22, { Position = UDim2.new(.03, 0, 0, 104), Size = UDim2.fromOffset(120, 24), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 68, 68) })
	local recDot = UI.new("Frame", { Position = UDim2.new(.03, 2, 0, 109), Size = UDim2.fromOffset(13, 13), BackgroundColor3 = Color3.fromRGB(255, 51, 51), ZIndex = 33 }, camUI); UI.corner(recDot, 7)
	local camNote = mono(camUI, "", 22, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(.03, 0, .86, 0), Size = UDim2.new(.55, 0, 0, 50), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, TextColor3 = Color3.fromRGB(153, 255, 153) })
	local camOff = mono(camUI, "CAMERA OFFLINE", 40, { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .45), Size = UDim2.fromOffset(500, 50), Visible = false })
	local map = UI.new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(.98, 0, .87, 0), Size = UDim2.fromScale(.36, .36 * 1.6 / 1.25), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .45, ZIndex = 33 }, camUI)
	UI.new("UIAspectRatioConstraint", { AspectRatio = 1.25 }, map); UI.corner(map, 6); UI.stroke(map, Color3.fromRGB(170, 170, 170), 2)
	local mapBtns = {}
	local camUIUpdate
	for _, r in ipairs(ROOM_ORDER) do
		local mp = MAPPOS[r]
		local b = UI.new("TextButton", { Text = "CAM " .. ROOMS[r].cam, FontFace = MONO, TextSize = 14, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.fromRGB(55, 55, 55), BackgroundTransparency = .15, Position = UDim2.fromScale(mp[1] / 100, mp[2] / 100), Size = UDim2.fromScale(mp[3] / 100, mp[4] / 100), ZIndex = 34 }, map)
		UI.corner(b, 3); local st = UI.stroke(b, Color3.fromRGB(187, 187, 187), 2)
		mapBtns[r] = { b, st }
		b.Activated:Connect(function() camRoom = r; LS.set("bj_5n_cam2", r); burst(); SFX.cam(); camUIUpdate() end)
	end
	local you = mono(map, "YOU", 14, { Position = UDim2.fromScale(.42, .84), Size = UDim2.fromScale(.16, .13), TextColor3 = Color3.fromRGB(170, 170, 170), ZIndex = 34 })
	UI.stroke(you, Color3.fromRGB(136, 136, 136), 2).ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local callF = UI.new("Frame", { Position = UDim2.new(.3, 0, 0, 64), Size = UDim2.new(.55, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(10, 10, 10), BackgroundTransparency = .12, Visible = false, ZIndex = 36 }, hudF)
	UI.corner(callF, 10); UI.stroke(callF, Color3.fromRGB(68, 170, 68), 2); UI.pad(callF, 10, 16)
	local callTxt = mono(callF, "", 20, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(204, 255, 204), ZIndex = 37, RichText = true })
	local callX = UI.new("TextButton", { Text = "Mute call", FontFace = MONO, TextSize = 14, TextColor3 = Color3.fromRGB(204, 255, 204), BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -6), Size = UDim2.fromOffset(90, 20), ZIndex = 38 }, callF)
	local scareFx = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 44 }, gui); j:add(scareFx)

	local function usage() return 1 + (G.doorL and 1 or 0) + (G.doorR and 1 or 0) + (G.lightL and 1 or 0) + (G.lightR and 1 or 0) + (G.cams and 1 or 0) end
	local function hud()
		local h = math.floor(G.t / HOUR)
		clockL.Text = (h == 0 and 12 or h) .. " AM"; nightL.Text = "Night " .. G.n
		powL.Text = "Power left: " .. math.max(0, math.ceil(G.power)) .. "%"
		useL.Text = "Usage"
		for i, bar in ipairs(useBars) do bar.Visible = i <= usage() end
		for key, b in pairs(ctrlBtns) do
			local on = G[key]
			local door = key:sub(1, 4) == "door"
			b.BackgroundColor3 = on and (door and Color3.fromRGB(179, 18, 45) or Color3.fromRGB(232, 226, 168)) or Color3.fromRGB(38, 38, 38)
			b.TextColor3 = on and (door and Color3.new(1, 1, 1) or Color3.fromRGB(34, 34, 34)) or Color3.fromRGB(204, 204, 204)
			b:FindFirstChildOfClass("UIStroke").Color = on and (door and Color3.fromRGB(255, 77, 102) or Color3.fromRGB(255, 247, 176)) or Color3.fromRGB(68, 68, 68)
			b.TextTransparency = G.out and .65 or 0; b.BackgroundTransparency = G.out and .65 or 0
		end
		camBtn.TextTransparency = G.out and .65 or 0
	end
	function camUIUpdate()
		camLabel.Text = "CAM " .. ROOMS[camRoom].cam .. " · " .. ROOMS[camRoom].name:upper()
		camNote.Text = camRoom == "partyRoom" and (G and G.cow.stage >= 2 and "He’s out of the curtain." or "Watching the Party Room keeps Jeff behind the curtain.") or camRoom == "kitchen" and "Camera audio only… just kidding." or ""
		for r, x in pairs(mapBtns) do local on = r == camRoom; x[1].BackgroundColor3 = on and Color3.fromRGB(58, 138, 58) or Color3.fromRGB(55, 55, 55); x[2].Color = on and Color3.fromRGB(153, 255, 153) or Color3.fromRGB(187, 187, 187) end
	end
	function toggle(k)
		if not G or G.over or G.out then return end
		local left = k == "doorL" or k == "lightL"
		if k:sub(1, 5) == "light" then
			local o = left and "lightR" or "lightL"; G[o] = false; G[k] = not G[k]; SFX.light()
			if G[k] then yawT = left and .95 or -.95 end
		else G[k] = not G[k]; SFX.door() end
		hud()
	end
	function setCams(on)
		if not G or G.over then return end
		if G.out and on then return end
		G.cams = on; camUI.Visible = on; camBtn.Text = on and "v  CAMERAS  v" or "^  CAMERAS  ^"
		ctrlL.Visible = not on; ctrlR.Visible = not on
		if on then G.lightL = false; G.lightR = false; burst(); camUIUpdate() end
		SFX.cam()
		hud()
	end
	camBtn.Activated:Connect(function() if G then setCams(not G.cams) end end)

	----------------------------------------------------------------- calls, save, tick
	local CALLS = {
		{ "Hello? Hey! Welcome to Big John’s Pizzeria. I’m Big John. The singing one. You’re the new night guard.", "Small thing: at night we animatronics get a bit… restless. We wander. It’s fine. Mostly.", "If you see me at the LEFT door, shut it. I just want a hug. A very tight, permanent hug.", "Doors and lights use power. If the power runs out, the doors open. Don’t let the power run out.", "Cameras: bottom button or space. Doors: A and D. Lights: Q and E. Look around by moving to the edges. Night!" },
		{ "Night two! Jumbo Janice and Johnny Johnson are up now. They both like the RIGHT door.", "Johnny Johnson starts in the kitchen. Janice goes round the back. She’s… big. Check the east corner." },
		{ "Night three. Jeff in the Party Room has been… twitchy. Nobody knows what Jeff’s deal is.", "He hates being watched. Check CAM 5. If he’s left the curtain, shut the LEFT door fast. Jeff runs." },
		{ "Night four. Everyone’s faster now. Use the lights before you close a door, save power." },
		{ "Night five. I’ll be honest, we all really want to meet you tonight. Good luck." },
		{ "…", "Why are you still here?" },
	}
	local callTok = 0
	local function startCall(n)
		local c = CALLS[math.min(n, 6)]; callTok += 1; local my = callTok
		callF.Visible = true
		task.spawn(function()
			for _, line in ipairs(c) do if callTok ~= my then return end callTxt.Text = "<b>Phone:</b> " .. line; task.wait(6.2) end
			if callTok == my then callF.Visible = false end
		end)
	end
	callX.Activated:Connect(function() callTok += 1; callF.Visible = false end)
	local MID = "bj_5n_mid"
	local function saveMid() if not G or G.over or mode ~= "play" or G.out then return end LS.set(MID, { n = G.n, t = G.t, power = G.power, doorL = G.doorL, doorR = G.doorR, ai = G.ai, hourShown = G.hourShown, m = G.m, cow = G.cow }) end
	local function clearMid() LS.set(MID, nil) end
	local function midSave() local m = LS.get(MID, nil) return (type(m) == "table" and m.n and m.t < HOUR * 6) and m or nil end
	local function chance(ai) return rnd(20) + 1 <= ai end
	local card
	local function setCard(c) if card then card:Destroy() end card = c; if c then j:add(c) end end
	local showMenu, scare, win, begin
	local function newNight(n)
		G = { n = n, t = 0, power = 100, doorL = false, doorR = false, lightL = false, lightR = false, cams = false, over = false, out = false, outT = 0, outPhase = 0,
			ai = table.clone(AI[math.min(n, 6)]), hourShown = 0,
			m = { bj = { i = 0, timer = 5 }, party = { i = 0, timer = 4.6 }, chef = { i = 0, timer = 4.9 } },
			cow = { stage = 0, timer = 5.5, run = 0, lastSeen = -9 }, doorAnim = { L = 0, R = 0 }, camGlitch = 0, blackout = 0 }
		placeAll()
	end
	local function tick(dt)
		local g = G
		if not g or g.over or mode ~= "play" then return end
		g.t += dt
		local hour = math.floor(g.t / HOUR)
		if hour > g.hourShown then
			g.hourShown = hour
			if hour == 2 then g.ai.bj += 1 end
			if hour == 3 then g.ai.party += 1; g.ai.chef += 1; g.ai.cowboy += 1 end
			if hour == 4 then for k in pairs(g.ai) do g.ai[k] += 1 end end
		end
		if g.t >= HOUR * 6 then return win() end
		if not g.out then
			g.power -= dt * (.098 * usage() + (g.n >= 6 and .02 or 0))
			if g.power <= 0 then g.power = 0; g.out = true; g.doorL = false; g.doorR = false; g.lightL = false; g.lightR = false; setCams(false); SFX.out(); stopHum(); hud() end
		else
			g.outT += dt
			if g.outPhase == 0 and g.outT > 3 then g.outPhase = 1; g.m.bj.i = 4; placeAll(); SFX.musicBox() end
			if g.outPhase == 1 and g.outT > 9 then g.outPhase = 2 end
			if g.outPhase == 2 and g.outT > 11 then return scare("bj") end
			hud(); return
		end
		local moved = false
		for _, k in ipairs({ "bj", "party", "chef" }) do
			local c, path = g.m[k], PATHS[k]
			local last = #path - 1
			local side = path[#path] == "DOOR_L" and "L" or "R"
			c.timer -= dt
			if c.timer <= 0 then
				c.timer = ({ bj = 5, party = 4.6, chef = 4.9 })[k] + math.random()
				if c.i == last then
					if chance(g.ai[k] + 4) then
						if g["door" .. side] then c.i = 1 + rnd(2); moved = true; SFX.step() else return scare(k) end
					end
				elseif chance(g.ai[k]) then
					local was = path[c.i + 1]
					c.i = math.min(last, c.i + 1)
					if side == "L" and c.i == last and roomOf("cowboy") == "DOOR_L" then c.i -= 1 end
					moved = true
					if c.i >= last - 2 then SFX.step() end
					if G.cams and (was == camRoom or path[c.i + 1] == camRoom) then g.camGlitch = 1.2; burst() end
					if k == "chef" and path[c.i + 1] == "kitchen" then SFX.clank() end
				end
			end
		end
		local cw = g.cow
		if G.cams and camRoom == "partyRoom" then cw.lastSeen = g.t end
		if cw.run > 0 then
			local before = cw.run; cw.run += dt; moved = true
			if before < .1 then SFX.step() end if before < 1.4 and cw.run >= 1.4 then SFX.step() end
			if cw.run >= 3.4 then
				if g.doorL then SFX.bang(); g.power -= 5 + g.n; cw.run = 0; cw.stage = rnd(2) else return scare("cowboy") end
			end
		else
			cw.timer -= dt
			if cw.timer <= 0 then
				cw.timer = 5.5 + math.random()
				if g.t - cw.lastSeen > 1.5 and chance(g.ai.cowboy) then cw.stage += 1; moved = true; if cw.stage >= 3 then cw.run = .01 end if G.cams and camRoom == "partyRoom" then burst() end end
			end
		end
		if moved then placeAll() end
		-- hallucinations, more often on later nights
		if g.n >= 2 and math.random() < .0025 * g.n then
			local r = math.random()
			if r < .45 and not G.cams then tone(48, 30, .9, "sine", .5); peek.show(true); task.delay(.38 + math.random() * .25, function() peek.show(false) end)
			elseif r < .8 then g.blackout = .9; tone(2000, 1800, .03, "square", .05); noise(.06, .2, 5000)
			else g.camGlitch = 1.4; burst(); SFX.laugh() end
		end
		if math.random() < .003 and not G.cams then SFX.laugh() end
		-- creepier sound: the drone grows through the night, the whirr of someone at the door, the stinger, the heartbeat
		local hour = g.t / HOUR
		if SND.drone then SND.drone.g.gain:setTargetAtTime(g.out and .05 or .025 + hour * .009, Snd.now(), .5) end
		local function near(s) if s == "L" then return roomOf("bj") == "DOOR_L" or roomOf("cowboy") == "DOOR_L" end return roomOf("party") == "DOOR_R" or roomOf("chef") == "DOOR_R" end
		local function corner(s) if s == "L" then return roomOf("bj") == "westCorner" end return roomOf("party") == "eastCorner" or roomOf("chef") == "eastCorner" end
		for _, s in ipairs({ "L", "R" }) do
			local w = SND.whirr[s]
			if w then local v = near(s) and (g["door" .. s] and .02 or .06) or corner(s) and .012 or 0; w.gg.gain:setTargetAtTime(g.out and 0 or v, Snd.now(), .3) end
			local on = g["light" .. s] and near(s)
			if on and not SND.revealed[s] then SND.revealed[s] = true; noise(.5, .6, 1400); tone(1500, 900, .5, "sawtooth", .08); tone(50, 35, .8, "sine", .6) end
			if not near(s) then SND.revealed[s] = false end
		end
		local danger = (near("L") and not g.doorL) or (near("R") and not g.doorR) or g.power < 8 or g.out
		SND.beat -= dt; if danger and SND.beat <= 0 then SND.beat = g.out and .6 or .85; heartbeat(g.out and .9 or .6) end
		SND.next -= dt; if SND.next <= 0 then SND.next = 7 + math.random() * (16 - math.min(8, hour * 1.5)); AMBIENT[math.random(1, #AMBIENT)]() end
		hud()
	end
	local LINES = { bj = { "Big John got you. He just wanted a hug.", "Big John: “Pizza time.”", "Big John came through the left door." }, party = { "Jumbo Janice got you. She just wanted a jumbo hug.", "Jumbo Janice came through the right door." }, chef = { "Johnny Johnson got you. You’re on the menu now.", "Johnny Johnson came through the right door." }, cowboy = { "Jeff ran in. Should have watched the Party Room.", "Jeff got you. Classic Jeff." } }
	function scare(who)
		local g = G
		if g.over then return end
		g.over = true; clearMid(); stopHum(); setCams(false); callTok += 1; callF.Visible = false; hudF.Visible = false; SFX.scare()
		scareWho = who; scareT = 0
		local jn = johns[who]; jn.face("scream")
		yawT = yaw
		-- the scareFx flash: white, red, dark red, black
		task.spawn(function()
			for _, st in ipairs({ { .1, Color3.new(1, 1, 1), .1 }, { .13, W.hex(0xc8102e), .3 }, { .2, Color3.new(0, 0, 0), 1 }, { .2, W.hex(0x330000), .5 }, { .2, Color3.new(0, 0, 0), .85 }, { .26, Color3.new(0, 0, 0), .4 } }) do
				scareFx.BackgroundColor3 = st[2]; scareFx.BackgroundTransparency = st[3]; task.wait(st[1])
			end
			scareFx.BackgroundTransparency = 0
		end)
		local l = LINES[who]
		if g.out then l = { "The power ran out and Big John found you in the dark." } end
		task.delay(save.soft and 1 or 1.5, function()
			if not G or G ~= g then return end
			mode = "dead"; scareFx.BackgroundTransparency = 1
			setCard(W.card(gui, ctx, { title = "GAME OVER", h2 = true, text = l[math.random(1, #l)], buttons = { { "Try again", function() begin(g.n) end, go = true }, { "Menu", function() showMenu() end }, { "Big John home", function() ctx.back() end } } }))
		end)
	end
	function win()
		local g = G; g.over = true; clearMid(); stopHum(); setCams(false); SFX.chime(); mode = "six"; hudF.Visible = false
		if g.n >= save.night and g.n < 6 then save.night = g.n + 1 end
		if g.n == 5 then save.stars = math.max(save.stars, 1) end
		if g.n == 6 then save.stars = 2 end
		LS.set("bj_5n2", save)
		local txt = g.n == 5 and "You survived all five nights. Big John is… proud? Night 6 is now open." or g.n == 6 and "You beat Night 6. Nobody beats Night 6." or ("Night " .. g.n .. " survived. " .. (({ "Not bad for a first shift.", "Jumbo Janice is sulking.", "Jeff wants a rematch.", "One more night." })[g.n] or ""))
		local nxt = math.min(g.n + 1, 6)
		setCard(W.card(gui, ctx, { title = "6 AM", h2 = true, text = txt, buttons = { { g.n >= 6 and "Play Night 6 again" or ("Night " .. nxt), function() begin(nxt) end, go = true }, { "Menu", function() showMenu() end } } }))
	end
	local tickAcc = 0
	function begin(n, resume)
		setCard(nil); hudF.Visible = true; scareFx.BackgroundTransparency = 1
		newNight(n)
		if resume then
			for _, k in ipairs({ "t", "power", "doorL", "doorR", "ai", "hourShown", "m", "cow" }) do G[k] = resume[k] end
			G.cow.lastSeen = -9; placeAll()
			for _, s in ipairs({ "L", "R" }) do G.doorAnim[s] = G["door" .. s] and 1 or 0 end
		end
		clearMid(); setCams(false); yaw = 0; yawT = 0; scareWho = nil; mode = "intro"
		for _, jn in pairs(johns) do jn.arms(-.15, -.15) end
		setCard(W.card(gui, ctx, { title = "Night " .. n, h2 = true, text = resume and ((math.floor(G.t / HOUR) == 0 and 12 or math.floor(G.t / HOUR)) .. ":00 AM · Power " .. math.ceil(G.power) .. "%") or "12:00 AM" }))
		hud()
		local g = G
		task.delay(2.4, function()
			if G ~= g or mode ~= "intro" then return end
			setCard(nil); mode = "play"; tickAcc = 0; startHum()
			if not resume then startCall(n) end
		end)
	end
	saveQuit.Activated:Connect(function() saveMid(); showMenu() end)

	----------------------------------------------------------------- the menu scene (a dark room with the crew)
	local MO = O + V(0, 0, 400)
	local MB = W.builder(F, MO, S)
	MB.box(0, -.05, 0, 30, .1, 30, 0x151012)
	local mJohns = {}
	for k, p in pairs({ bj = { 1.1, 0 }, party = { -1.4, -2.2 }, chef = { 2.9, -2.6 }, cowboy = { -3.2, -3.2 } }) do local pj = W.puppet(F, k, 1); pj.face(k == "bj" and "normal" or "creepy"); mJohns[k] = { p = pj, x = p[1], z = p[2] } end
	local function mlight(c, br, x, y, z, range) local a = MB.box(x, y, z, .02, .02, .02, 0, { Transparency = 1 }); local l = Instance.new("PointLight"); l.Color = W.hex(c); l.Brightness = br; l.Range = range * S; l.Parent = a return l end
	local mSpot = mlight(0xffe0c0, 3, 1.4, .9, 3, 10)
	mlight(0xff3050, 1, 2.5, 2.4, 1.5, 6); mlight(0x8a1030, 2, 0, 3, -4, 10)
	local menuView = "title"
	local menuCamPos = MB.pos(.3, 2.25, 3.6)
	function showMenu()
		stopHum(); G = nil; mode = "menu"; menuView = "title"; hudF.Visible = false; callTok += 1; scareWho = nil; scareFx.BackgroundTransparency = 1
		local c = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 38 }, gui)
		UI.new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, .15), NumberSequenceKeypoint.new(.45, .6), NumberSequenceKeypoint.new(.7, 1), NumberSequenceKeypoint.new(1, 1) }) }, c)
		local col = UI.new("Frame", { Position = UDim2.new(.05, 0, 0, 70), Size = UDim2.new(.5, 0, 1, -90), BackgroundTransparency = 1, ZIndex = 39 }, c)
		UI.list(col, Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
		local t1 = UI.label(col, "5 Nights", 70, { FontFace = UI.H, TextColor3 = Color3.fromRGB(239, 227, 227), Size = UDim2.new(1, 0, 0, 72), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 40, TextWrapped = false })
		UI.new("UIStroke", { Color = W.hex(0xc8102e), Thickness = 3, Transparency = .35 }, t1)
		UI.label(col, "at John’s", 36, { FontFace = UI.H, TextColor3 = Color3.fromRGB(255, 77, 102), Size = UDim2.new(1, 0, 0, 44), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 40 })
		UI.new("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = 3 }, col)
		local first
		local function item(text, fn, order)
			local b = UI.new("TextButton", { Text = text, FontFace = MONO, TextSize = 34, TextColor3 = Color3.fromRGB(207, 200, 200), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = order, ZIndex = 40, Selectable = true }, col)
			b.MouseEnter:Connect(function() b.Text = ">> " .. text; b.TextColor3 = Color3.new(1, 1, 1) end)
			b.MouseLeave:Connect(function() b.Text = text; b.TextColor3 = Color3.fromRGB(207, 200, 200) end)
			b.SelectionGained:Connect(function() b.Text = ">> " .. text; b.TextColor3 = Color3.new(1, 1, 1) end)
			b.SelectionLost:Connect(function() b.Text = text; b.TextColor3 = Color3.fromRGB(207, 200, 200) end)
			b.Activated:Connect(fn); first = first or b
			return b
		end
		local ms = midSave()
		if ms then item(("Resume Night %d (%d AM)"):format(ms.n, math.floor(ms.t / HOUR) == 0 and 12 or math.floor(ms.t / HOUR)), function() begin(ms.n, ms) end, 4) end
		item("New game", function()
			if save.night > 1 or midSave() then
				setCard(W.card(gui, ctx, { title = "Start again?", h2 = true, text = "Start again from Night 1? Your progress will reset.", buttons = { { "Start again", function() clearMid(); save.night = 1; LS.set("bj_5n2", save); begin(1) end, go = true }, { "Cancel", function() showMenu() end } } }))
			else clearMid(); save.night = 1; LS.set("bj_5n2", save); begin(1) end
		end, 5)
		if save.night > 1 then item("Continue: Night " .. save.night, function() begin(save.night) end, 6) end
		if save.stars >= 1 then item("Night 6", function() begin(6) end, 7) end
		item("Meet the crew", function()
			menuView = "crew"; c.Visible = false
			local cc = W.card(gui, ctx, { title = "The crew", h2 = true, text = '<font color="#ff8ac4">Jumbo Janice</font> · right door\n<font color="#ff6a7f">Big John</font> · left door\n<font color="#ffd04a">Johnny Johnson</font> · right door\n<font color="#6fe08f">Jeff</font> · runs at the left door',
				buttons = { { "Back", function() menuView = "title"; showMenu() end } } })
			cc.BackgroundTransparency = 1; for _, d in ipairs(cc:GetChildren()) do if d:IsA("UIGradient") then d:Destroy() end end
			setCard(cc)
		end, 8)
		item("Jump scares: " .. (save.soft and "softer" or "full"), function() save.soft = not save.soft; LS.set("bj_5n2", save); showMenu() end, 9)
		item("Back to Big John", function() ctx.back() end, 10)
		UI.label(col, save.stars >= 2 and "Night 6 beaten" or save.stars == 1 and "All five nights beaten" or "", 28, { TextColor3 = UI.HI, Size = UDim2.new(1, 0, 0, save.stars > 0 and 30 or 0), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 20, ZIndex = 40 })
		UI.label(col, "Big John’s Pizzeria needs a night guard. Survive from 12 AM to 6 AM. Contains jump scares.", 14, { FontFace = UI.B, TextColor3 = Color3.fromRGB(200, 190, 190), Size = UDim2.new(1, 0, 0, 40), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 21, ZIndex = 40 })
		setCard(c)
		if first then task.defer(function() ctx.select(first) end) end
	end

	----------------------------------------------------------------- input
	W.keys(j, function(k)
		if mode ~= "play" or not G or G.over then return end
		if k == "a" then toggle("doorL") elseif k == "d" then toggle("doorR") elseif k == "q" then toggle("lightL") elseif k == "e" then toggle("lightR")
		elseif k == " " or k == "s" then setCams(not G.cams) elseif k == "arrowleft" then yawT = 1 elseif k == "arrowright" then yawT = -1 end
	end)
	-- controller: LB / RB lights, L2 / R2 doors, A cameras, right stick looks
	j:add(UIS.InputBegan:Connect(function(io)
		if mode ~= "play" or not G or G.over then return end
		local kc = io.KeyCode
		if kc == Enum.KeyCode.ButtonL2 then toggle("doorL") elseif kc == Enum.KeyCode.ButtonR2 then toggle("doorR")
		elseif kc == Enum.KeyCode.ButtonL1 then toggle("lightL") elseif kc == Enum.KeyCode.ButtonR1 then toggle("lightR") end
	end))
	local dragX
	j:add(UIS.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch then dragX = io.Position.X end end))
	j:add(UIS.InputEnded:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch then dragX = nil end end))
	j:add(UIS.InputChanged:Connect(function(io)
		if mode ~= "play" or not G or G.cams then return end
		local vp = workspace.CurrentCamera.ViewportSize
		if io.UserInputType == Enum.UserInputType.MouseMovement then
			local f = io.Position.X / vp.X
			yawT = f < .3 and (.3 - f) / .3 or f > .7 and -(f - .7) / .3 or yawT * .98
		elseif io.UserInputType == Enum.UserInputType.Touch and dragX then
			yawT = math.clamp(yawT + (io.Position.X - dragX) / vp.X * 2.4, -1, 1); dragX = io.Position.X
		end
	end))

	----------------------------------------------------------------- render loop
	local t = 0
	local oldExp = Lighting.ExposureCompensation
	j:add(function() Lighting.ExposureCompensation = oldExp end)
	local real = W.body(j); real.setHidden(true)
	W.loop(j, function(dt)
		dt = math.min(.05, dt); t += dt
		real.set(O + V(0, -200, 0), 0)
		if burstT > 0 then burstT -= dt end
		if mode == "menu" then
			staticF.Visible = true; staticF.BackgroundTransparency = .88 + math.random() * .04
			local crew = menuView == "crew"
			local tx, tz, ty = crew and 0 or math.sin(t * .15) * .4 + .3, crew and 7.5 or 3.6, crew and 1.7 or 2.25
			menuCamPos = menuCamPos:Lerp(MB.pos(tx, ty, tz), .04)
			C.fov(40); C.look(menuCamPos, MB.pos(crew and 0 or .9, crew and 1.3 or 2.2, crew and -1.5 or 0))
			mSpot.Brightness = math.random() < .03 and .3 or 3
			Lighting.ExposureCompensation = .2
			for k, m in pairs(mJohns) do
				local want = crew and ({ bj = { -.9, 0 }, party = { -2.7, 0 }, chef = { .9, 0 }, cowboy = { 2.7, 0 } })[k] or ({ bj = { 1.1, 0 }, party = { -1.4, -2.2 }, chef = { 2.9, -2.6 }, cowboy = { -3.2, -3.2 } })[k]
				m.x += (want[1] - m.x) * .05; m.z += (want[2] - m.z) * .05
				m.p.at(MB.pos(m.x, 0, m.z), math.sin(t * .5 + #k) * .2)
			end
			if math.floor(t * 60) % 40 == 0 then mJohns.bj.p.face(math.random() < .35 and "creepy" or "normal") end
			return
		end
		if not G then return end
		if mode == "play" then tickAcc += dt; while tickAcc >= .1 do tickAcc -= .1; tick(.1); if not G or G.over then break end end end
		if not G then return end
		local dim = G.out and 0 or 1
		L.dining.Brightness = baseI.dining * (math.random() < .02 and .2 or 1) * dim
		L.kitchen.Brightness = baseI.kitchen * (math.random() < .04 and .1 or 1) * dim
		for _, k in ipairs({ "stage", "wh", "eh", "party", "backstage" }) do L[k].Brightness = baseI[k] * dim end
		L.office.Brightness = scareWho and baseI.office * 1.5 or G.out and 0 or baseI.office * (math.random() < .01 and .4 or 1)
		if G.blackout > 0 then G.blackout -= dt; L.office.Brightness = 0 end
		L.doorL.Brightness = G.lightL and 12 * .32 or 0; L.doorR.Brightness = G.lightR and 12 * .32 or 0
		local r1 = roomOf("bj"); local r2 = roomOf("party")
		if (r1 == "westCorner" or r1 == "DOOR_L") and math.random() < .08 then L.wh.Brightness *= .15 end
		if (r2 == "eastCorner" or r2 == "DOOR_R") and math.random() < .08 then L.eh.Brightness *= .15 end
		for _, lp in ipairs(lamps) do lp.bulb.Transparency = (L[lp.light] and L[lp.light].Brightness > .05) and 0 or .8 end
		ovenGlow.Color = Color3.fromHSV(.06, 1, .6 + math.random() * .2)
		if not G.out then for i, b in ipairs(blades) do b.CFrame = CFrame.new(B.pos(.9, 1.38, -.95)) * CFrame.Angles(0, 0, -t * 25 + i * 2.094) * CFrame.new(0, .1 * S, 0) end end
		for _, s in ipairs({ "L", "R" }) do
			local want = G["door" .. s] and 1 or 0
			G.doorAnim[s] += (want - G.doorAnim[s]) * math.min(1, dt * 14)
			local d = s == "L" and doorL or doorR
			d.CFrame = CFrame.new(B.pos(s == "L" and -2.92 or 2.92, 3.7 - G.doorAnim[s] * 2.45, 0))
		end
		for k, jn in pairs(johns) do
			if math.random() < .004 then jn.headTurn = (math.random() - .5) * .8 end
			jn.headTurn *= .995
			jn.eye.Brightness = (jn.near and (G.out or not (G.lightL or G.lightR))) and 1.2 or 0
		end
		if G.out and G.outPhase == 1 then johns.bj.face(math.sin(t * 9) > 0 and "creepy" or "normal") end
		-- the camera: office, the security cameras, or the jump scare
		local camPos = V(0, 1.65, 1.9)
		Lighting.ExposureCompensation = G.out and -1 or 0
		if scareWho then
			scareT += dt
			local jn = johns[scareWho]
			local dir = V(-math.sin(yaw), 0, -math.cos(yaw))
			scareLight.Brightness = 2; scareLight.Parent.CFrame = CFrame.new(toWorld(camPos + dir * .3))
			local d = math.max(1.0, 2.2 - scareT * 4.5)
			local p = camPos + dir * d
			jn.at(toWorld(V(p.X, 1.65 - 2.4 + math.sin(scareT * 40) * .03, p.Z)), yawTo(p.X, p.Z, camPos.X, camPos.Z))
			jn.arms(-1.9 + math.sin(scareT * 25) * .2, -1.9 + math.sin(scareT * 25 + 1) * .2)
			local sh = (save.soft and .3 or 1) * (scareT < 1.1 and 1 or 0)
			local cp = V((math.random() - .5) * .16 * sh, 1.65 + (math.random() - .5) * .14 * sh, 1.9)
			C.fov(72 - math.min(1, scareT * 5) * (save.soft and 6 or 20))
			C.cam.CFrame = CFrame.new(toWorld(cp)) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0, 0, (math.random() - .5) * .12 * sh)
			staticF.Visible = scareT > 1.15 and not save.soft; staticF.BackgroundTransparency = .1 + math.random() * .2
			return
		end
		scareLight.Brightness = 0
		yaw += (yawT - yaw) * math.min(1, dt * 6)
		if not G.cams then
			C.fov(72)
			C.cam.CFrame = CFrame.new(toWorld(camPos)) * CFrame.Angles(0, yaw, 0)
			staticF.Visible = burstT > 0; staticF.BackgroundTransparency = burstT > 0 and .1 or .88
		else
			G.camGlitch = math.max(0, G.camGlitch - dt)
			Lighting.ExposureCompensation = 1.2
			local r = ROOMS[camRoom]
			C.fov(70); C.look(toWorld(V(r.pos[1], r.pos[2], r.pos[3])), toWorld(V(r.look[1], r.look[2], r.look[3])))
			camOff.Visible = G.camGlitch > .6
			staticF.Visible = true
			staticF.BackgroundTransparency = (G.camGlitch > .6) and 0 or (burstT > 0 and .1 or (.86 + math.random() * .06))
			staticF.BackgroundColor3 = G.camGlitch > .6 and Color3.new(0, 0, 0) or Color3.fromRGB(140, 140, 140)
			recDot.Visible = (math.floor(t * 2) % 2 == 0)
		end
	end, .05)
	-- keep saving mid-night, like the website
	task.spawn(function() while card ~= false and j.list do task.wait(2); if not F.Parent then break end saveMid() end end)
	j:add(function() saveMid() end)
	showMenu()
	return { stop = function() j:clean() end, debug = { begin = begin, toggle = toggle, setCams = setCams, state = function() return G and { t = G.t, power = G.power, over = G.over, out = G.out, bj = roomOf("bj"), cams = G.cams } or { mode = mode } end, scare = function(w) scare(w) end } }
end
