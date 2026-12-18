-- John Theft Auto: a port of the website's john-theft-auto/jta.js. Same John City (8 x 8 blocks, buildings, parks with
-- stunt ramps, the pizza shop, police station, respray and race lot), the same car physics (grip, handbrake drifts, jumps,
-- body squat and lean, crashes and damage), traffic and police AI, wanted stars, busted, pizza jobs, street races, stunt
-- bonuses, golden Big John heads, and pedestrians who are full active ragdolls (the website's ragrig). No guns.
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local UIS = game:GetService("UserInputService")
local Z = require(BJ:WaitForChild("Zone"))
local W = require(BJ:WaitForChild("Web3D"))
local Snd = require(BJ:WaitForChild("Snd"))
local tone, noise = Snd.tone, Snd.noise
local Rig = require(BJ:WaitForChild("RagRig"))
local Tex = require(BJ:WaitForChild("Tex3D"))

local V = Vector3.new
local function rnd(a, b) return a + math.random() * (b - a) end
local function pick(t) return t[math.random(1, #t)] end
local function wrapA(a) while a > math.pi do a -= 6.2832 end while a < -math.pi do a += 6.2832 end return a end
local function hypot(a, b) return math.sqrt(a * a + b * b) end

return function(gui, ctx)
	local UI, LS = ctx.UI, ctx.LS
	local j = Z.janitor()
	ctx.lock(true)
	local K = W.K
	local O = Z.origin("JTA")
	local F = Instance.new("Folder"); F.Name = "JTA"; F.Parent = workspace; j:add(F)
	local B = W.builder(F, O, K)
	local function toWorld(p) return O + p * K end
	W.lights(j, { sky = "jta", fog = { 0xffc08a, 70, 210 }, S = K, hemi = { 0xfff0dd, 0x55606a, 1.25 }, sun = { 0xffe0b8, 1.6, V(-120, 160, 60) } })
	local Cam = W.camera(j, 62)
	local cam = Cam.cam

	----------------------------------------------------------------- the city
	-- everyone gets the same city: build it from a fixed seed, then go back to normal random numbers
	math.randomseed(20261218)
	local N, BL, RW = 8, 40, 12
	local SP = BL + RW
	local CITY, LANE, CURB = N * SP, 3, .12
	local SPECIAL = { pizza = { 1, 1 }, police = { 5, 2 }, respray = { 2, 5 }, race = { 4, 4 } }
	local PARKS = { { 3, 1 }, { 6, 5 }, { 1, 6 }, { 4, 6 }, { 6, 1 } }
	local function isPark(i, jj) for _, p in ipairs(PARKS) do if p[1] == i and p[2] == jj then return true end end return false end
	local boxes, trees, ramps, markers = {}, {}, {}, {}
	local FACADES = { 0xe8dcc8, 0xc9d6e3, 0xd98c6a, 0x9fb7a2, 0xe0c27a, 0xb8a3c9, 0xf0f0f0, 0x8fa0b5 }
	local function building(x, z, w, d, h, col)
		local m = B.box(x, h / 2, z, w, h, d, col)
		for _, f in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }) do
			local t = Instance.new("Texture"); t.Texture = Tex.TEX.jta_windows; t.Face = f; t.StudsPerTileU = 4 * K; t.StudsPerTileV = 4 * K; t.Color3 = m.Color; t.Parent = m
		end
		B.box(x, h + .25, z, w + .4, .5, d + .4, 0x55585e)
		table.insert(boxes, { x0 = x - w / 2, x1 = x + w / 2, z0 = z - d / 2, z1 = z + d / 2, h = h })
		return m
	end
	local function blockX(i) return i * SP + RW / 2 end
	local function center(i) return i * SP + RW / 2 + BL / 2 end
	B.box(CITY / 2, -.45, CITY / 2, 2000, .1, 2000, 0x2d8fc0, { Reflectance = .15 })
	B.box(CITY / 2, -.07, CITY / 2, CITY + 80, .1, CITY + 80, 0xe8d29a)
	B.box(CITY / 2, -.05, CITY / 2, CITY + RW, .1, CITY + RW, 0x3a3d42)
	for i = 0, N do
		local a = B.box(i * SP, .02, CITY / 2, .35, .02, CITY + RW, 0x3a3d42); B.tex(a, "jta_road", { Enum.NormalId.Top }, { 1, (CITY + RW) / 6 })
		local b = B.box(CITY / 2, .021, i * SP, CITY + RW, .02, .35, 0x3a3d42)
		local t = Instance.new("Texture"); t.Texture = Tex.TEX.jta_road; t.Face = Enum.NormalId.Top; t.StudsPerTileU = 6 * K; t.StudsPerTileV = .35 * K; t.Parent = b
	end
	local function signBox(x, y, z, w, h, ry, texName)
		local p = B.box(x, y, z, w, h, .05, 0xffffff, { Transparency = 1 })
		p.CFrame = CFrame.new(B.pos(x, y, z)) * CFrame.Angles(0, ry or 0, 0)
		B.decal(p, texName, Enum.NormalId.Back)
		return p
	end
	local function special(kind, i, jj, cx, cz, x0, z0)
		if kind == "pizza" then building(cx, cz + 4, 26, 22, 9, 0xc8102e); signBox(cx, 7, cz + 4 - 11.05, 16, 4, math.pi, "jta_pizza"); markers.pizza = V(cx, 0, cz + 4 - 13) end
		if kind == "police" then building(cx, cz + 3, 30, 24, 11, 0x2b4a8a); signBox(cx, 8.5, cz + 3 - 12.05, 14, 3, math.pi, "jta_police"); markers.police = V(cx, 0, z0 - 4) end
		if kind == "respray" then
			local col = FACADES[4]
			building(cx - 8, cz + 6, 14, 18, 7, col); building(cx + 8, cz + 6, 14, 18, 7, col); building(cx, cz + 13, 6, 4, 7, col)
			B.box(cx, 7, cz + 4, 6, .6, 14, 0x55585e)
			signBox(cx, 8.5, cz - 3.1, 10, 2.5, math.pi, "jta_respray"); markers.respray = V(cx, 0, cz + 2)
		end
		if kind == "race" then
			B.box(cx, CURB + .03, cz, BL - 6, .05, BL - 6, 0x2a2a2a)
			for k = 0, 5 do B.box(cx - 5 + k * 2, CURB + .07, cz, 2, .04, 2, k % 2 == 1 and 0xffffff or 0x111111) end
			markers.race = V(cx, 0, cz)
		end
	end
	for i = 0, N - 1 do for jj = 0, N - 1 do
		local x0, z0 = blockX(i), blockX(jj)
		local cx, cz = x0 + BL / 2, z0 + BL / 2
		B.box(cx, CURB / 2, cz, BL, CURB, BL, 0xb9b5ab)
		for k = 0, 3 do
			local lx, lz = k < 2 and x0 + 1 or x0 + BL - 1, k % 2 == 1 and z0 + 1 or z0 + BL - 1
			B.cyl(lx, 2.5, lz, .09, 5, 0x333333)
			B.box(lx, 5, lz, .7, .2, .3, 0xfff2c8, { Material = Enum.Material.Neon })
		end
		local inner = 3
		local ix0, iz0, iw = x0 + inner, z0 + inner, BL - inner * 2
		local sp
		for k, p in pairs(SPECIAL) do if p[1] == i and p[2] == jj then sp = k end end
		if isPark(i, jj) then
			local gr = B.box(cx, CURB + .01, cz, iw, .02, iw, 0xffffff); B.tex(gr, "jta_grass", { Enum.NormalId.Top }, { 8, 8 })
			for _ = 1, 7 do
				local tx, tz = ix0 + 3 + math.random() * (iw - 6), iz0 + 3 + math.random() * (iw - 6)
				if not (math.abs(tx - cx) < 7 and math.abs(tz - cz) < 9) then
					B.cyl(tx, 1.5, tz, .35, 3, 0x7a5230); B.ball(tx, 4, tz, 1.9, 0x2f9d55)
					table.insert(trees, { x = tx, z = tz, r = .6 })
				end
			end
			table.insert(ramps, { cx = cx, cz = cz, along = (i + jj) % 2 == 1 and "x" or "z", len = 12, wid = 5, rise = 3.2 })
		elseif sp then special(sp, i, jj, cx, cz, x0, z0)
		else
			local tall = 1 - hypot(cx - CITY / 2, cz - CITY / 2) / (CITY * .7)
			local lots = math.random() < .3 and 1 or math.random() < .5 and 2 or 4
			local gap = 2.4
			local cells = lots == 1 and { { 0, 0, 1, 1 } } or lots == 2 and (math.random() < .5 and { { 0, 0, .5, 1 }, { .5, 0, 1, 1 } } or { { 0, 0, 1, .5 }, { 0, .5, 1, 1 } }) or { { 0, 0, .5, .5 }, { .5, 0, 1, .5 }, { 0, .5, .5, 1 }, { .5, .5, 1, 1 } }
			for _, c in ipairs(cells) do
				local w, d = (c[3] - c[1]) * iw - gap, (c[4] - c[2]) * iw - gap
				local h = math.max(6, (8 + math.random() * 30) * (.5 + tall * 1.6))
				building(ix0 + (c[1] + c[3]) / 2 * iw, iz0 + (c[2] + c[4]) / 2 * iw, w, d, h, pick(FACADES))
			end
		end
	end end
	for _, r in ipairs(ramps) do
		local L, ang = hypot(r.len, r.rise), math.atan2(r.rise, r.len)
		local m = B.box(r.cx, r.rise / 2 + CURB, r.cz, r.along == "x" and L or r.wid, .3, r.along == "x" and r.wid or L, 0xffffff)
		m.CFrame = CFrame.new(B.pos(r.cx, r.rise / 2 + CURB, r.cz)) * (r.along == "x" and CFrame.Angles(0, 0, ang) or CFrame.Angles(-ang, 0, 0))
		B.tex(m, "jta_hazard", { Enum.NormalId.Top }, { 2, 4 })
		B.box(r.cx + (r.along == "x" and r.len / 2 - .3 or 0), r.rise / 2, r.cz + (r.along == "z" and r.len / 2 - .3 or 0), r.along == "x" and .6 or r.wid, r.rise, r.along == "x" and r.wid or .6, 0x555555)
	end
	local function groundH(x, z)
		local g = 0
		local i, jj = math.floor((x - RW / 2) / SP), math.floor((z - RW / 2) / SP)
		if i >= 0 and jj >= 0 and i < N and jj < N then local bx, bz = x - blockX(i), z - blockX(jj); if bx >= 0 and bx <= BL and bz >= 0 and bz <= BL then g = CURB end end
		for _, r in ipairs(ramps) do
			local u = r.along == "x" and x - r.cx or z - r.cz
			local v = r.along == "x" and z - r.cz or x - r.cx
			if math.abs(v) < r.wid / 2 and math.abs(u) < r.len / 2 then g = math.max(g, CURB + (u + r.len / 2) / r.len * r.rise) end
		end
		return g
	end
	local EDGE0, EDGE1 = -18, CITY + 18
	math.randomseed(math.floor(os.clock() * 1e6) % 2147483647)

	----------------------------------------------------------------- messages
	local hudF = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 29 }, gui); j:add(hudF)
	local bigF = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .32), Size = UDim2.new(1, 0, 0, 110), BackgroundTransparency = 1, Visible = false, ZIndex = 40 }, gui); j:add(bigF)
	local bigH = W.hudText(bigF, 58, { Size = UDim2.new(1, 0, 0, 64), Position = UDim2.fromScale(0, 0) })
	local bigS = UI.label(bigF, "", 20, { Position = UDim2.fromOffset(0, 68), Size = UDim2.new(1, 0, 0, 26), FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = .2, ZIndex = 40 })
	local bigN = 0
	local function bigText(h, sub, col, ms) bigN += 1; local my = bigN; bigH.Text = h; bigH.TextColor3 = col and Color3.fromHex(col) or Color3.new(1, 1, 1); bigS.Text = sub or ""; bigF.Visible = true; task.delay((ms or 2600) / 1000, function() if bigN == my then bigF.Visible = false end end) end
	local toastL = W.hudText(gui, 24, { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 120), Size = UDim2.new(1, 0, 0, 30), Visible = false, ZIndex = 40 }); j:add(toastL)
	local tN = 0
	local function toast(t) tN += 1; local my = tN; toastL.Text = t; toastL.Visible = true; task.delay(1.8, function() if tN == my then toastL.Visible = false end end) end
	local sayL = UI.label(gui, "", 18, { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, .84, 0), Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.new(1, 1, 1), FontFace = UI.H, TextColor3 = UI.RED, Visible = false, ZIndex = 40, TextWrapped = false }); j:add(sayL)
	UI.corner(sayL, 14); UI.pad(sayL, 0, 14)
	local sN = 0
	local function say(t) sN += 1; local my = sN; sayL.Text = t; sayL.Visible = true; task.delay(2.4, function() if sN == my then sayL.Visible = false end end) end

	----------------------------------------------------------------- smoke puffs
	local puffs, puffI = {}, 0
	for i = 1, 70 do local p = B.ball(0, -50, 0, .5, 0xdddddd, { Transparency = 1, CanQuery = false }); puffs[i] = { s = p, life = 0, max = 1, vy = 0, size = 1 } end
	local function puff(x, y, z, col, size, life)
		puffI = puffI % #puffs + 1
		local p = puffs[puffI]
		p.x, p.y, p.z = x + rnd(-.2, .2), y, z + rnd(-.2, .2); p.s.Color = W.hex(col); p.size = size; p.life = life; p.max = life; p.vy = rnd(.6, 1.4)
	end
	local function puffStep(dt)
		for _, p in ipairs(puffs) do
			if p.life > 0 then
				p.life -= dt
				local k = 1 - p.life / p.max
				p.y += p.vy * dt
				local sz = p.size * (1 + k * 2.2) * .6
				p.s.Size = V(sz, sz, sz) * K; p.s.CFrame = CFrame.new(toWorld(V(p.x, p.y, p.z)))
				p.s.Transparency = p.life <= 0 and 1 or 1 - math.max(0, .55 * (1 - k))
			end
		end
	end

	----------------------------------------------------------------- cars
	local CAR_COLS = { 0xc8102e, 0x2f6fd6, 0xf5c518, 0x3ddc84, 0xffffff, 0x222222, 0xff8a2a, 0xb04fe0, 0x8c8c96, 0x35c9f0 }
	local MAXV = { car = 30, taxi = 28, sport = 40, cop = 36 }
	local cars = {}
	local P
	local netSend, netStep, netJoin, netLeave, swapWeapon, useWeapon, weaponsStep -- online and weapons, filled in further down
	local Car = {}
	Car.__index = Car
	function Car.new(kind, color)
		local c = setmetatable({}, Car)
		kind = kind or "car"
		c.kind = kind
		c.list = {}
		local col = kind == "cop" and 0xf4f4f4 or kind == "taxi" and 0xf5c518 or color or pick(CAR_COLS)
		c.col = col
		local long, low = kind == "sport" and 4.6 or 4.4, kind == "sport" and .2 or 0
		local function part(x, y, z, w, h, d, cl, body, props)
			local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false; p.Material = Enum.Material.SmoothPlastic
			p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
			p.Size = V(w, h, d) * K; p.Color = type(cl) == "number" and W.hex(cl) or cl
			if props then for k, v in pairs(props) do p[k] = v end end
			p.Parent = F
			table.insert(c.list, { p = p, L = CFrame.new(V(x, y, z) * K), body = body })
			return p
		end
		c.paint = {}
		table.insert(c.paint, part(0, .65, 0, 2, .7, long, col, true, { Reflectance = .05 }))
		table.insert(c.paint, part(0, 1.33 - low / 2, -.2, 1.8, .7 - low, 2.2, col, true, { Reflectance = .05 }))
		part(0, 1.35 - low / 2, -.2, 1.84, .5 - low, 2.0, 0x1b2a3a, true, { Reflectance = .2 })
		if kind == "cop" then
			part(0, .7, 0, 2.02, .3, 2.2, 0x173063, true)
			c.siren = { part(-.35, 1.78, -.2, .6, .18, .3, 0xff2030, true, { Material = Enum.Material.Neon }), part(.35, 1.78, -.2, .6, .18, .3, 0x2060ff, true, { Material = Enum.Material.Neon }) }
		end
		if kind == "taxi" then
			local t = part(0, 1.82, -.2, .8, .25, .35, 0x111111, true)
			for _, f in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do local sg = Instance.new("SurfaceGui"); sg.Face = f; sg.CanvasSize = Vector2.new(128, 48); sg.Parent = t; local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Text = "TAXI"; l.TextColor3 = Color3.fromRGB(255, 225, 74); l.FontFace = UI.H; l.TextSize = 30; l.Parent = sg end
		end
		c.brake = {}
		for _, s in ipairs({ -1, 1 }) do
			part(s * .65, .75, long / 2 + .01, .4, .2, .05, 0xfff6d0, true, { Material = Enum.Material.Neon })
			table.insert(c.brake, part(s * .65, .75, -long / 2 - .01, .4, .2, .05, 0x8a0a14, true, { Material = Enum.Material.Neon }))
		end
		c.doorPart = part(-1.02, .72, .07, .08, .62, 1.35, col, true)
		table.insert(c.paint, c.doorPart)
		c.doorL = c.list[#c.list]
		c.wheels = {}
		for k, wpos in ipairs({ { -1, 1.4 }, { 1, 1.4 }, { -1, -1.4 }, { 1, -1.4 } }) do
			local w = part(wpos[1], .42, wpos[2], .3, .84, .84, 0x151515, false, { Shape = Enum.PartType.Cylinder })
			c.wheels[k] = c.list[#c.list]
		end
		c.head = part(-.42, 1.35, 0, .5, .45, .45, 0xc8102e, true)
		c.headDecal = Instance.new("Decal"); c.headDecal.Texture = Tex.TEX.jta_pedface; c.headDecal.Face = Enum.NormalId.Front; c.headDecal.Parent = c.head
		c.x, c.z, c.y, c.vy, c.h, c.vx, c.vz = 0, 0, 0, 0, 0, 0, 0
		c.air, c.airT, c.health, c.driver, c.steer, c.crashT, c.stuckT, c.revT, c.ai, c.len = false, 0, 100, nil, 0, 0, 0, 0, nil, long
		c.pitchA, c.lastVf, c.by, c.bv, c.smokeT, c.doorA, c.rotX, c.bodyZ = 0, 0, 0, 0, 0, 0, 0, 0
		table.insert(cars, c)
		c:setDriver(nil)
		return c
	end
	function Car:setDriver(d, color)
		self.driver = d
		self.head.Transparency = d and 0 or 1; self.headDecal.Transparency = d and 0 or 1
		if color then self.headCol = color; self.head.Color = W.hex(color); self.headDecal.Color3 = W.hex(color):Lerp(Color3.new(1, 1, 1), .3) end
	end
	function Car:speed() return self.vx * math.sin(self.h) + self.vz * math.cos(self.h) end
	function Car:remove()
		for _, it in ipairs(self.list) do it.p:Destroy() end
		for i, c in ipairs(cars) do if c == self then table.remove(cars, i) break end end
	end
	function Car:repaint(col) self.col = col; for _, p in ipairs(self.paint) do p.Color = W.hex(col) end end
	function Car:draw()
		local cf = CFrame.new(toWorld(V(self.x, self.y, self.z))) * CFrame.Angles(0, self.h, 0) * CFrame.Angles(self.rotX, 0, 0)
		local bodyCF = CFrame.new(0, self.by * K, 0) * CFrame.Angles(self.pitchA, 0, self.bodyZ)
		for _, it in ipairs(self.list) do
			if it == self.doorL then
				it.p.CFrame = cf * bodyCF * CFrame.new(V(-1.02, 0, .75) * K) * CFrame.Angles(0, self.doorA, 0) * CFrame.new(V(0, .72, -.68) * K)
			elseif it.body then it.p.CFrame = cf * bodyCF * it.L
			else
				local steer = (it == self.wheels[1] or it == self.wheels[2]) and CFrame.Angles(0, self.steer * .5, 0) or CFrame.new()
				it.p.CFrame = cf * it.L * steer
			end
		end
		if self.siren then local on = math.floor(os.clock() / .15) % 2 == 1; self.siren[1].Transparency = on and 0 or 1; self.siren[2].Transparency = on and 1 or 0 end
	end

	local ped
	local hit, stunt, wanted
	-- jta.js sounds
	local function tone(f1, f2, d, type, v, delay) Snd.tone(f1, f2, d, type or "square", v or .08, delay) end
	local function noiseB(d, v, lp, p, delay) Snd.noise(d, v, lp or 800, 2, delay) end
	local lastBang = 0
	local function bang(v) local t = os.clock(); if t - lastBang < .12 then return end lastBang = t; W.rumble(math.min(1, v * .9), .2); noiseB(.35, .5 * v + .1, 700); tone(90, 40, .3, "sine", .4 * v) end
	local function honk(c) local d = hypot(c.x - P.x, c.z - P.z); if d > 60 then return end local v = .06 * (1 - d / 60); tone(420, 410, .35, "square", v); tone(530, 520, .35, "square", v * .7) end
	local function doorSnd() noiseB(.08, .3, 1200); tone(200, 120, .08, "square", .05) end
	local engine, siren
	local function sfxOn()
		if engine or not Snd.on then return end
		local o, o2, f, g = Snd.osc("sawtooth"), Snd.osc("square"), Snd.filter("lowpass", 600), Snd.gain(0)
		Snd.connect(o, f, g); Snd.connect(o2, f, g); o:start(); o2:start(); engine = { o = o, o2 = o2, f = f, g = g }
		local so, sg, lfo, lg = Snd.osc("triangle", 900), Snd.gain(0), Snd.osc("sine", .9), Snd.gain(350)
		so.frequency:addMod(lfo, lg); Snd.connect(so, sg); so:start(); lfo:start(); siren = { so = so, sg = sg, lfo = lfo }
		-- tyres squealing when you slide, and the hum of the city
		local sn, sf, sgn = Snd.buffer(2, nil, true), Snd.filter("bandpass", 2300, 3), Snd.gain(0); Snd.connect(sn, sf, sgn); sn:start(); engine.screech = { n = sn, g = sgn }
		local an, af, ag = Snd.buffer(2, nil, true), Snd.filter("lowpass", 320), Snd.gain(0); Snd.connect(an, af, ag); an:start(); engine.amb = { n = an, g = ag }
		engine.birdT, engine.radioT = 3, 4
	end
	local function sfxOff() if engine then engine.o:stop(); engine.o2:stop(); siren.so:stop(); engine.screech.n:stop(); engine.amb.n:stop(); engine = nil; siren = nil end end
	j:add(sfxOff)
	local function sfxTick(playing)
		if not engine then return end
		local t = Snd.now()
		if P.car and playing then
			local sp = math.abs(P.car:speed())
			local gear = sp < 9 and sp / 9 or sp < 18 and (sp - 9) / 9 or sp < 27 and (sp - 18) / 9 or (sp - 27) / 13
			local f = 45 + gear * 70 + sp * 1.2
			engine.o.frequency:setTargetAtTime(f, t, .05); engine.o2.frequency:setTargetAtTime(f * .5, t, .05); engine.g.gain:setTargetAtTime(.04 + math.min(.05, sp * .002), t, .1)
		else engine.g.gain:setTargetAtTime(0, t, .1) end
		local nd = 1e9
		for _, c in ipairs(cars) do if c.kind == "cop" and c.ai then nd = math.min(nd, hypot(c.x - P.x, c.z - P.z)) end end
		siren.sg.gain:setTargetAtTime((P.stars > 0 and nd < 90 and playing) and .045 * (1 - nd / 90) or 0, t, .2)
		local slip = 0
		if P.car and playing and not P.car.air then local c = P.car; slip = math.abs(c.vx * math.cos(c.h) - c.vz * math.sin(c.h)) end
		engine.screech.g.gain:setTargetAtTime(slip > 5 and math.min(.35, (slip - 5) * .05) or 0, t, .05)
		engine.amb.g.gain:setTargetAtTime(playing and (P.car and .03 or .07) or 0, t, .5)
		if playing and not P.car then
			engine.birdT -= 1 / 60
			if engine.birdT <= 0 then engine.birdT = 4 + math.random() * 8; local f = 2600 + math.random() * 1200; for i = 0, math.random(1, 3) do tone(f, f * 1.25, .07, "triangle", .015, i * .11) end end
		end
		if playing and P.stars > 0 and nd < 60 then
			engine.radioT -= 1 / 60
			if engine.radioT <= 0 then engine.radioT = 3 + math.random() * 4; tone(1800, 1800, .03, "square", .02); for i = 0, 4 do Snd.noise(.09, .12, 2200, 1, .05 + i * .11, "bandpass") end end
		end
	end
	-- the radio: two stations written live, the same as the website's
	local STATIONS = { { name = "Big John FM", bpm = 120, kind = "pop" }, { name = "Lo-Fi Pizza", bpm = 82, kind = "lofi" }, { name = "Radio off", bpm = 0 } }
	local station = (LS.get("bj_jta_radio", 0) or 0) + 1
	local radio = { on = false, next = 0, step = 0 }
	local CHORDS = { { 0, 4, 7 }, { 7, 11, 14 }, { 9, 12, 16 }, { 5, 9, 12 } }
	local function nf(n) return 261.63 * 2 ^ (n / 12) end
	local melodySeed = {} for i = 1, 64 do melodySeed[i] = math.random() end
	local function radioOn() if radio.on then return end radio.on = true; radio.next = Snd.now() + .1; radio.step = 0; if STATIONS[station].bpm > 0 then toast("Radio: " .. STATIONS[station].name) end end
	local function radioOff() radio.on = false end
	local function nextStation() station = station % #STATIONS + 1; LS.set("bj_jta_radio", station - 1); toast(STATIONS[station].bpm > 0 and ("Radio: " .. STATIONS[station].name) or "Radio off"); radio.step = 0 end
	local function radioTick()
		if not Snd.on or not radio.on then return end
		local st = STATIONS[station]
		if st.bpm == 0 then radio.next = Snd.now() + .1 return end
		local spb = 60 / st.bpm / 4
		if radio.next < Snd.now() - .5 then radio.next = Snd.now() + .05 end
		while radio.next < Snd.now() + .25 do
			local s, t = radio.step, radio.next
			local bar, beat = math.floor(s / 16) % 4, s % 16
			local ch, v = CHORDS[bar + 1], .5
			local function play(f, d, type, vol) local o, g = Snd.osc(type, f), Snd.gain(0); g.gain:setValueAtTime(vol * v, t); g.gain:exponentialRampToValueAtTime(.0001, t + d); Snd.connect(o, g); o:start(t); o:stop(t + d + .02) end
			local function kick(vol) local o, g = Snd.osc("sine"), Snd.gain(0); o.frequency:setValueAtTime(140, t); o.frequency:exponentialRampToValueAtTime(40, t + .15); g.gain:setValueAtTime(vol * v, t); g.gain:exponentialRampToValueAtTime(.0001, t + .2); Snd.connect(o, g); o:start(t); o:stop(t + .22) end
			local function hat(vol) local n, f, g = Snd.buffer(.05), Snd.filter("highpass", 7000), Snd.gain(0); g.gain:setValueAtTime(vol * v, t); g.gain:exponentialRampToValueAtTime(.0001, t + .05); Snd.connect(n, f, g); n:start(t) end
			if st.kind == "pop" then
				if beat % 4 == 0 then kick(.5) end if beat % 2 == 1 then hat(.08) end if beat == 4 or beat == 12 then hat(.18) end
				if beat % 2 == 0 then play(nf(ch[1] - 24 + (beat % 4 == 2 and 12 or 0)), spb * 1.8, "square", .06) end
				if melodySeed[s % 64 + 1] > .45 then play(nf(ch[math.floor(melodySeed[(s * 7) % 64 + 1] * 3) + 1] + 12), spb * 1.5, "square", .035) end
			else
				if beat == 0 or beat == 10 then kick(.4) end if beat == 4 or beat == 12 then hat(.12) end if beat % 2 == 1 then hat(.03) end
				if beat == 0 then for _, n in ipairs(ch) do play(nf(n), spb * 14, "triangle", .035) end end
				if melodySeed[s % 64 + 1] > .7 and beat % 2 == 0 then play(nf(ch[math.floor(melodySeed[(s * 5) % 64 + 1] * 3) + 1] + 12), spb * 3, "sine", .04) end
			end
			radio.next += spb; radio.step += 1
		end
	end
	local function circleBox(x, z, r, b)
		local nx, nz = math.clamp(x, b.x0, b.x1), math.clamp(z, b.z0, b.z1)
		local dx, dz = x - nx, z - nz; local d = hypot(dx, dz)
		if d >= r then return nil end
		if d < 1e-4 then
			local l, rr, t, bo = x - b.x0, b.x1 - x, z - b.z0, b.z1 - z
			local m = math.min(l, rr, t, bo)
			if m == l then return -1, 0, r + l elseif m == rr then return 1, 0, r + rr elseif m == t then return 0, -1, r + t else return 0, 1, r + bo end
		end
		return dx / d, dz / d, r - d
	end
	local function collideWorld(c)
		for _, off in ipairs({ 1.25, -1.25 }) do
			local px, pz = c.x + math.sin(c.h) * off, c.z + math.cos(c.h) * off
			for _, b in ipairs(boxes) do
				if not (px < b.x0 - 2 or px > b.x1 + 2 or pz < b.z0 - 2 or pz > b.z1 + 2) and c.y <= b.h then
					local nx, nz, pen = circleBox(px, pz, 1.05, b)
					if nx then
						c.x += nx * pen; c.z += nz * pen
						local vn = c.vx * nx + c.vz * nz
						if vn < 0 then c.vx -= nx * vn * 1.35; c.vz -= nz * vn * 1.35; if -vn > 4 then hit(c, -vn); if c == P.car then bang(math.min(1, -vn / 25)) end end end
					end
				end
			end
			for _, t in ipairs(trees) do
				local dx, dz = px - t.x, pz - t.z; local d = hypot(dx, dz)
				if d < 1.05 + t.r and d > 1e-3 then
					local k = (1.05 + t.r - d) / d; c.x += dx * k; c.z += dz * k
					local nx, nz = dx / d, dz / d; local vn = c.vx * nx + c.vz * nz
					if vn < 0 then c.vx -= nx * vn * 1.3; c.vz -= nz * vn * 1.3; if -vn > 4 then hit(c, -vn); if c == P.car then bang(math.min(1, -vn / 25)) end end end
				end
			end
		end
	end
	function hit(c, v) c.health -= v * 1.1; if c.ai then c.crashT = 2 + math.random() * 2 end end
	local function drive(c, inp, dt)
		local fx, fz, rx, rz = math.sin(c.h), math.cos(c.h), math.cos(c.h), -math.sin(c.h)
		local vf, vr = c.vx * fx + c.vz * fz, c.vx * rx + c.vz * rz
		local broken = c.health <= 0
		if not c.air then
			local t = broken and 0 or (inp.throttle or 0)
			if t > 0 then vf += t * (c.kind == "sport" and 22 or 17) * dt * (1 - math.max(0, vf) / MAXV[c.kind])
			elseif t < 0 then if vf > .5 then vf += t * 32 * dt else vf = math.max(-9, vf + t * 11 * dt) end
			else vf -= (vf > 0 and 1 or vf < 0 and -1 or 0) * math.min(math.abs(vf), 4 * dt) end
			vf -= vf * .12 * dt
			if inp.hand then vf -= (vf > 0 and 1 or vf < 0 and -1 or 0) * math.min(math.abs(vf), 9 * dt) end
			local grip = inp.hand and 1.3 or 7.5
			vr *= math.exp(-grip * dt)
			c.steer += ((inp.steer or 0) - c.steer) * math.min(1, dt * 8)
			c.h += c.steer * math.min(1, math.abs(vf) / 5) * 2.1 * dt * (vf >= 0 and 1 or -1) * (1 - math.min(.45, math.abs(vf) / 70)) * (inp.hand and 1.4 or 1)
		end
		local nfx, nfz, nrx, nrz = math.sin(c.h), math.cos(c.h), math.cos(c.h), -math.sin(c.h)
		c.vx = nfx * vf + nrx * vr; c.vz = nfz * vf + nrz * vr
		c.x += c.vx * dt; c.z += c.vz * dt
		local g = groundH(c.x, c.z)
		if c.air then
			c.vy -= 30 * dt; c.y += c.vy * dt; c.airT += dt
			if c.y <= g then
				c.y = g; c.air = false; c.bv -= math.min(6, -c.vy * .25)
				if c.vy < -12 then hit(c, -c.vy * .6); if c == P.car then bang(.6) end end
				c.vy = 0
				if c == P.car and c.airT > .9 then stunt(c.airT) end
				c.airT = 0
			end
		elseif g >= c.y - .35 then c.vy = (g - c.y) / dt; c.y = g
		else c.air = true; c.airT = 0 end
		if c.x < EDGE0 or c.x > EDGE1 then c.x = math.clamp(c.x, EDGE0, EDGE1); c.vx *= -.4 end
		if c.z < EDGE0 or c.z > EDGE1 then c.z = math.clamp(c.z, EDGE0, EDGE1); c.vz *= -.4 end
		collideWorld(c)
		local pitch = c.air and math.clamp(-c.vy * .03, -.5, .5) or -math.clamp(c.vy / math.max(1, math.abs(vf)), -.4, .4)
		c.rotX += (pitch - c.rotX) * math.min(1, dt * 10)
		local accel = (vf - c.lastVf) / dt; c.lastVf = vf
		c.pitchA += (math.clamp(-accel * .0035, -.07, .07) - c.pitchA) * math.min(1, dt * 6)
		c.bv += (-c.by * 260 - c.bv * 14) * dt; c.by += c.bv * dt
		c.bodyZ += (math.clamp(-vr * .025 - c.steer * vf * .004, -.12, .12) - c.bodyZ) * math.min(1, dt * 8)
		local braking = ((inp.throttle or 0) < 0 and vf > .5) or inp.hand
		local bc = braking and W.hex(0xff4040) or W.hex(0x8a0a14)
		for _, b in ipairs(c.brake) do b.Color = bc end
		c.smokeT -= dt
		local near = hypot(c.x - P.x, c.z - P.z) < 60
		if near and c.smokeT <= 0 and not c.air then
			if math.abs(vr) > 5 or ((inp.throttle or 0) > .8 and vf < 6 and vf > -1 and c == P.car and c.health > 0) then
				c.smokeT = .05
				for _, s in ipairs({ -1, 1 }) do puff(c.x - math.sin(c.h) * 1.4 + math.cos(c.h) * s * .9, c.y + .3, c.z - math.cos(c.h) * 1.4 - math.sin(c.h) * s * .9, 0xdddddd, .9, .8) end
			end
		end
		if near and c.health < 40 and math.random() < dt * (c.health <= 0 and 14 or 6) then puff(c.x + math.sin(c.h) * 1.6, c.y + 1.1, c.z + math.cos(c.h) * 1.6, c.health <= 0 and 0x222222 or 0x888888, 1.2, 1.4) end
	end
	local function carCars()
		for a = 1, #cars do for b = a + 1, #cars do
			local p, q = cars[a], cars[b]
			if not (math.abs(p.x - q.x) > 6 or math.abs(p.z - q.z) > 6 or math.abs(p.y - q.y) > 2) then
				for _, o1 in ipairs({ 1.2, -1.2 }) do for _, o2 in ipairs({ 1.2, -1.2 }) do
					local ax, az = p.x + math.sin(p.h) * o1, p.z + math.cos(p.h) * o1
					local bx, bz = q.x + math.sin(q.h) * o2, q.z + math.cos(q.h) * o2
					local dx, dz = bx - ax, bz - az; local d = hypot(dx, dz)
					if d < 2.1 and d >= 1e-4 then
						local nx, nz, push = dx / d, dz / d, (2.1 - d) / 2
						p.x -= nx * push; p.z -= nz * push; q.x += nx * push; q.z += nz * push
						local rel = (p.vx - q.vx) * nx + (p.vz - q.vz) * nz
						if rel > 0 then
							local jj = rel * .8; p.vx -= nx * jj; p.vz -= nz * jj; q.vx += nx * jj; q.vz += nz * jj
							if rel > 3 then
								hit(p, rel * .5); hit(q, rel * .5)
								if p == P.car or q == P.car then
									bang(math.min(1, rel / 20))
									local o = p == P.car and q or p
									if o.kind == "cop" and os.clock() - (P.ramT or 0) > 4 then P.ramT = os.clock(); wanted(1, true) end
								end
							end
						end
					end
				end end
			end
		end end
	end

	----------------------------------------------------------------- people
	local GRAV, STEP = 30, 1 / 90
	local peds = {}
	local PED_N = UIS.TouchEnabled and 12 or 24
	local PED_COLS = { "#c8102e", "#2f6fd6", "#e8b31a", "#7cc63a", "#e0569b", "#f26b1d", "#8c8c96", "#7b3fd1", "#1fa8a0", "#8a5a34" }
	local function pedLook() return { c = pick(PED_COLS), h = pick({ "none", "none", "cap", "beanie", "tophat", "cowboy", "party" }), s = pick({ "none", "none", "suit", "hoodie", "tracksuit" }) } end
	local function loopPoint(p, t)
		local x0, z0, L = blockX(p.bi) + 1.4, blockX(p.bj) + 1.4, BL - 2.8
		local s = ((t % 4) + 4) % 4; local f = s % 1; local side = math.floor(s)
		if side == 0 then return x0 + f * L, z0 elseif side == 1 then return x0 + L, z0 + f * L elseif side == 2 then return x0 + L - f * L, z0 + L else return x0, z0 + L - f * L end
	end
	local function placeOnLoop(p) p.x, p.z = loopPoint(p, p.t); p.y = CURB end
	local function bubble(p, text)
		if not p.tag then
			local tag = Instance.new("BillboardGui"); tag.Size = UDim2.fromOffset(170, 40); tag.StudsOffsetWorldSpace = V(0, 3, 0); tag.AlwaysOnTop = true; tag.MaxDistance = 80; tag.Adornee = p.rig.parts.Head; tag.Parent = p.rig.model
			local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundColor3 = Color3.new(1, 1, 1); l.TextColor3 = UI.RED; l.FontFace = UI.H; l.TextScaled = true; l.Parent = tag
			Instance.new("UICorner", l).CornerRadius = UDim.new(0, 16)
			p.tag = tag; p.tagL = l
		end
		p.tagL.Text = text; p.tag.Enabled = true; p.bubbleT = 2.2
	end
	local function newPed(at)
		local look = at and at.look or pedLook()
		local rig = Rig.new(F, look, .65, toWorld, K)
		local p = { rig = rig, bi = at and at.bi or math.random(0, N - 1), bj = at and at.bj or math.random(0, N - 1), t = math.random() * 4, dir = math.random() < .5 and 1 or -1, speed = rnd(1.1, 1.6), x = 0, z = 0, y = CURB, yaw = 0, state = "walk", runT = 0, phase = math.random() * 6, idleT = rnd(5, 16), look = 0, wave = false, bubbleT = 0 }
		if at then p.x, p.z, p.y, p.yaw = at.x, at.z, at.y or groundH(at.x, at.z), at.yaw or 0 else placeOnLoop(p) end
		rig:pose({ pos = V(p.x, p.y, p.z), yaw = p.yaw, phase = 0, speed = 0 }); rig:draw()
		table.insert(peds, p)
		return p
	end
	local function removePed(p) p.rig:remove(); for i, q in ipairs(peds) do if q == p then table.remove(peds, i) break end end end
	local function worldCollide(Pt, Ot, i, r)
		local p = Pt[i]; local n = nil
		local x, y, z = p.X, p.Y, p.Z
		local g = groundH(x, z)
		if y - r < g then y = g + r; n = V(0, 1, 0) end
		for _, b in ipairs(boxes) do
			if not (x < b.x0 - 1 or x > b.x1 + 1 or z < b.z0 - 1 or z > b.z1 + 1 or y - r > b.h) then
				local nx, nz, pen = circleBox(x, z, r, b)
				if nx then x += nx * pen; z += nz * pen; n = V(nx, 0, nz) end
			end
		end
		for _, t in ipairs(trees) do
			local dx, dz = x - t.x, z - t.z; local d = hypot(dx, dz)
			if d < r + t.r and d > 1e-3 and y < 3 then x = t.x + dx / d * (r + t.r); z = t.z + dz / d * (r + t.r); n = V(dx / d, 0, dz / d) end
		end
		Pt[i] = V(x, y, z)
		for _, c in ipairs(cars) do
			if not (math.abs(c.x - x) > 4 or math.abs(c.z - z) > 4 or y > c.y + 1.75) then
				for _, off in ipairs({ 1.2, 0, -1.2 }) do
					local cx, cz = c.x + math.sin(c.h) * off, c.z + math.cos(c.h) * off
					local dx, dz = x - cx, z - cz; local d = hypot(dx, dz)
					if d < 1.05 + r and d >= 1e-3 then
						if y > c.y + 1.2 then Pt[i] = V(x, c.y + 1.75 + r, z); Ot[i] = V(x - c.vx * STEP, Ot[i].Y, z - c.vz * STEP); return V(0, 1, 0) end
						local px, pz = cx + dx / d * (1.05 + r), cz + dz / d * (1.05 + r)
						local sp = hypot(c.vx, c.vz)
						local oy = Ot[i].Y; if sp > 3 then oy = y - sp * .25 * STEP end
						Pt[i] = V(px, y, pz)
						Ot[i] = V(px - (c.vx + dx / d * sp * .3) * STEP * 1.1, oy, pz - (c.vz + dz / d * sp * .3) * STEP * 1.1)
						return true
					end
				end
			end
		end
		return n
	end
	local function standUp(p, dur)
		dur = dur or .7
		local pos, yaw = p.rig:getUp(dur)
		p.x, p.z = pos.X, pos.Z; p.y = groundH(p.x, p.z); p.yaw = yaw; p.state = "run"; p.runT = 3 + math.random() * 2; p.rig:face("normal")
		if dur > .4 then task.delay(.4, function() if p.rig.model.Parent then bubble(p, pick({ "Hey!", "My back!", "Watch it!", "Ow.", "Rude!", "Unbelievable." })) end end) end
	end
	local function knock(p, vx, vz, up, mild)
		up = up or 6
		if p.state ~= "rag" then
			p.state = "rag"; p.rig:ragdoll(V(vx, up, vz), mild and 1.5 or 4, mild, STEP); p.rig:face("scream")
			local d = hypot(p.x - P.x, p.z - P.z)
			if d < 30 then local f = 480 + math.random() * 260; tone(f, f * .55, .28, "triangle", .06 * (1 - d / 30)) end
		else p.rig:ragdoll(V(vx, up, vz), 0, mild, STEP) end
	end
	local remotePedStep
	local WEAPON_FX
	local function pedStep(p, dt, camPos)
		if p.remote and p.state ~= "rag" then p.state = "remote"; return remotePedStep(p, dt) end
		local r = p.rig
		local far = hypot(p.x - camPos.X, p.z - camPos.Z) > (UIS.TouchEnabled and 85 or 120)
		if p.state == "rag" then
			p.x, p.z, p.y = r.P[3].X, r.P[3].Z, r.P[3].Y
			if r:caught() then standUp(p, .25) elseif (r.ragT > 2.4 and r.still > .8) or r.ragT > 9 then standUp(p) end
		else
			local sp = 0
			if p.state == "idle" then
				p.idleT -= dt; p.look = math.sin(os.clock() * 1000 / 900 + p.phase) * .9
				if p.wave and hypot(P.x - p.x, P.z - p.z) < 14 then p.yaw += wrapA(math.atan2(P.x - p.x, P.z - p.z) - p.yaw) * math.min(1, dt * 4); p.look = 0 end
				if p.idleT <= 0 then p.state = "walk"; p.wave = false; p.idleT = rnd(8, 20) end
				p.phase += dt * 2
			else
				sp = p.state == "run" and 4.6 or p.speed
				p.t += p.dir * sp * dt / (BL - 2.8)
				local tx, tz = loopPoint(p, p.t)
				local dx, dz = tx - p.x, tz - p.z; local d = hypot(dx, dz)
				if d > .6 then p.x += dx / d * math.min(d, sp * 1.2 * dt); p.z += dz / d * math.min(d, sp * 1.2 * dt) else p.x, p.z = tx, tz end
				if d > .01 then p.yaw += wrapA(math.atan2(dx, dz) - p.yaw) * math.min(1, dt * 10) end
				p.phase += dt * sp * 4.2; p.look *= .95
				if p.state == "run" then p.runT -= dt; if p.runT <= 0 then p.state = "walk" end
				else
					p.idleT -= dt
					if p.idleT <= 0 then
						p.state = "idle"; p.idleT = rnd(1.5, 4)
						p.wave = not P.car and hypot(P.x - p.x, P.z - p.z) < 14 and math.random() < .5
						if p.wave then bubble(p, pick({ "Hiya!", "Nice hat.", "Alright?", "Hello!" })) end
					end
				end
				if p.state ~= "run" then
					for _, c in ipairs(cars) do
						local v = hypot(c.vx, c.vz)
						if v >= 12 then
							local ex, ez = p.x - c.x, p.z - c.z; local ed = hypot(ex, ez)
							if ed < 10 and (ex * c.vx + ez * c.vz) / (ed * v) > .8 then p.state = "run"; p.runT = 2; p.dir *= -1; bubble(p, pick({ "Whoa!", "Slow down!", "Eek!" })); break end
						end
					end
				end
			end
			p.y = groundH(p.x, p.z)
			if not far then r:pose({ pos = V(p.x, p.y, p.z), yaw = p.yaw, phase = p.phase, speed = sp, run = p.state == "run" and 1 or 0, look = p.look, wave = p.wave }); r:tickBlend(dt) end
		end
		r:setVisible(not far)
		if not far then r:draw() end
		if p.bubbleT > 0 then p.bubbleT -= dt; if p.bubbleT <= 0 and p.tag then p.tag.Enabled = false end end
	end

	----------------------------------------------------------------- the player
	local me = Rig.new(F, W.myLook(), .65, toWorld, K)
	me:setVisible(false)
	P = { x = 0, z = 0, y = 0, vy = 0, yaw = 0, car = nil, phase = 0, cash = LS.get("bj_jta_cash", 0), stars = 0, evadeT = 0, bustT = 0, ground = true, rag = false, anim = nil, landT = 0, speed = 0, run = 0, pushT = 0, pushA = 0 }
	local save = LS.get("bj_jta_save", nil) or { heads = {}, races = 0, best = nil }
	local camYaw, camPitch, lookT = math.pi, .28, 0
	local mode = "menu"
	local function spawnPlayer(at) P.x, P.z = at.X, at.Z; P.y = groundH(at.X, at.Z); P.car = nil; P.rag = false; P.anim = nil; me.rag = false; me.blend = nil; me:setVisible(true); camYaw = 0; P.yaw = math.pi end
	local function flop(c) if P.rag then return end P.rag = true; me:ragdoll(V(c.vx * 1.1, 6, c.vz * 1.1), 3, false, STEP); bang(.4); say("Watch where you're walking!") end
	local function footStep(dt, inp)
		if P.rag or P.anim then return end
		local sp = inp.run and 8 or 4
		local sx, cz = math.sin(camYaw), math.cos(camYaw)
		local mx, mz = -inp.f * sx + inp.r * cz, -inp.f * cz - inp.r * sx
		local l = hypot(mx, mz); if l > 1 then mx /= l; mz /= l end
		P.x += mx * sp * dt; P.z += mz * sp * dt; P.speed = l * sp; P.run = (inp.run and l > .1) and 1 or 0
		if l > .1 then P.yaw += wrapA(math.atan2(mx, mz) - P.yaw) * math.min(1, dt * 12) end
		local g = groundH(P.x, P.z)
		if inp.jump and P.ground then P.vy = 9; P.ground = false; tone(300, 600, .1, "triangle", .04) end
		local was = P.vy
		P.vy -= 28 * dt; P.y += P.vy * dt
		if P.y <= g then if not P.ground and was < -5 then P.landT = .18; noiseB(.15, .3, 400) end P.y = g; P.vy = 0; P.ground = true elseif P.y > g + .05 then P.ground = false end
		for _, b in ipairs(boxes) do if P.y <= b.h then local nx, nz, pen = circleBox(P.x, P.z, .45, b); if nx then P.x += nx * pen; P.z += nz * pen end end end
		for _, t in ipairs(trees) do local dx, dz = P.x - t.x, P.z - t.z; local d = hypot(dx, dz); if d < .45 + t.r and d > 1e-3 then local k = (.45 + t.r - d) / d; P.x += dx * k; P.z += dz * k end end
		for _, c in ipairs(cars) do
			for _, off in ipairs({ 1.2, -1.2 }) do
				local px, pz = c.x + math.sin(c.h) * off, c.z + math.cos(c.h) * off
				local dx, dz = P.x - px, P.z - pz; local d = hypot(dx, dz)
				if d < 1.5 and d > 1e-3 and P.y < c.y + 1.4 then
					if hypot(c.vx, c.vz) > 6 then flop(c) return end
					local k = (1.5 - d) / d; P.x += dx * k; P.z += dz * k
				end
			end
		end
		P.x = math.clamp(P.x, EDGE0, EDGE1); P.z = math.clamp(P.z, EDGE0, EDGE1)
		local st = math.floor(P.phase / math.pi)
		P.phase += dt * P.speed * 2.6
		if P.ground and P.speed > .5 and math.floor(P.phase / math.pi) ~= st then noiseB(.07, P.run and .1 or .06, 700) end
	end
	local function poseMe(dt)
		if P.car and not P.anim then me:setVisible(false) return end
		me:setVisible(true)
		if P.rag then me:draw() return end
		P.landT = math.max(0, P.landT - dt)
		me:pose({ pos = V(P.x, P.y, P.z), yaw = P.yaw, phase = P.phase, speed = P.speed, run = P.run, air = not P.ground and not P.anim, push = P.pushA > 0, crouch = P.landT > 0 and P.landT * 2.5 or 0 })
		me:tickBlend(dt); me:draw()
	end
	local function push()
		if P.car or P.rag or P.anim or mode ~= "play" or P.pushT > 0 then return end
		P.pushT = .6; P.pushA = .3; tone(220, 110, .12, "square", .05)
		local fx, fz = math.sin(P.yaw), math.cos(P.yaw)
		local best, bd = nil, 2.4
		for _, p in ipairs(peds) do
			if p.state ~= "rag" then
				local dx, dz = p.x - P.x, p.z - P.z; local d = hypot(dx, dz)
				if d <= bd and d >= .01 and (dx * fx + dz * fz) / d >= .35 then best = p; bd = d end
			end
		end
		if not best then return end
		knock(best, fx * 9 + rnd(-1, 1), fz * 9 + rnd(-1, 1), 4, true)
		if best.remote then netSend("e", { t = "push", target = best.id, vx = fx * 9, vz = fz * 9, up = 4 }) return end
		noiseB(.15, .35, 1200)
		task.delay(.25, function() if best.rig.model.Parent then bubble(best, pick({ "Oi!", "Rude!", "Why?!", "Hey!", "My hat!" })) end end)
		for _, o in ipairs(cars) do if o.kind == "cop" and hypot(o.x - P.x, o.z - P.z) < 35 then wanted(1) break end end
	end
	local function playerRag()
		if not P.rag then return end
		P.x, P.z, P.y = me.P[3].X, me.P[3].Z, me.P[3].Y
		if me:caught() or (me.ragT > 1.8 and me.still > .6) or me.ragT > 6 then
			local pos, yaw = me:getUp(.6)
			P.rag = false; P.x, P.z = pos.X, pos.Z; P.y = groundH(P.x, P.z); P.yaw = yaw; P.vy = 0; P.ground = true
		end
	end
	local function nearestCar(maxD)
		local best, bd = nil, maxD
		for _, c in ipairs(cars) do local d = hypot(c.x - P.x, c.z - P.z); if not c.remote and d < bd and math.abs(c.y - P.y) < 2 then bd = d; best = c end end
		return best
	end
	local function clampBI(v) return math.clamp(math.floor((v - RW / 2) / SP), 0, N - 1) end
	local speedoF
	local function exitCar()
		local c = P.car
		if not c or P.anim then return end
		if math.abs(c:speed()) > 8 then return say("Slow down first!") end
		radioOff()
		P.anim = { kind = "out", c = c, t = 0 }; speedoF.Visible = false
	end
	local function enterCar()
		if P.anim or P.rag then return end
		if P.car then return exitCar() end
		local c = nearestCar(4.2); if not c then return end
		if c.health <= 0 then return say("That car is wrecked.") end
		if math.abs(c:speed()) > 6 then return say("It's going too fast.") end
		local jack = c.driver ~= nil
		if jack then c.crashT = 3; if c.ai then c.ai.hold = true end end
		P.anim = { kind = "in", c = c, t = 0, jack = jack, fx = P.x, fy = P.y, fz = P.z }
	end
	local function animStep(dt)
		local a = P.anim; if not a then return end
		local c = a.c; a.t += dt
		local sx, sz = math.cos(c.h), -math.sin(c.h)
		local dX, dZ = c.x - sx * 1.75 + math.sin(c.h) * .3, c.z - sz * 1.75 + math.cos(c.h) * .3
		local dY = groundH(c.x, c.z)
		local seX, seY, seZ = c.x - sx * .45, c.y + .2, c.z - sz * .45
		local faceCar = math.atan2(sx, sz)
		if a.kind == "in" then
			if a.t < .35 then local k = a.t / .35; P.x = a.fx + (dX - a.fx) * k; P.z = a.fz + (dZ - a.fz) * k; P.y = dY; P.yaw += wrapA(faceCar - P.yaw) * math.min(1, dt * 14); P.speed = 4; P.phase += dt * 10
			else P.speed = 0; P.yaw = faceCar; c.doorA = math.min(1.15, (a.t - .35) / .2 * 1.15); if not a.opened then a.opened = true; doorSnd() end end
			if a.jack and a.t > .5 and not a.pulled then
				a.pulled = true
				local col = c.headCol or 0xc8102e
				c:setDriver(nil)
				local look = pedLook(); look.c = string.format("#%06x", col)
				local p = newPed({ x = seX, z = seZ, y = c.y + .25, yaw = c.h + math.pi / 2, bi = clampBI(c.x), bj = clampBI(c.z), look = look })
				knock(p, -sx * 7 + c.vx, -sz * 7 + c.vz, 4.5, false)
				P.pushA = .25
				task.delay(.35, function() if p.rig.model.Parent then bubble(p, pick({ "My car!", "Hey!!", "Thief!", "I just washed that!" })) end end)
				local cop = false
				for _, o in ipairs(cars) do if o.kind == "cop" and o ~= c and hypot(o.x - P.x, o.z - P.z) < 55 then cop = true end end
				if c.kind == "cop" then wanted(2) elseif cop or math.random() < .25 then wanted(1) end
				c.ai = nil; c.crashT = 0
			end
			if a.t > .62 and a.t < .85 then local k = (a.t - .62) / .23; P.x = dX + (seX - dX) * k; P.z = dZ + (seZ - dZ) * k; P.y = dY + (seY - dY) * k * .6 end
			if a.t >= .85 and not a.done then a.done = true; P.car = c; c:setDriver("player", tonumber(W.myLook().c:sub(2), 16)); c.ai = nil; speedoF.Visible = true; radioOn(); tone(55, 120, .55, "sawtooth", .06); noiseB(.3, .15, 300) end
			if a.t > .85 then c.doorA = math.max(0, 1.15 - (a.t - .85) / .2 * 1.15) end
			if a.t > 1.1 then c.doorA = 0; doorSnd(); P.anim = nil end
		else
			if a.t < .2 then c.doorA = a.t / .2 * 1.15
			elseif not a.out then a.out = true; doorSnd(); P.car = nil; c:setDriver(nil); P.x, P.z, P.y = seX, seZ, seY; P.yaw = faceCar + math.pi end
			if a.t >= .2 and a.t < .5 then local k = (a.t - .2) / .3; P.x = seX + (dX - seX) * k; P.z = seZ + (dZ - seZ) * k; P.y = seY + (dY - seY) * k; P.speed = 4; P.phase += dt * 10 end
			if a.t >= .5 then P.speed = 0; c.doorA = math.max(0, 1.15 - (a.t - .5) / .2 * 1.15) end
			if a.t > .75 then c.doorA = 0; doorSnd(); P.anim = nil; P.ground = true; P.vy = 0; camYaw = c.h + math.pi end
		end
	end

	----------------------------------------------------------------- traffic and police
	local TRAFFIC_N = UIS.TouchEnabled and 9 or 16
	local DIRS = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }
	local function nodeX(i) return i * SP end
	local function dirFromH(h) local x, z = math.floor(math.sin(h) + .5), math.floor(math.cos(h) + .5); for k, d in ipairs(DIRS) do if d[1] == x and d[2] == z then return k end end return 1 end
	local function laneSpawn(minD, maxD)
		for _ = 1, 40 do
			local vertical, line, along, dir = math.random() < .5, math.random(0, N), rnd(10, CITY - 10), math.random() < .5 and 1 or -1
			local x = vertical and nodeX(line) + dir * LANE or along
			local z = vertical and along or nodeX(line) - dir * LANE
			local d = hypot(x - P.x, z - P.z)
			if d >= minD and d <= maxD then
				local ok = true
				for _, c in ipairs(cars) do if hypot(c.x - x, c.z - z) < 10 then ok = false end end
				if ok then return { x = x, z = z, h = vertical and (dir > 0 and 0 or math.pi) or (dir > 0 and math.pi / 2 or -math.pi / 2) } end
			end
		end
	end
	local function nodeAhead(c)
		local d = DIRS[c.ai.dir]
		local i, jj = math.floor(c.x / SP + .5), math.floor(c.z / SP + .5)
		if d[1] ~= 0 then i = d[1] > 0 and math.floor(c.x / SP + .2) + 1 or math.ceil(c.x / SP - .2) - 1
		else jj = d[2] > 0 and math.floor(c.z / SP + .2) + 1 or math.ceil(c.z / SP - .2) - 1 end
		return i, jj
	end
	local function nextTarget(c, first)
		local i, jj
		if first then i, jj = nodeAhead(c)
		else
			local opts = {}
			for k = 1, 4 do
				if k ~= (c.ai.dir + 1) % 4 + 1 then
					local ni, nj = c.ai.ni + DIRS[k][1], c.ai.nj + DIRS[k][2]
					if ni >= 0 and ni <= N and nj >= 0 and nj <= N then table.insert(opts, k) end
				end
			end
			local k = (math.random() < .55 and table.find(opts, c.ai.dir)) and c.ai.dir or pick(opts)
			c.ai.dir = k; i = c.ai.ni + DIRS[k][1]; jj = c.ai.nj + DIRS[k][2]
		end
		c.ai.ni = math.clamp(i, 0, N); c.ai.nj = math.clamp(jj, 0, N)
	end
	local function spawnTraffic()
		local s = laneSpawn(70, 150); if not s then return end
		local c = Car.new(math.random() < .12 and "taxi" or math.random() < .1 and "sport" or "car")
		c.x, c.z, c.h = s.x, s.z, s.h
		c:setDriver("ai", tonumber(pedLook().c:sub(2), 16))
		c.ai = { dir = dirFromH(s.h) }; nextTarget(c, true)
		c.vx = math.sin(c.h) * 9; c.vz = math.cos(c.h) * 9
	end
	local function trafficAI(c, dt)
		local ai = c.ai
		if c.crashT > 0 then c.crashT -= dt; return { throttle = 0, steer = 0, hand = true } end
		local d = DIRS[ai.dir]; local rx, rz = -d[2], d[1]
		local tx, tz = nodeX(ai.ni) - rx * LANE, nodeX(ai.nj) - rz * LANE
		local lx = d[1] ~= 0 and c.x + d[1] * 8 or nodeX(ai.ni) - rx * LANE
		local lz = d[2] ~= 0 and c.z + d[2] * 8 or nodeX(ai.nj) - rz * LANE
		local dist = d[1] ~= 0 and (tx - c.x) * d[1] or (tz - c.z) * d[2]
		local ax, az = dist < 9 and tx or lx, dist < 9 and tz or lz
		if dist < 4 then nextTarget(c, false) end
		local want = math.atan2(ax - c.x, az - c.z)
		local steer = math.clamp(wrapA(want - c.h) * 2.2, -1, 1)
		local target = dist < 12 and 6.5 or 11
		for _, o in ipairs(cars) do
			if o ~= c then
				local dx, dz = o.x - c.x, o.z - c.z; local dd = hypot(dx, dz)
				if dd <= 13 and dd > 0 and (dx * math.sin(c.h) + dz * math.cos(c.h)) / dd > .85 then target = math.min(target, math.max(0, dd - 6)) end
			end
		end
		if not P.car and hypot(P.x - c.x, P.z - c.z) < 9 then
			local dx, dz = P.x - c.x, P.z - c.z
			if (dx * math.sin(c.h) + dz * math.cos(c.h)) / hypot(dx, dz) > .8 then target = 0; if math.random() < .01 then honk(c) end end
		end
		local sp = c:speed()
		local throttle = sp < target - 1 and .7 or sp > target + 1 and -.6 or 0
		if math.abs(sp) < .4 and target > 3 then c.stuckT += dt; if c.stuckT > 6 then c.dead = true end else c.stuckT = 0 end
		return { throttle = throttle, steer = steer }
	end
	local function copAI(c, dt)
		if c.crashT > 0 then c.crashT -= dt; if c.crashT < 1 then return { throttle = -1, steer = 1 } end end
		local tx0 = P.car and P.car.x + P.car.vx * .4 or P.x
		local tz0 = P.car and P.car.z + P.car.vz * .4 or P.z
		local dist = hypot(tx0 - c.x, tz0 - c.z)
		local tx, tz = tx0, tz0
		if dist > 26 then
			local i, jj = math.floor(c.x / SP + .5), math.floor(c.z / SP + .5)
			local pi, pj = math.floor(tx0 / SP + .5), math.floor(tz0 / SP + .5)
			local onX, onZ = math.abs(c.z - jj * SP) < 7, math.abs(c.x - i * SP) < 7
			if onX and (pi ~= i or not onZ) then tx = (pi > i and i + 1 or pi < i and i - 1 or i) * SP; tz = jj * SP
			elseif onZ then tz = (pj > jj and jj + 1 or pj < jj and jj - 1 or jj) * SP; tx = i * SP end
			if hypot(tx - c.x, tz - c.z) < 7 then tx, tz = tx0, tz0 end
		end
		local want = math.atan2(tx - c.x, tz - c.z)
		local steer = math.clamp(wrapA(want - c.h) * 2.5, -1, 1)
		local throttle = (math.abs(wrapA(want - c.h)) > 1.6 and dist > 12) and .4 or 1
		if math.abs(c:speed()) < 1 and throttle > 0 then c.stuckT += dt; if c.stuckT > 1.2 then c.revT = 1.2; c.stuckT = 0 end else c.stuckT = 0 end
		if c.revT > 0 then c.revT -= dt; return { throttle = -1, steer = -steer } end
		return { throttle = throttle, steer = steer, hand = dist < 10 and math.abs(wrapA(want - c.h)) > .9 }
	end
	local function spawnCop()
		local s = laneSpawn(80, 130) or laneSpawn(60, 200); if not s then return end
		local c = Car.new("cop"); c.x, c.z = s.x, s.z; c.h = math.atan2(P.x - s.x, P.z - s.z)
		c:setDriver("cop", 0x173063); c.ai = { cop = true }
	end
	local starsF
	function wanted(n, add)
		local was = P.stars
		P.stars = math.min(5, add and P.stars + n or math.max(P.stars, n))
		if P.stars > was then P.evadeT = 0; tone(880, 660, .2, "square", .05); tone(880, 660, .2, "square", .05, .25) end
	end
	local busted
	local function updatePolice(dt)
		local cops = {}
		for _, c in ipairs(cars) do if c.kind == "cop" and c.ai then table.insert(cops, c) end end
		local want = P.stars > 0 and math.min(6, P.stars + (P.stars > 2 and 1 or 0)) or 0
		if #cops < want and math.random() < dt * 1.2 then spawnCop() end
		for _, c in ipairs(cops) do local d = hypot(c.x - P.x, c.z - P.z); if (P.stars == 0 and d > 60) or d > 220 then c.dead = true end end
		if P.stars == 0 then P.bustT = 0 return end
		local seen = false
		for _, c in ipairs(cops) do if hypot(c.x - P.x, c.z - P.z) < 55 then seen = true end end
		if seen then P.evadeT = 0 else P.evadeT += dt; if P.evadeT > 6 + P.stars * 3.5 then P.stars = 0; P.evadeT = 0; say("You lost them."); tone(523, 523, .2, "triangle", .07); tone(784, 784, .3, "triangle", .07, .15) end end
		local px, pz = P.car and P.car.x or P.x, P.car and P.car.z or P.z
		local near = false
		for _, c in ipairs(cops) do if hypot(c.x - px, c.z - pz) < (P.car and 6 or 4.5) then near = true end end
		local slow = (not P.car) or math.abs(P.car:speed()) < 4 or P.car.health <= 0
		if near and slow then P.bustT += dt else P.bustT = math.max(0, P.bustT - dt * 2) end
		if P.bustT > (P.car and 2.2 or 1) then busted() end
	end

	----------------------------------------------------------------- missions, stunts, collectibles
	local mission = nil
	local saveAll = function() LS.set("bj_jta_cash", P.cash); LS.set("bj_jta_save", save) end
	local cashUpL
	local function cash(n)
		if n > 0 then tone(1047, 1047, .06, "square", .05); tone(1568, 1568, .12, "square", .05, .06) end
		P.cash += n; saveAll()
		cashUpL.Text = (n >= 0 and "+$" or "-$") .. math.abs(n); cashUpL.TextTransparency = 0
		task.delay(1.2, function() cashUpL.TextTransparency = 1 end)
	end
	function stunt(air) local pay = math.floor(air * 40 + .5); cash(pay); bigText("STUNT BONUS", string.format("%.1fs in the air · +$%d", air, pay), "#ffe14a", 1600) end
	local function ring(col)
		local m = Instance.new("Model")
		local b = B.cyl(0, 0, 0, 2.2, .1, col, { Parent = m, Transparency = .4, Material = Enum.Material.Neon }); m.PrimaryPart = b
		B.cyl(0, 1.5, 0, 2.2, 3, col, { Parent = m, Transparency = .65, Material = Enum.Material.Neon })
		m.Parent = F
		return m
	end
	local function placeModel(m, x, y, z) m:PivotTo(CFrame.new(toWorld(V(x, y, z))) * CFrame.Angles(0, 0, math.pi / 2)) end
	local startMarks = { pizza = ring(0xffc21a), race = ring(0x35c9f0), respray = ring(0x3ddc84) }
	for k, g in pairs(startMarks) do placeModel(g, markers[k].X, (k == "race" and CURB or 0) + .05, markers[k].Z) end
	local jobTarget = ring(0xff3b8a); placeModel(jobTarget, 0, -50, 0)
	local function hoop(col, thick, tr)
		local m = Instance.new("Model")
		for k = 0, 15 do
			local a = k / 16 * math.pi * 2
			local p = B.box(0, 0, 0, 2.1, thick * 2, thick * 2, col, { Parent = m, Material = Enum.Material.Neon, Transparency = tr })
			p.CFrame = CFrame.new(V(math.cos(a) * 5, math.sin(a) * 5, 0) * K) * CFrame.Angles(0, 0, a + math.pi / 2)
		end
		local c = B.box(0, 0, 0, .05, .05, .05, 0, { Parent = m, Transparency = 1 }); c.CFrame = CFrame.new(); m.PrimaryPart = c
		m.Parent = F
		return m
	end
	local cpRing, cpNext = hoop(0x35c9f0, .4, 0), hoop(0x35c9f0, .3, .65)
	local function hide(m) m:PivotTo(CFrame.new(toWorld(V(0, -60, 0)))) end
	hide(cpRing); hide(cpNext)
	local missionF, mText, mTime
	local function endMission()
		if mission and mission.rivals then for _, r in ipairs(mission.rivals) do r:setDriver("ai", r.headCol); r.ai = { dir = dirFromH(r.h) }; nextTarget(r, true) end end
		mission = nil; hide(jobTarget); hide(cpRing); hide(cpNext); missionF.Visible = false
	end
	local function failMission(why) if not mission then return end if why then bigText("MISSION FAILED", why, "#ff3b3b") end endMission() end
	local function nextDelivery()
		for _ = 1, 50 do
			local i, jj, side = math.random(0, N - 1), math.random(0, N - 1), math.random(0, 3)
			local x0, z0, f = blockX(i), blockX(jj), rnd(.2, .8) * BL
			local pt = side == 0 and { x0 + f, z0 - 1 } or side == 1 and { x0 + BL + 1, z0 + f } or side == 2 and { x0 + f, z0 + BL + 1 } or { x0 - 1, z0 + f }
			local d = hypot(pt[1] - P.x, pt[2] - P.z)
			if d >= 60 and not isPark(i, jj) then mission.target = V(pt[1], 0, pt[2]); mission.t = 18 + d / 9; placeModel(jobTarget, pt[1], .05, pt[2]) return end
		end
	end
	local function startPizza()
		if not P.car then say("Get a car first, the pizzas are hot.") return end
		mission = { type = "pizza", left = 4, done = 0, t = 0 }; nextDelivery(); missionF.Visible = true
		bigText("PIZZA JOB", "Deliver 4 pizzas. Fast.", "#ffc21a")
	end
	local function showCP()
		local m = mission; if not m or m.type ~= "race" then return end
		local a, b = m.route[m.cp], m.route[m.cp + 1]
		if a then local prev = m.route[m.cp - 1] or V(4 * SP, 0, 4 * SP + 10); cpRing:PivotTo(CFrame.new(toWorld(V(a.X, 4, a.Z))) * CFrame.Angles(0, math.atan2(a.X - prev.X, a.Z - prev.Z), 0)); for _, p in ipairs(cpRing:GetChildren()) do if p.Transparency < 1 then p.Color = m.cp == #m.route and W.hex(0xffe14a) or W.hex(0x35c9f0) end end else hide(cpRing) end
		if b then cpNext:PivotTo(CFrame.new(toWorld(V(b.X, 4, b.Z))) * CFrame.Angles(0, math.atan2(b.X - a.X, b.Z - a.Z), 0)) else hide(cpNext) end
	end
	local function startRace()
		if not P.car then say("You need a car to race.") return end
		local i, jj, dir = 4, 4, 4
		local route = {}
		for _ = 1, 9 do
			local opts = {}; for q = 1, 4 do if q ~= (dir + 1) % 4 + 1 then table.insert(opts, q) end end
			for _ = 1, 20 do
				local q = pick(opts); local len = math.random(1, 3)
				local ni, nj = i + DIRS[q][1] * len, jj + DIRS[q][2] * len
				if ni >= 0 and nj >= 0 and ni <= N and nj <= N then i, jj, dir = ni, nj, q; table.insert(route, V(i * SP, 0, jj * SP)); break end
			end
		end
		local st = V(4 * SP, 0, 4 * SP + 10)
		P.car.x = st.X + LANE; P.car.z = st.Z; P.car.h = math.pi; P.car.vx = 0; P.car.vz = 0; P.car.y = 0
		local rivals = {}
		for k = 1, 3 do
			local c = Car.new("sport", pick(CAR_COLS))
			c.x = st.X + ({ -LANE, LANE, -LANE })[k]; c.z = st.Z + ({ 0, 6, 6 })[k]; c.h = math.pi
			c:setDriver("racer", tonumber(pedLook().c:sub(2), 16)); c.ai = { racer = true, cp = 1, skill = rnd(.82, .95) }
			table.insert(rivals, c)
		end
		mission = { type = "race", route = route, cp = 1, rivals = rivals, t = 0, count = 3.5, place = 1 }
		missionF.Visible = true
		bigText("STREET RACE", "First across the line wins $300.", "#35c9f0"); showCP()
	end
	local function racerAI(c, dt)
		local m = mission; local t = m.route[c.ai.cp]
		if not t then return { throttle = -1, steer = 0, hand = true } end
		if m.count > 0 then return { throttle = 0, steer = 0 } end
		local d = hypot(t.X - c.x, t.Z - c.z)
		if d < 7 then c.ai.cp += 1; if c.ai.cp > #m.route then c.ai.done = m.t end end
		local n = m.route[c.ai.cp + 1]
		local want = math.atan2(t.X - c.x, t.Z - c.z)
		local steer = math.clamp(wrapA(want - c.h) * 2.4, -1, 1)
		local turn = n and math.abs(wrapA(math.atan2(n.X - t.X, n.Z - t.Z) - math.atan2(t.X - c.x, t.Z - c.z))) or 0
		local cap = (d < 22 and turn > .6) and 13 or 38 * c.ai.skill
		return { throttle = c:speed() < cap and 1 or -.8, steer = steer, hand = d < 14 and turn > 1 }
	end
	local function finishRace()
		local m = mission
		local place = 1; for _, r in ipairs(m.rivals) do if r.ai and r.ai.done then place += 1 end end
		local pay = ({ 300, 150, 75, 0 })[place]
		cash(pay)
		if place == 1 then save.races += 1; if not save.best or m.t < save.best then save.best = m.t end saveAll() end
		bigText(place == 1 and "YOU WON!" or ({ "", "2nd place", "3rd place", "Last place" })[place], string.format("%.1fs", m.t) .. (pay > 0 and (" · +$" .. pay) or ""), place == 1 and "#3ddc84" or "#35c9f0")
		endMission()
	end
	local function missionStep(dt)
		local m = mission; if not m then return end
		if m.type == "pizza" then
			m.t -= dt
			local pos = P.car or P
			mText.Text = "Deliver the pizza · " .. m.done .. "/" .. (m.done + m.left); mTime.Text = math.max(0, math.floor(m.t)) .. "s"
			if m.t <= 0 then return failMission("The pizza went cold.") end
			if hypot(pos.x - m.target.X, pos.z - m.target.Z) < 4 and math.abs(P.car and P.car:speed() or 0) < 8 then
				local pay = 40 + math.floor(m.t * 2); cash(pay); m.done += 1; m.left -= 1; tone(660, 660, .1, "square", .06); tone(990, 990, .15, "square", .06, .1)
				if m.left <= 0 then hide(jobTarget); mission = nil; missionF.Visible = false; bigText("JOB DONE", "Big John is proud. Probably.", "#3ddc84")
				else say("+$" .. pay .. ". Next one!"); nextDelivery() end
			end
		elseif m.type == "race" then
			if m.count > 0 then
				local before = math.ceil(m.count); m.count -= dt; local now = math.ceil(m.count)
				if now ~= before then if now > 0 then tone(440, 440, .15, "square", .07); bigText(tostring(now), "", "#35c9f0", 700) else tone(880, 880, .3, "square", .08); bigText("GO!", "", "#3ddc84", 800) end end
				if P.car then P.car.vx = 0; P.car.vz = 0 end
				mText.Text = "Get ready…"; mTime.Text = ""
				return
			end
			m.t += dt
			local c = P.car; if not c then return failMission("You left your car.") end
			local t = m.route[m.cp]
			if t and hypot(t.X - c.x, t.Z - c.z) < 7 then m.cp += 1; tone(990, 1320, .12, "triangle", .07); if m.cp > #m.route then return finishRace() end showCP() end
			local function prog(cp, x, z) local tg = m.route[math.min(cp, #m.route)]; return cp * 1000 - hypot(tg.X - x, tg.Z - z) end
			local mine = prog(m.cp, c.x, c.z)
			local place = 1
			for _, r in ipairs(m.rivals) do if (r.ai and r.ai.done) or prog(r.ai and r.ai.cp or 1, r.x, r.z) > mine then place += 1 end end
			m.place = place
			mText.Text = "Checkpoint " .. m.cp .. "/" .. #m.route .. " · " .. ({ "1st", "2nd", "3rd", "4th" })[place]; mTime.Text = string.format("%.1fs", m.t)
		end
	end
	local function respray()
		if not P.car then return end
		if P.cash < 100 then return say("A respray costs $100.") end
		if math.abs(P.car:speed()) > 4 then return end
		cash(-100); P.stars = 0; P.evadeT = 0; P.car.health = 100; P.car:repaint(pick(CAR_COLS))
		bigText("NEW PAINT", "The police won't recognise you now.", "#3ddc84")
		for _, c in ipairs(cars) do if c.kind == "cop" then c.dead = true end end
		P.car.vx = 0; P.car.vz = 0; P.car.x = markers.respray.X; P.car.z = markers.respray.Z - 10; P.car.h = math.pi
	end
	-- golden Big John heads hidden around the city
	local HEADS = {}
	do
		local spots = {}
		for _, p in ipairs(PARKS) do table.insert(spots, { center(p[1]) + 9, center(p[2]) - 9 }) end
		for _, r in ipairs(ramps) do table.insert(spots, { r.cx + (r.along == "x" and r.len / 2 + 11 or 0), r.cz + (r.along == "z" and r.len / 2 + 11 or 0), 4 }) end
		for _, s in ipairs({ { -8, -8 }, { CITY + 8, -8 }, { -8, CITY + 8 }, { CITY + 8, CITY + 8 }, { CITY / 2, -10 } }) do table.insert(spots, s) end
		for k, s in ipairs(spots) do
			local m = Instance.new("Model")
			local h = B.box(0, 0, 0, 1.1, .95, 1, Color3.fromRGB(255, 220, 80), { Parent = m, Material = Enum.Material.Neon }); m.PrimaryPart = h
			for _, sx in ipairs({ -1, 1 }) do local e = B.box(sx * .22, .1, .51, .18, .18, .05, 0x3a2a00, { Parent = m }) end
			m:PivotTo(CFrame.new(B.pos(0, 0, 0))); m.Parent = F
			local got = table.find(save.heads, k - 1) ~= nil
			table.insert(HEADS, { m = m, k = k - 1, x = s[1], z = s[2], y = (s[3] or 1.4) + CURB, got = got, ry = 0 })
			if got then m.Parent = nil end
		end
	end

	----------------------------------------------------------------- HUD
	local topR = UI.new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 64), Size = UDim2.fromOffset(220, 90), BackgroundTransparency = 1, ZIndex = 30 }, hudF)
	local cashL = W.hudText(topR, 34, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(220, 38), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Color3.fromRGB(120, 230, 120) })
	starsF = UI.new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 42), Size = UDim2.fromOffset(150, 26), BackgroundTransparency = 1, ZIndex = 30 }, topR)
	local starIcons = {}
	for k = 1, 5 do local s = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(15 + (k - 1) * 30, 13), Size = UDim2.fromOffset(16, 16), Rotation = 45, BackgroundColor3 = Color3.fromRGB(60, 60, 60), BackgroundTransparency = .3, ZIndex = 31 }, starsF); UI.stroke(s, Color3.new(0, 0, 0), 2); starIcons[k] = s end
	cashUpL = W.hudText(topR, 22, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 70), Size = UDim2.fromOffset(220, 24), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Color3.fromRGB(120, 230, 120), TextTransparency = 1 })
	missionF = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 64), Size = UDim2.fromOffset(380, 56), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .45, Visible = false, ZIndex = 30 }, hudF)
	UI.corner(missionF, 12)
	mText = UI.label(missionF, "", 16, { Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 4), FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), ZIndex = 31 })
	mTime = UI.label(missionF, "", 15, { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 30), FontFace = UI.B, TextColor3 = UI.HI, ZIndex = 31 })
	-- minimap: a round, rotating map like the website's canvas
	local mini = UI.new("CanvasGroup", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -16), Size = UDim2.fromOffset(160, 160), BackgroundColor3 = Color3.fromRGB(122, 140, 122), ZIndex = 30 }, hudF)
	UI.corner(mini, 80); UI.stroke(mini, Color3.new(0, 0, 0), 3).Transparency = .4
	local mapSc = .55
	local mapInner = UI.new("Frame", { AnchorPoint = Vector2.new(0, 0), Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, ZIndex = 30 }, mini)
	local mapWorld = UI.new("Frame", { Size = UDim2.fromOffset((CITY + 800) * mapSc, (CITY + 800) * mapSc), Position = UDim2.fromOffset(-400 * mapSc, -400 * mapSc), BackgroundColor3 = W.hex(0x2d8fc0), BorderSizePixel = 0, ZIndex = 30 }, mapInner)
	local function mrect(x, z, w, d, col) return UI.new("Frame", { Position = UDim2.fromOffset((x + 400) * mapSc, (z + 400) * mapSc), Size = UDim2.fromOffset(w * mapSc, d * mapSc), BackgroundColor3 = W.hex(col), BorderSizePixel = 0, ZIndex = 31 }, mapWorld) end
	mrect(-18, -18, CITY + 36, CITY + 36, 0x7a8c7a)
	for i = 0, N - 1 do for jj = 0, N - 1 do mrect(blockX(i), blockX(jj), BL, BL, isPark(i, jj) and 0x5aa84a or 0xc9c3b5) end end
	local function micon(col, text)
		local d = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(16 / 1, 16), BackgroundColor3 = Color3.fromHex(col), ZIndex = 33 }, mapWorld); UI.corner(d, 8)
		if text then UI.label(d, text, 11, { Size = UDim2.fromScale(1, 1), FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), ZIndex = 34 }) end
		return d
	end
	local function mplace(d, x, z) d.Position = UDim2.fromOffset((x + 400) * mapSc, (z + 400) * mapSc) end
	local icP, icR, icS, icJ = micon("#e8a000", "P"), micon("#1a8fb0", "R"), micon("#1f9d55", "$"), micon("#ff3b8a", "!")
	mplace(icP, markers.pizza.X, markers.pizza.Z); mplace(icR, markers.race.X, markers.race.Z); mplace(icS, markers.respray.X, markers.respray.Z)
	local copDots = {}
	local arrow = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(10, 14), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 36 }, mini)
	UI.new("UICorner", { CornerRadius = UDim.new(.5, 0) }, arrow)
	local function minimap()
		local cx, cz = P.car and P.car.x or P.x, P.car and P.car.z or P.z
		local rot = P.car and P.car.h or camYaw + math.pi
		-- the website rotates by (rot - pi) then puts the player in the middle
		mapInner.Position = UDim2.fromOffset(80, 80)
		mapInner.Rotation = math.deg(rot - math.pi)
		mapWorld.Position = UDim2.fromOffset(-(cx + 400) * mapSc, -(cz + 400) * mapSc)
		icP.Visible = not mission; icR.Visible = not mission
		icJ.Visible = mission ~= nil and mission.type == "pizza"
		if icJ.Visible then mplace(icJ, mission.target.X, mission.target.Z) end
		local blink = math.floor(os.clock() / .2) % 2 == 1
		local n = 0
		for _, c in ipairs(cars) do
			if c.kind == "cop" and c.ai then
				n += 1
				local d = copDots[n]; if not d then d = micon("#ff2030"); d.Size = UDim2.fromOffset(9, 9); copDots[n] = d end
				d.Visible = true; d.BackgroundColor3 = blink and W.hex(0xff2030) or W.hex(0x2060ff); mplace(d, c.x, c.z)
			end
		end
		for k = n + 1, #copDots do copDots[k].Visible = false end
	end
	speedoF = UI.new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.fromOffset(140, 70), BackgroundTransparency = 1, Visible = false, ZIndex = 30 }, hudF)
	local mphL = W.hudText(speedoF, 44, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -40, 0, 0), Size = UDim2.fromOffset(100, 48), TextXAlignment = Enum.TextXAlignment.Right })
	UI.label(speedoF, "mph", 14, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 26), Size = UDim2.fromOffset(36, 18), FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), ZIndex = 31 })
	local hpb = UI.new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0), Size = UDim2.fromOffset(140, 10), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .4, ZIndex = 31 }, speedoF)
	UI.corner(hpb, 5)
	local hp = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(80, 220, 90), ZIndex = 32 }, hpb); UI.corner(hp, 5)
	local hintL = W.hudText(hudF, 18, { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -24), Size = UDim2.new(1, 0, 0, 22) })
	local function hud()
		cashL.Text = "$" .. math.max(0, P.cash)
		local fl = P.stars > 0 and P.evadeT > 1 and math.floor(os.clock() / .25) % 2 == 1
		for k, s in ipairs(starIcons) do
			local on = k <= P.stars
			s.BackgroundColor3 = on and (fl and Color3.fromRGB(120, 100, 40) or Color3.fromRGB(255, 220, 70)) or Color3.fromRGB(60, 60, 60)
			s.BackgroundTransparency = on and 0 or .3
		end
		if P.car then mphL.Text = tostring(math.floor(math.abs(P.car:speed()) * 2.237 + .5)); hp.Size = UDim2.fromScale(math.max(0, P.car.health) / 100, 1) end
		local near = nearestCar(4.2)
		local pad = UIS.GamepadEnabled and UIS:GetLastInputType().Name:find("Gamepad")
		local key = UIS.TouchEnabled and "Tap CAR" or pad and "Press X" or "Press E"
		hintL.Text = mode ~= "play" and "" or P.car and "" or near and (near.driver and (key .. " to steal this car") or (key .. " to get in")) or ""
		if not mission and (hypot(P.x - markers.pizza.X, P.z - markers.pizza.Z) < 4 or (P.car and hypot(P.car.x - markers.pizza.X, P.car.z - markers.pizza.Z) < 5)) then hintL.Text = P.car and "Pizza job starting…" or "Pizza job: get a car and drive in" end
	end


	do
	----------------------------------------------------------------- online: everyone in John City together
	-- You join a shared city as soon as you play (up to 10 people). Other players show up as people on the pavement
	-- or in their own cars; you can push them, bump them with your car, and hear their horns.
	local Players = game:GetService("Players")
	local Look = require(BJ:WaitForChild("JohnLook"))
	local Room = BJ:WaitForChild("Remotes"):WaitForChild("Room")
	local NET = { on = false, peers = {}, last = 0, conns = {} }
	local onlineL = UI.label(gui, "", 14, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, UIS.TouchEnabled and -300 or -150), Size = UDim2.fromOffset(240, 0), AutomaticSize = Enum.AutomaticSize.Y, TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Bottom, FontFace = UI.B, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = .3, ZIndex = 30, Visible = false }); j:add(onlineL)
	netSend = function(kind, obj) if NET.on then Room:FireServer({ t = "pub", k = kind, m = obj }) end end
	local function peerTag(model, name)
		local tag = Instance.new("BillboardGui"); tag.Size = UDim2.fromOffset(150, 24); tag.StudsOffsetWorldSpace = V(0, 2.6, 0); tag.AlwaysOnTop = true; tag.MaxDistance = 140; tag.Adornee = model:FindFirstChild("Head") or model.PrimaryPart; tag.Parent = model
		local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundColor3 = Color3.fromRGB(31, 157, 85); tl.BackgroundTransparency = .2; tl.TextColor3 = Color3.new(1, 1, 1); tl.TextScaled = true; tl.FontFace = UI.B; tl.Text = name; tl.Parent = tag
		Instance.new("UICorner", tl).CornerRadius = UDim.new(0, 8)
		return tag
	end
	local function dropPeer(id)
		local q = NET.peers[id]; if not q then return end
		if q.ped then removePed(q.ped) end
		if q.car then q.car:remove() end
		NET.peers[id] = nil
	end
	local function onPeer(from, name, m)
		local q = NET.peers[from]
		if not q then
			local a = type(m.a) == "table" and m.a or {}
			q = { id = from, name = name, look = Look.sanitize({ c = a[1], h = a[2], s = a[3] }), seen = os.clock() }
			NET.peers[from] = q
			toast(name .. " is in John City")
		end
		q.seen = os.clock()
		local x, z, y = tonumber(m.x) or 0, tonumber(m.z) or 0, tonumber(m.y) or CURB
		-- on foot: a person that walks where they walk
		if not q.ped then
			q.ped = newPed({ look = q.look, x = x, z = z, y = y, yaw = tonumber(m.yaw) or 0 })
			q.ped.remote = true; q.ped.state = "remote"; q.ped.id = from; q.ped.name = name
			peerTag(q.ped.rig.model, name)
		end
		local p = q.ped
		p.tx, p.tz, p.ty, p.tyaw, p.tsp, p.hideRemote = x, z, y, tonumber(m.yaw) or 0, tonumber(m.sp) or 0, m.car ~= nil
		if m.rg == 1 and p.state ~= "rag" and not p.hideRemote then knock(p, 0, 0, 2, true) end
		-- in a car: their car, moved by them
		local cm = type(m.car) == "table" and m.car or nil
		if cm then
			local kind = ({ car = true, taxi = true, sport = true, cop = true })[cm.k] and cm.k or "car"
			if q.car and q.car.kind ~= kind then q.car:remove(); q.car = nil end
			if not q.car then
				q.car = Car.new(kind, tonumber(cm.c)); q.car.remote = true
				q.car:setDriver("remote", tonumber(q.look.c:sub(2), 16))
				q.car.x, q.car.z, q.car.y, q.car.h = tonumber(cm.x) or x, tonumber(cm.z) or z, tonumber(cm.y) or 0, tonumber(cm.h) or 0
			end
			local c = q.car
			c.tx, c.tz, c.ty, c.th = tonumber(cm.x) or c.x, tonumber(cm.z) or c.z, tonumber(cm.y) or c.y, tonumber(cm.h) or c.h
			c.vx, c.vz = tonumber(cm.vx) or 0, tonumber(cm.vz) or 0
		elseif q.car then q.car:remove(); q.car = nil end
	end
	local function onEvent(from, name, m)
		local q = NET.peers[from]
		if (m.t == "push" or m.t == "hit") and m.target == Players.LocalPlayer.UserId then
			if mode ~= "play" or P.car or P.rag or P.anim then return end
			P.rag = true; me:ragdoll(V(tonumber(m.vx) or 0, tonumber(m.up) or 5, tonumber(m.vz) or 0), 3, m.t == "push", STEP)
			bang(m.t == "hit" and .6 or .3)
			say(m.t == "push" and (name .. " pushed you!") or (name .. " ran you over!"))
		elseif m.t == "honk" and q and q.car then honk(q.car)
		elseif m.t == "blast" and q and WEAPON_FX then WEAPON_FX(m, q)
		end
	end
	-- smooth the other players between updates (called every frame)
	netStep = function(dt)
		if not NET.on then return end
		local now = os.clock()
		if now - NET.last > .1 and mode == "play" then
			NET.last = now
			local lk = W.myLook()
			local msg = { a = { lk.c, lk.h, lk.s }, x = math.floor(P.x * 100) / 100, z = math.floor(P.z * 100) / 100, y = math.floor(P.y * 100) / 100, yaw = math.floor(P.yaw * 100) / 100, sp = math.floor(P.speed * 10) / 10, rg = P.rag and 1 or 0 }
			local c = P.car
			if c and not P.anim then msg.car = { k = c.kind, c = c.col, x = math.floor(c.x * 100) / 100, z = math.floor(c.z * 100) / 100, y = math.floor(c.y * 100) / 100, h = math.floor(c.h * 1000) / 1000, vx = math.floor(c.vx * 10) / 10, vz = math.floor(c.vz * 10) / 10 } end
			netSend("p", msg)
		end
		local names = {}
		for id, q in pairs(NET.peers) do
			if now - q.seen > 6 then toast(q.name .. " left John City"); dropPeer(id)
			else
				table.insert(names, q.name)
				local c = q.car
				if c and c.tx then
					local k = math.min(1, dt * 10)
					c.x += (c.tx - c.x) * k; c.z += (c.tz - c.z) * k; c.y += (c.ty - c.y) * k; c.h += wrapA(c.th - c.h) * k
				end
			end
		end
		onlineL.Text = #names > 0 and ("Online: " .. table.concat(names, ", ")) or ""
		onlineL.Visible = #names > 0 and mode == "play"
	end
	local function remotePedStepImpl(p, dt)
		local k = math.min(1, dt * 10)
		p.x += ((p.tx or p.x) - p.x) * k; p.z += ((p.tz or p.z) - p.z) * k; p.y += ((p.ty or p.y) - p.y) * k
		p.yaw += wrapA((p.tyaw or p.yaw) - p.yaw) * k
		local sp = p.tsp or 0
		p.phase += dt * sp * 4.2
		p.rig:setVisible(not p.hideRemote)
		if not p.hideRemote then p.rig:pose({ pos = V(p.x, p.y, p.z), yaw = p.yaw, phase = p.phase, speed = sp, run = sp > 5 and 1 or 0 }); p.rig:tickBlend(dt); p.rig:draw() end
	end
	netJoin = function()
		if NET.on then return end
		NET.on = true
		table.insert(NET.conns, Room.OnClientEvent:Connect(function(from, name, kind, m)
			if type(m) ~= "table" or not NET.on then return end
			if kind == "p" then onPeer(from, name, m) elseif kind == "e" then onEvent(from, name, m) end
		end))
		Room:FireServer({ t = "quick", game = "jta" })
	end
	netLeave = function()
		if not NET.on then return end
		NET.on = false
		Room:FireServer({ t = "leave" })
		for _, c in ipairs(NET.conns) do c:Disconnect() end
		NET.conns = {}
		for id in pairs(NET.peers) do dropPeer(id) end
		onlineL.Visible = false
	end
	j:add(netLeave)
	remotePedStep = remotePedStepImpl
	----------------------------------------------------------------- weapons: cartoon ones that knock people over (nobody gets hurt)
	-- Q (or L1, or SWAP) changes weapon, F (or R1, or USE) uses it. Only on foot.
	local WEAPONS = {
		{ id = "hands", name = "Push" },
		{ id = "bat", name = "Foam Bat" },
		{ id = "pizza", name = "Pizza Launcher" },
		{ id = "balloon", name = "Water Balloons" },
		{ id = "blower", name = "Leaf Blower" },
	}
	local wi, wCool, blowT, blowing = 1, 0, 0, false
	local weapL = W.hudText(hudF, 20, { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, UIS.TouchEnabled and -24 or -18), Size = UDim2.fromOffset(420, 26), TextColor3 = Color3.fromRGB(255, 211, 107) })
	local held = Instance.new("Model"); held.Name = "Held"; held.Parent = F; j:add(held)
	local heldParts = {}
	local function hp(size, col, offY, props)
		local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false; p.Size = size * K; p.Color = W.hex(col); p.Material = Enum.Material.SmoothPlastic
		for k2, v in pairs(props or {}) do p[k2] = v end
		p.Parent = held; table.insert(heldParts, { p = p, off = offY })
	end
	local function buildHeld()
		held:ClearAllChildren(); heldParts = {}
		local id = WEAPONS[wi].id
		if id == "bat" then hp(V(.16, 1.15, .16), 0xff8a2a, .5); hp(V(.11, .3, .11), 0x2a2a30, -.02)
		elseif id == "pizza" then hp(V(.34, .95, .34), 0xc8102e, .35); hp(V(.4, .12, .4), 0x2a2a30, .78); hp(V(.12, .25, .12), 0x2a2a30, .02)
		elseif id == "balloon" then hp(V(.5, .5, .5), 0x35c9f0, .2, { Shape = Enum.PartType.Ball, Transparency = .1 })
		elseif id == "blower" then hp(V(.34, .5, .34), 0x3ddc84, .15); hp(V(.14, .85, .14), 0x2a2a30, .7) end
	end
	local function weaponLabel()
		local w = WEAPONS[wi]
		local swap = UIS.TouchEnabled and "SWAP" or (UIS:GetLastInputType().Name:find("Gamepad") and "L1" or "Q")
		local use = UIS.TouchEnabled and "USE" or (UIS:GetLastInputType().Name:find("Gamepad") and "R1" or "F")
		weapL.Text = "[" .. swap .. "] " .. w.name .. "  ·  " .. use .. " to use"
	end
	swapWeapon = function(to)
		wi = to or (wi % #WEAPONS + 1); buildHeld(); weaponLabel()
		tone(1500, 1500, .03, "square", .04); tone(1100, 1100, .04, "square", .03, .05)
		say(WEAPONS[wi].name)
	end
	local function copsNear() for _, o in ipairs(cars) do if o.kind == "cop" and hypot(o.x - P.x, o.z - P.z) < 35 then return true end end return false end
	-- knock someone over, tell them if they're a real player
	local function hitPed(p, vx, vz, up, mild)
		knock(p, vx, vz, up, mild)
		if p.remote then netSend("e", { t = mild and "push" or "hit", target = p.id, vx = vx, vz = vz, up = up })
		elseif math.random() < .5 then task.delay(.25, function() if p.rig.model.Parent then bubble(p, pick({ "Oi!", "My hair!", "Why?!", "Hey!", "Not again!" })) end end) end
	end
	-- projectiles: pizzas fly flat and splat, balloons arc and splash
	local shots = {}
	local function shot(kind, x, y, z, vx, vy, vz, remote)
		local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false
		if kind == "pizza" then p.Shape = Enum.PartType.Cylinder; p.Size = V(.1, .9, .9) * K; p.Color = W.hex(0xf2a541)
		else p.Shape = Enum.PartType.Ball; p.Size = V(.5, .5, .5) * K; p.Color = W.hex(0x35c9f0); p.Transparency = .1 end
		p.Parent = F
		table.insert(shots, { kind = kind, x = x, y = y, z = z, vx = vx, vy = vy, vz = vz, life = kind == "pizza" and 1.6 or 2.5, p = p, remote = remote, spin = 0 })
	end
	local function impact(s, direct)
		if s.kind == "pizza" then
			for _ = 1, 5 do puff(s.x, s.y, s.z, pick({ 0xffd54a, 0xc8102e, 0xf2a541 }), .6, .5) end
			noiseB(.25, .45, 600); tone(220, 90, .2, "sine", .15)
			if not s.remote and direct then local v = hypot(s.vx, s.vz); hitPed(direct, s.vx / v * 11, s.vz / v * 11, 4, false); if copsNear() then wanted(1) end end
		else
			for _ = 1, 8 do puff(s.x + rnd(-1, 1), s.y, s.z + rnd(-1, 1), 0x9fe3ff, .8, .6) end
			noiseB(.45, .55, 2500); tone(900, 300, .2, "sine", .05)
			if not s.remote then
				local any = false
				for _, p in ipairs(peds) do
					if p.state ~= "rag" then
						local dx, dz = p.x - s.x, p.z - s.z; local d = hypot(dx, dz)
						if d < 3.2 and math.abs(p.y - s.y) < 2.5 then any = true; d = math.max(d, .3); hitPed(p, dx / d * 8, dz / d * 8, 5, true) end
					end
				end
				if any and copsNear() then wanted(1) end
			end
		end
		s.p:Destroy(); s.dead = true
	end
	local function shotsStep(dt)
		for i = #shots, 1, -1 do
			local s = shots[i]
			s.vy -= (s.kind == "pizza" and 5 or 26) * dt
			s.x += s.vx * dt; s.y += s.vy * dt; s.z += s.vz * dt; s.life -= dt; s.spin += dt * 18
			local hitP
			for _, p in ipairs(peds) do
				if p.state ~= "rag" and hypot(p.x - s.x, p.z - s.z) < 1 and s.y > p.y and s.y < p.y + 2.2 then hitP = p break end
			end
			local wall = false
			for _, b in ipairs(boxes) do if s.y < b.h and s.x > b.x0 and s.x < b.x1 and s.z > b.z0 and s.z < b.z1 then wall = true break end end
			if hitP then impact(s, hitP) elseif wall or s.y <= groundH(s.x, s.z) or s.life <= 0 then impact(s, nil)
			else
				local cf = CFrame.new(toWorld(V(s.x, s.y, s.z)))
				if s.kind == "pizza" then cf = cf * CFrame.Angles(0, s.spin, 0) * CFrame.Angles(0, 0, math.pi / 2) end
				s.p.CFrame = cf
			end
			if s.dead then table.remove(shots, i) end
		end
	end
	j:add(function() for _, s in ipairs(shots) do s.p:Destroy() end end)
	WEAPON_FX = function(m, q) shot(m.w == "pizza" and "pizza" or "balloon", tonumber(m.x) or 0, tonumber(m.y) or 0, tonumber(m.z) or 0, tonumber(m.vx) or 0, tonumber(m.vy) or 0, tonumber(m.vz) or 0, true) end
	-- the leaf blower's whoosh
	local blowSnd
	local function blowOn() if blowSnd or not Snd.on then return end local n, f, g = Snd.buffer(2, nil, true), Snd.filter("bandpass", 900, .7), Snd.gain(.3); local o, og = Snd.osc("sawtooth", 118), Snd.gain(.02); Snd.connect(n, f, g); Snd.connect(o, og); n:start(); o:start(); blowSnd = { n, o } end
	local function blowOff() if blowSnd then blowSnd[1]:stop(); blowSnd[2]:stop(); blowSnd = nil end end
	j:add(blowOff)
	useWeapon = function()
		if P.car or P.rag or P.anim or mode ~= "play" then return end
		local id = WEAPONS[wi].id
		if id == "hands" then return push() end
		if id == "blower" or wCool > 0 then return end
		local fx, fz = math.sin(P.yaw), math.cos(P.yaw)
		P.pushT = .45; P.pushA = .3
		if id == "bat" then
			wCool = .55
			noiseB(.14, .3, 3000)
			local best, bd = nil, 2.9
			for _, p in ipairs(peds) do
				if p.state ~= "rag" then local dx, dz = p.x - P.x, p.z - P.z; local d = hypot(dx, dz); if d <= bd and d >= .01 and (dx * fx + dz * fz) / d >= .3 then best = p; bd = d end end
			end
			if best then
				task.delay(.08, function() tone(520, 240, .12, "triangle", .14); noiseB(.12, .4, 900); W.rumble(.3, .1) end)
				hitPed(best, fx * 16, fz * 16, 6, false)
				if copsNear() then wanted(1) end
			end
		elseif id == "pizza" then
			wCool = .35
			local x, y, z, vx, vy, vz = P.x + fx * .8, P.y + 1.3, P.z + fz * .8, fx * 30, 2, fz * 30
			shot("pizza", x, y, z, vx, vy, vz); netSend("e", { t = "blast", w = "pizza", x = x, y = y, z = z, vx = vx, vy = vy, vz = vz })
			tone(160, 70, .16, "sine", .3); noiseB(.1, .3, 1800); W.rumble(.25, .08)
		elseif id == "balloon" then
			wCool = .6
			local x, y, z, vx, vy, vz = P.x + fx * .6, P.y + 1.6, P.z + fz * .6, fx * 15, 8, fz * 15
			shot("balloon", x, y, z, vx, vy, vz); netSend("e", { t = "blast", w = "balloon", x = x, y = y, z = z, vx = vx, vy = vy, vz = vz })
			noiseB(.15, .15, 3000)
		end
	end
	weaponsStep = function(dt)
		wCool = math.max(0, wCool - dt)
		shotsStep(dt)
		local onFoot = not P.car and not P.rag and not P.anim and mode == "play"
		held.Parent = onFoot and WEAPONS[wi].id ~= "hands" and F or nil
		weapL.Visible = not P.car and mode == "play"
		if held.Parent then
			local arm = me.parts["Right Arm"]
			if arm then
				local hand = arm.CFrame * CFrame.new(0, -arm.Size.Y * .5, 0)
				for _, h in ipairs(heldParts) do h.p.CFrame = hand * CFrame.new(0, -h.off * K, 0) end
			end
		end
		-- leaf blower: hold to blow people over
		local want = onFoot and WEAPONS[wi].id == "blower" and (W.held("f") or W.held("_push"))
		if want ~= blowing then blowing = want; if want then blowOn() else blowOff() end end
		if blowing then
			P.pushA = .3
			blowT -= dt
			if blowT <= 0 then
				blowT = .1
				local fx, fz = math.sin(P.yaw), math.cos(P.yaw)
				puff(P.x + fx * 1.2, P.y + 1, P.z + fz * 1.2, 0x9fb7a2, .3, .4)
				local any = false
				for _, p in ipairs(peds) do
					if p.state ~= "rag" then local dx, dz = p.x - P.x, p.z - P.z; local d = hypot(dx, dz); if d < 6 and d > .01 and (dx * fx + dz * fz) / d > .6 then any = true; hitPed(p, fx * 7 + dx / d * 2, fz * 7 + dz / d * 2, 2.5, true) end end
				end
				if any and copsNear() and math.random() < .2 then wanted(1) end
			end
		end
	end
	buildHeld(); weaponLabel()
	end

	----------------------------------------------------------------- flow
	local card
	local function setCard(c) if card then card:Destroy() end card = c; if c then j:add(c) end end
	local function start()
		mode = "play"; setCard(nil); hudF.Visible = true; sfxOn(); netJoin()
		spawnPlayer(V(markers.pizza.X + 6, 0, markers.pizza.Z - 4))
		toast("Welcome to John City")
		task.delay(1.8, function() say(UIS.TouchEnabled and "Walk up to a car and tap CAR." or "Walk up to a car and press E.") end)
	end
	local showMenu
	local function pause()
		if mode ~= "play" then return end
		mode = "paused"; radioOff()
		setCard(W.card(gui, ctx, { title = "PAUSED", h2 = true, buttons = { { "Resume", function() setCard(nil); mode = "play"; if P.car then radioOn() end end, go = true }, { "Save and quit", function() saveAll(); ctx.back() end } } }))
	end
	function busted()
		mode = "busted"; P.bustT = 0
		local lose = math.min(P.cash, 100 + P.stars * 50)
		P.cash -= lose; P.stars = 0; failMission(); radioOff()
		bigText("BUSTED", "You paid a $" .. lose .. " fine.", "#2f6fd6")
		task.delay(3, function()
			for i = #cars, 1, -1 do if cars[i].kind == "cop" then cars[i]:remove() end end
			if P.car then P.car:setDriver(nil); P.car = nil end
			spawnPlayer(markers.police); speedoF.Visible = false; mode = "play"; saveAll()
		end)
	end
	function showMenu()
		mode = "menu"; hudF.Visible = false; netLeave()
		local heads = 0; for _, h in ipairs(HEADS) do if h.got then heads += 1 end end
		setCard(W.card(gui, ctx, { title = "JOHN THEFT AUTO", text = "Welcome to John City. Borrow any car you like (the owners will mind), deliver pizzas, win street races, hit the stunt ramps and find the golden Big John heads. Just don't get caught.",
			buttons = { { "Play", function() start() end, go = true }, { "Big John home", function() ctx.back() end, newRow = true } },
			small = "Cash $" .. P.cash .. " · Golden heads " .. heads .. "/" .. #HEADS .. " · Races won " .. save.races .. "\nOn foot: WASD move, ←/→ turn the camera, Shift run, Space jump, F push, E get in a car. Driving: W/S gas and brake, A/D steer, Space drift, E get out, H horn." }))
	end

	----------------------------------------------------------------- input
	W.keys(j, function(k)
		if mode ~= "play" then return end
		if k == "e" or k == "enter" then enterCar() end
		if k == "f" then useWeapon() end
		if k == "q" then swapWeapon() end
		local num = ({ one = 1, two = 2, three = 3, four = 4, five = 5 })[k]; if num then swapWeapon(num) end
		if k == "h" and P.car then honk(P.car); netSend("e", { t = "honk" }) end
		if k == "r" and P.car then nextStation() end
		if k == "escape" or k == "p" then pause() end
		if k == "q" and mission then failMission("You quit the job.") end
	end)
	W.touchPad(j, gui, { { "JUMP", " " }, { "CAR", "_car", function(on) if on and mode == "play" then enterCar() end end }, { "USE", "_push", function(on) if on and mode == "play" then useWeapon() end end }, { "SWAP", "_swap", function(on) if on and mode == "play" then swapWeapon() end end }, { "HORN", "_horn", function(on) if on and P.car then honk(P.car); netSend("e", { t = "honk" }) end end }, { "RADIO", "_radio", function(on) if on and P.car then nextStation() end end }, { "GAS", "_gas" }, { "BRAKE", "_brake" } })
	local drag = W.drag(j)
	local function input()
		local f = (W.held("w") or W.held("arrowup")) and 1 or (W.held("s") or W.held("arrowdown")) and -1 or 0
		local r = ((W.held("d") or (P.car and W.held("arrowright"))) and 1 or 0) - ((W.held("a") or (P.car and W.held("arrowleft"))) and 1 or 0)
		if not P.car then if W.held("arrowleft") then camYaw += .04 end if W.held("arrowright") then camYaw -= .04 end end
		local sf, sr = W.stick()
		if sf ~= 0 or sr ~= 0 then r = sr; if not P.car then f = sf end end
		if P.car then
			local pad = UIS:GetGamepadConnected(Enum.UserInputType.Gamepad1)
			if pad then
				if UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2) then f = 1 end
				if UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonL2) then f = -1 end
			end
			if UIS.TouchEnabled then f = (W.held("_gas") and 1 or 0) - (W.held("_brake") and 1 or 0) end
		end
		return { f = f, r = r, run = W.held("shift"), jump = W.held(" "), hand = W.held(" ") }
	end

	----------------------------------------------------------------- loop
	local real = W.body(j); real.setHidden(true)
	local acc, menuA = 0, 0
	local camPos = toWorld(V(CITY / 2, 40, CITY / 2))
	W.loop(j, function(dt)
		dt = math.min(.05, dt)
		real.set(O + V(0, -300, 0), 0)
		netStep(dt)
		local traffic = 0; for _, c in ipairs(cars) do if c.driver == "ai" then traffic += 1 end end
		if traffic < TRAFFIC_N and math.random() < .2 then spawnTraffic() end
		for i = #cars, 1, -1 do
			local c = cars[i]
			local d = hypot(c.x - (P.car and P.car.x or P.x), c.z - (P.car and P.car.z or P.z))
			local isRival = mission and mission.rivals and table.find(mission.rivals, c)
			if c ~= P.car and not c.remote and (c.dead or (d > 170 and not isRival)) then c:remove() end
		end
		while #peds < PED_N do
			local p = newPed()
			local tries = 0
			while hypot(p.x - P.x, p.z - P.z) < 50 and tries < 5 do tries += 1; p.bi = math.random(0, N - 1); p.bj = math.random(0, N - 1); placeOnLoop(p) end
		end
		for i = #peds, 1, -1 do
			local p = peds[i]
			if hypot(p.x - P.x, p.z - P.z) > 120 and p.state == "walk" then
				removePed(p)
				local np = newPed(); local ang = math.random() * 6.28
				np.bi = clampBI(P.x + math.cos(ang) * 70); np.bj = clampBI(P.z + math.sin(ang) * 70); placeOnLoop(np)
			end
		end
		if mode == "play" then
			local inp = P.anim and { f = 0, r = 0 } or input()
			P.pushT = math.max(0, P.pushT - dt); P.pushA = math.max(0, P.pushA - dt)
			acc += dt; local n = 0
			while acc >= STEP and n < 6 do
				acc -= STEP; n += 1
				for _, c in ipairs(cars) do
					local ci = { throttle = 0, steer = 0 }
					if c == P.car then ci = P.anim and { throttle = 0, steer = 0, hand = true } or { throttle = inp.f, steer = -inp.r, hand = inp.hand }
					elseif c.ai and c.ai.cop then ci = copAI(c, STEP)
					elseif c.ai and c.ai.racer and mission then ci = racerAI(c, STEP)
					elseif c.ai then ci = trafficAI(c, STEP) end
					if not c.remote then drive(c, ci, STEP) end
				end
				carCars()
				for _, p in ipairs(peds) do if p.state == "rag" then p.rig:step(STEP, GRAV, worldCollide) end end
				if P.rag then me:step(STEP, GRAV, worldCollide) end
				if not P.car then footStep(STEP, inp) end
			end
			if n == 6 then acc = 0 end
			for _, p in ipairs(peds) do
				if p.state ~= "rag" then
					for _, c in ipairs(cars) do
						local sp = hypot(c.vx, c.vz)
						if sp >= 3.5 then
							local hitIt = false
							for _, off in ipairs({ 1.3, 0, -1.3 }) do
								local px, pz = c.x + math.sin(c.h) * off, c.z + math.cos(c.h) * off
								if hypot(p.x - px, p.z - pz) < 1.4 and math.abs(p.y - c.y) < 1.5 then
									knock(p, c.vx * 1.05 + rnd(-2, 2), c.vz * 1.05 + rnd(-2, 2), 3 + sp * .3)
									if p.remote then
										if c == P.car then netSend("e", { t = "hit", target = p.id, vx = c.vx * 1.05, vz = c.vz * 1.05, up = 3 + sp * .3 }) end
									elseif c == P.car then
										local copNear = false
										for _, o in ipairs(cars) do if o.kind == "cop" and hypot(o.x - c.x, o.z - c.z) < 60 then copNear = true end end
										if copNear or math.random() < .3 then wanted(1, true) end
									end
									hitIt = true; break
								end
							end
							if hitIt then break end
						end
					end
				end
			end
			for _, p in ipairs(peds) do pedStep(p, dt, (cam.CFrame.Position - O) / K) end
			playerRag(); animStep(dt); poseMe(dt); puffStep(dt)
			if not P.car then
				for _, p in ipairs(peds) do
					if p.state == "walk" then
						local dx, dz = p.x - P.x, p.z - P.z; local d = hypot(dx, dz)
						if d < .8 and d > .01 and W.held("shift") then knock(p, dx / d * 4, dz / d * 4, 3, true); bubble(p, pick({ "Oi!", "Hey!" })) end
					end
				end
			end
			updatePolice(dt); missionStep(dt)
			local pos = P.car or P
			if not mission and P.car and hypot(pos.x - markers.pizza.X, pos.z - markers.pizza.Z) < 4 then startPizza() end
			if not mission and P.car and hypot(pos.x - markers.race.X, pos.z - markers.race.Z) < 4 then startRace() end
			if P.car and hypot(pos.x - markers.respray.X, pos.z - markers.respray.Z) < 3.5 and not P.resprayed then P.resprayed = true; respray()
			elseif P.car and hypot(pos.x - markers.respray.X, pos.z - markers.respray.Z) > 6 then P.resprayed = false end
			for _, g in ipairs(HEADS) do
				if not g.got then
					if hypot(g.x - pos.x, g.z - pos.z) < 2.6 and math.abs(g.y - (pos.y or 0) - 1.2) < 1.8 then
						g.got = true; g.m.Parent = nil; table.insert(save.heads, g.k); cash(100)
						for i, f in ipairs({ 523, 659, 784, 1047 }) do tone(f, f, .25, "triangle", .08, (i - 1) * .08) end
		bigText("GOLDEN BIG JOHN", (#save.heads) .. " of " .. #HEADS .. " found · +$100", "#ffd23f")
					end
				end
			end
			if P.car and P.car.health <= 0 and not P.car.smoked then P.car.smoked = true; say("Your car is wrecked. Get out.") end
			lookT -= dt
			camYaw -= drag() * .007
			local rx = W.rstick(); if rx ~= 0 then camYaw -= rx * .05; lookT = 2 end
			if P.car then
				local c = P.car
				local sp = math.abs(c:speed())
				if lookT <= 0 then camYaw += wrapA(c.h + math.pi - camYaw) * math.min(1, dt * 3.5) end
				local dist, hgt = 9 + sp * .12, 3.6 + sp * .03
				local tx, tz = c.x + math.sin(camYaw) * dist * math.cos(camPitch * .5), c.z + math.cos(camYaw) * dist * math.cos(camPitch * .5)
				camPos = camPos:Lerp(toWorld(V(tx, c.y + hgt + camPitch * 3, tz)), math.min(1, dt * 8))
				cam.CFrame = CFrame.lookAt(camPos, toWorld(V(c.x, c.y + 1.4, c.z)))
				cam.FieldOfView += ((62 + sp * .5) - cam.FieldOfView) * math.min(1, dt * 3)
			else
				local tx, ty, tz = P.x, P.y, P.z
				if P.rag then tx, ty, tz = me.P[3].X, me.P[3].Y - 1, me.P[3].Z end
				local dist = 6.5
				camPos = camPos:Lerp(toWorld(V(tx + math.sin(camYaw) * dist * math.cos(camPitch), ty + 1.6 + math.sin(camPitch) * dist, tz + math.cos(camYaw) * dist * math.cos(camPitch))), math.min(1, dt * 8))
				cam.CFrame = CFrame.lookAt(camPos, toWorld(V(tx, ty + 1.4, tz)))
				cam.FieldOfView += (62 - cam.FieldOfView) * math.min(1, dt * 3)
			end
			hud(); minimap(); sfxTick(true); radioTick(); weaponsStep(dt)
		elseif mode == "menu" then
			menuA += dt * .05
			for _, p in ipairs(peds) do pedStep(p, dt, V(CITY / 2, 0, CITY / 2)) end
			for _, c in ipairs(cars) do if c.ai and not c.ai.cop then drive(c, trafficAI(c, dt), dt) end end
			P.x, P.z = CITY / 2, CITY / 2
			cam.CFrame = CFrame.lookAt(toWorld(V(CITY / 2 + math.sin(menuA) * 90, 55, CITY / 2 + math.cos(menuA) * 90)), toWorld(V(CITY / 2, 0, CITY / 2)))
		else
			sfxTick(false)
			puffStep(dt)
			for _, p in ipairs(peds) do pedStep(p, dt, (cam.CFrame.Position - O) / K) end
		end
		for _, c in ipairs(cars) do c:draw() end
		for _, g in ipairs(HEADS) do if not g.got then g.ry += dt * 2; g.m:PivotTo(CFrame.new(toWorld(V(g.x, g.y, g.z))) * CFrame.Angles(0, g.ry, 0)) end end
	end, .05)
	j:add(function() for i = #cars, 1, -1 do cars[i]:remove() end for i = #peds, 1, -1 do peds[i].rig:remove() end me:remove(); saveAll() end)
	showMenu()
	return { stop = function() j:clean() end, debug = { start = start, P = P, state = function() return { mode = mode, cars = #cars, peds = #peds, car = P.car ~= nil, stars = P.stars, cash = P.cash, x = P.x, z = P.z } end, enterCar = enterCar, push = push } }
end
