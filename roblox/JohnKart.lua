-- John Kart: a port of the website's john-kart/kart.js. Same track (the centripetal Catmull-Rom curve through the same
-- 13 points, split into 600 evenly spaced points), same karts, drivers, kart physics, drifting, boost pads, rubber-band AI,
-- scenery, minimap and 1 v 1 online races (through the game's lobby instead of MQTT).
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local UIS = game:GetService("UserInputService")
local Z = require(BJ:WaitForChild("Zone"))
local W = require(BJ:WaitForChild("Web3D"))
local Snd = require(BJ:WaitForChild("Snd"))
local tone, noise = Snd.tone, Snd.noise
local Look = require(BJ:WaitForChild("JohnLook"))

local V = Vector3.new
----------------------------------------------------------------- the track, exactly like three.js
local CTRL = { { 0, 0 }, { 110, 0 }, { 190, -25 }, { 225, -100 }, { 195, -175 }, { 120, -195 }, { 70, -150 }, { 15, -160 }, { -55, -215 }, { -140, -190 }, { -175, -110 }, { -135, -40 }, { -65, -35 } }
local function catmull(points)
	local l = #points
	local function cubic(x0, x1, x2, x3, dt0, dt1, dt2)
		local t1 = (x1 - x0) / dt0 - (x2 - x0) / (dt0 + dt1) + (x2 - x1) / dt1
		local t2 = (x2 - x1) / dt1 - (x3 - x1) / (dt1 + dt2) + (x3 - x2) / dt2
		t1 *= dt1; t2 *= dt1
		return x1, t1, -3 * x1 + 3 * x2 - 2 * t1 - t2, 2 * x1 - 2 * x2 + t1 + t2
	end
	local function getPoint(t)
		local p = l * t
		local ip = math.floor(p); local w = p - ip
		if ip <= 0 then ip += (math.floor(math.abs(ip) / l) + 1) * l end
		if w == 0 and ip == l then ip = l - 1; w = 1 end
		local p0, p1, p2, p3 = points[(ip - 1) % l + 1], points[ip % l + 1], points[(ip + 1) % l + 1], points[(ip + 2) % l + 1]
		local dt0 = ((p0 - p1).Magnitude ^ 2) ^ .25
		local dt1 = ((p1 - p2).Magnitude ^ 2) ^ .25
		local dt2 = ((p2 - p3).Magnitude ^ 2) ^ .25
		if dt1 < 1e-4 then dt1 = 1 end
		if dt0 < 1e-4 then dt0 = dt1 end
		if dt2 < 1e-4 then dt2 = dt1 end
		local out = {}
		for _, ax in ipairs({ "X", "Y", "Z" }) do
			local c0, c1, c2, c3 = cubic(p0[ax], p1[ax], p2[ax], p3[ax], dt0, dt1, dt2)
			out[ax] = c0 + c1 * w + c2 * w * w + c3 * w * w * w
		end
		return V(out.X, out.Y, out.Z)
	end
	-- three.js getLengths(200) + getUtoTmapping + getSpacedPoints
	local DIV = 200
	local lengths, sum, last = { 0 }, 0, getPoint(0)
	for i = 1, DIV do local c = getPoint(i / DIV); sum += (c - last).Magnitude; lengths[i + 1] = sum; last = c end
	local function uToT(u)
		local target = u * lengths[#lengths]
		local low, high = 1, #lengths
		while low <= high do
			local i = math.floor(low + (high - low) / 2)
			local cmp = lengths[i] - target
			if cmp < 0 then low = i + 1 elseif cmp > 0 then high = i - 1 else high = i; break end
		end
		local i = math.max(1, high)
		if lengths[i] == target then return (i - 1) / DIV end
		local before, after = lengths[i], lengths[i + 1] or lengths[i]
		local seg = after - before
		local frac = seg > 0 and (target - before) / seg or 0
		return (i - 1 + frac) / DIV
	end
	return getPoint, uToT, sum
end

local DRIVERS = {
	me = { name = "You", top = 34.5, acc = 23, grip = 2.4, txt = "Your John" },
	bj = { name = "Big John", col = 0xc8102e, top = 34, acc = 22, grip = 2.3, txt = "All-rounder" },
	party = { name = "Jumbo Janice", col = 0xe0569b, top = 36, acc = 18, grip = 2.0, txt = "Top speed" },
	chef = { name = "Johnny Johnson", col = 0xe8b31a, top = 33, acc = 22, grip = 2.7, txt = "Handling" },
	cowboy = { name = "Jeff", col = 0x2f9d55, top = 33.5, acc = 27, grip = 2.2, txt = "Acceleration" },
}
local ORDER = { "me", "bj", "party", "chef", "cowboy" }
local DIFF = { easy = .86, normal = .96, hard = 1.03 }

return function(gui, ctx)
	local UI, LS = ctx.UI, ctx.LS
	local j = Z.janitor()
	local eng, bumpT = nil, 0
	local function beep(f, d, v, type) Snd.beep(f, d, v or .12, type) end
	local function startEngine()
		if not Snd.on or eng then return end
		local o, o2, g, f = Snd.osc("sawtooth"), Snd.osc("square"), Snd.gain(.05), Snd.filter("lowpass", 900)
		Snd.connect(o, f, g); Snd.connect(o2, f, g); o:start(); o2:start(); eng = { o = o, o2 = o2, g = g }
	end
	local function stopEngine() if eng then eng.o:stop(); eng.o2:stop(); eng = nil end end
	j:add(stopEngine)
	local function bump(v) if bumpT > 0 then return end bumpT = .25; W.rumble(.4 * (v or 1), .15); beep(90, .15, .15 * (v or 1), "sine") end
	local function boostSound()
		if not Snd.on then return end
		local t = Snd.now(); local o, g = Snd.osc("sawtooth"), Snd.gain(0)
		o.frequency:setValueAtTime(200, t); o.frequency:exponentialRampToValueAtTime(900, t + .4); g.gain:setValueAtTime(.08, t); g.gain:exponentialRampToValueAtTime(.0001, t + .5)
		Snd.connect(o, g); o:start(t); o:stop(t + .55)
	end
	ctx.lock(true)
	local S = W.K
	local O = Z.origin("JohnKart")
	local F = Instance.new("Folder"); F.Name = "JohnKart"; F.Parent = workspace; j:add(F)
	local B = W.builder(F, O, S)
	local function toWorld(p) return O + p * S end
	W.lights(j, { bg = 0x8fd3ff, fog = { 0x8fd3ff, 120, 420 }, S = S, hemi = { 0xffffff, 0x4a7a3a, 1.1 }, sun = { 0xfff2dd, 1.6, V(80, 140, 40) } })
	local C = W.camera(j, 68)
	local rng = Random.new(31)
	local function rnd(a, b) return a + rng:NextNumber() * (b - a) end
	local AVC = W.myLook()
	DRIVERS.me.col = tonumber(AVC.c:sub(2), 16)
	local save = LS.get("bj_kart", nil) or { best = {}, wins = 0, char = "me", diff = "normal" }
	save.best = save.best or {}

	local ctrl = {}
	for i, c in ipairs(CTRL) do ctrl[i] = V(c[1], 0, c[2]) end
	local getPoint, uToT, LAPLEN = catmull(ctrl)
	local N, WIDTH = 600, 16
	local HALF = WIDTH / 2
	local pts = {}
	for i = 0, N - 1 do pts[i] = getPoint(uToT(i / N)) end -- 0-based like the website
	local tang, norm = {}, {}
	for i = 0, N - 1 do tang[i] = (pts[(i + 1) % N] - pts[(i - 1 + N) % N]).Unit; norm[i] = V(-tang[i].Z, 0, tang[i].X) end

	-- ground and road
	local grass = B.box(0, -.1, 0, 1200, .1, 1200, 0xffffff); B.tex(grass, "kart_grass", { Enum.NormalId.Top }, { 120, 120 })
	local STEP = 2 -- one road part per two track points
	local dist = 0
	for i = 0, N - 1, STEP do
		local a, b = pts[i], pts[(i + STEP) % N]
		local mid, len = (a + b) / 2, (b - a).Magnitude
		local dir = (b - a).Unit
		local cf = CFrame.lookAt(toWorld(mid), toWorld(mid + dir))
		local function band(off, w, y, h, col, texName, rep)
			local n = norm[i]
			local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false; p.Material = Enum.Material.SmoothPlastic
			p.Size = V(w * S, h * S, (len + .25) * S); p.CFrame = cf + n * off * S + V(0, y * S, 0); p.Color = W.hex(col)
			p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
			if texName then
				local t = Instance.new("Texture"); t.Texture = require(BJ.Tex3D).TEX[texName]; t.Face = Enum.NormalId.Top
				t.StudsPerTileU = w * S; t.StudsPerTileV = rep * S; t.OffsetStudsV = -(dist % rep) * S; t.Parent = p
			end
			p.Parent = F
		end
		band(0, WIDTH, -.05, .1, 0xffffff, "kart_road", 12)
		band(HALF + .8, 1.6, -.03, .1, 0xffffff, "kart_kerb", 4)
		band(-HALF - .8, 1.6, -.03, .1, 0xffffff, "kart_kerb", 4)
		band(HALF + 4.5, .15, .6, 1.2, 0x2f6fd6)
		band(-HALF - 4.5, .15, .6, 1.2, 0x2f6fd6)
		dist += len
	end
	-- start line and arch
	local h0 = math.atan2(tang[0].X, tang[0].Z)
	local lineP = B.box(0, .03, 0, WIDTH, .02, 3, 0xffffff); lineP.CFrame = CFrame.new(toWorld(pts[0] + V(0, .03, 0))) * CFrame.Angles(0, h0, 0)
	B.tex(lineP, "kart_check", { Enum.NormalId.Top }, { 1, 1 })
	local archCF = CFrame.new(toWorld(pts[0])) * CFrame.Angles(0, h0, 0)
	for _, s in ipairs({ -1, 1 }) do local p = B.box(0, 0, 0, 1.4, 9, 1.4, 0xc8102e); p.CFrame = archCF * CFrame.new(s * (HALF + 3) * S, 4.5 * S, 0) end
	local banner = B.box(0, 0, 0, WIDTH + 8, 2.6, .6, 0xc8102e); banner.CFrame = archCF * CFrame.new(0, 9 * S, 0)
	B.decal(banner, "kart_sign", Enum.NormalId.Front); B.decal(banner, "kart_sign", Enum.NormalId.Back)
	-- boost pads
	local BOOSTS = { 90, 210, 330, 470 }
	for _, b in ipairs(BOOSTS) do
		local p = B.box(0, 0, 0, 5, .02, 6, 0xffffff, { Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 160, 30) })
		local pos = pts[b] + norm[b] * ((b % 2 == 1) and 1 or -1) * 3
		p.CFrame = CFrame.new(toWorld(pos + V(0, .04, 0))) * CFrame.Angles(0, math.atan2(tang[b].X, tang[b].Z), 0)
		B.tex(p, "kart_boost", { Enum.NormalId.Top }, { 1, 1 })
	end
	-- scenery
	local function nearTrack(x, z, m) for i = 0, N - 1, 4 do if (pts[i].X - x) ^ 2 + (pts[i].Z - z) ^ 2 < m * m then return true end end return false end
	for _ = 1, 140 do
		local x, z = rnd(-330, 380), rnd(-380, 160)
		if not nearTrack(x, z, 18) then
			local h = rnd(4, 8)
			B.cyl(x, h * .2, z, .6, h * .4, 0x6b4423)
			-- cone tree top: stacked cylinders getting smaller
			local col = rng:NextNumber() < .5 and 0x2f8f3a or 0x3fa34a
			for k = 0, 3 do B.cyl(x, h * .3 + h * .8 * (k + .5) / 4, z, h * .35 * (1 - k / 4), h * .8 / 4, col) end
		end
	end
	B.cyl(60, 1, -90, 22, 2, 0xe0a050); B.cyl(60, 1.05, -90, 19.5, 2.2, 0xd23a1f)
	for _ = 1, 18 do local a, r = rng:NextNumber() * 6.28, rng:NextNumber() * 16; B.cyl(60 + math.cos(a) * r, 1.1, -90 + math.sin(a) * r, 2, 2.4, 0x8e1b1b) end
	do
		local postCF = CFrame.lookAt(toWorld(V(-20, 0, -110)), toWorld(V(0, 0, 40)))
		local post = B.box(0, 0, 0, 1, 14, 1, 0x555555); post.CFrame = postCF * CFrame.new(0, 7 * S, 0)
		local bb = B.box(0, 0, 0, 24, 12, .1, 0xffffff); bb.CFrame = postCF * CFrame.new(0, 18 * S, 0)
		B.decal(bb, "kart_board", Enum.NormalId.Back); B.decal(bb, "kart_board", Enum.NormalId.Front)
		local shopCF = CFrame.new(toWorld(V(-90, 0, 40))) * CFrame.Angles(0, math.pi, 0)
		local sw = B.box(0, 0, 0, 40, 14, 22, 0xf3e6d0); sw.CFrame = shopCF * CFrame.new(0, 7 * S, 0)
		local roof = B.box(0, 0, 0, 42, 2, 24, 0xc8102e); roof.CFrame = shopCF * CFrame.new(0, 15 * S, 0)
		local sg = B.box(0, 0, 0, 36, 6.5, .05, 0xffffff, { Transparency = 1 }); sg.CFrame = shopCF * CFrame.new(0, 19 * S, 11.2 * S)
		B.decal(sg, "kart_pizzeria", Enum.NormalId.Back)
	end
	for _ = 1, 18 do
		local cx, cy, cz = rnd(-400, 400), rnd(70, 110), rnd(-450, 200)
		for k = 0, 3 do B.ball(cx + k * 9, cy + rnd(-2, 3), cz + rnd(-3, 3), rnd(6, 11), Color3.new(1, 1, 1)) end
	end

	----------------------------------------------------------------- karts
	local function makeKart(key, d, look)
		local g = Instance.new("Model"); g.Name = "Kart"
		local root = B.box(0, 0, 0, .1, .1, .1, 0, { Transparency = 1, Parent = g }); g.PrimaryPart = root
		local base = O -- parts are made at the origin, then pivoted
		local function pb(x, y, z, w, h, dd, col) local p = B.box(x, y, z, w, h, dd, col, { Parent = g }); return p end
		local col = d.col
		pb(0, .55, 0, 1.9, .6, 3, col); pb(0, .45, 1.9, 1.5, .4, 1, col); pb(0, .35, 2.45, 2.1, .3, .3, 0x222222)
		pb(0, 1.05, -.95, 1.2, .55, .3, 0x222222); pb(0, 1.0, -1.7, 2.2, .12, .6, 0x222222)
		for _, s in ipairs({ -1, 1 }) do pb(s * .8, .85, -1.7, .1, .6, .1, 0x222222) end
		for _, w in ipairs({ { -1.05, 1.15 }, { 1.05, 1.15 }, { -1.1, -1.05 }, { 1.1, -1.05 } }) do local p = pb(w[1], .45, w[2], .5, .9, .9, 0x151515); p.Shape = Enum.PartType.Cylinder end
		local sw = B.cyl(0, 1.25, .55, .28, .08, 0x222222, { Parent = g }); sw.CFrame = CFrame.new(B.pos(0, 1.25, .55)) * CFrame.Angles(-.9 + math.pi / 2, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
		local flame = pb(0, .55, -2.1, .5, .5, 1.6, Color3.fromRGB(255, 160, 32)); flame.Material = Enum.Material.Neon; flame.Transparency = 1
		-- put the parts relative to the root at the origin
		g:PivotTo(CFrame.new(base))
		g.Parent = F
		local john = W.puppet(F, look or W.CREW[key], .74)
		john.arms(-1.15, -1.15)
		return { key = key, d = d, g = g, john = john, flame = flame, x = 0, z = 0, h = 0, v = 0, idx = 0, lap = 0, boost = 0, done = false, time = 0, lane = 0, half = false, drift = 0, driftDir = 0, steer = 0 }
	end
	local racers, me, mode, raceT, count, laps = {}, nil, "menu", 0, 0, 3
	local input = { l = false, r = false, gas = false, brake = false, drift = false }
	local finishOrder = {}
	local function nearestIdx(k, x, z)
		local best, bd = k.idx, 1e18
		for o = -25, 40 do local i = (k.idx + o + N) % N; local dd = (pts[i].X - x) ^ 2 + (pts[i].Z - z) ^ 2; if dd < bd then bd = dd; best = i end end
		return best
	end
	local function progress(k) return k.lap * N + ((k.idx < N * .6 or k.half) and k.idx or k.idx - N) end
	local toast
	local function clearRacers() for _, r in ipairs(racers) do r.g:Destroy(); r.john.destroy() end racers = {} end
	local finishRace, showResults
	local online = nil
	local function physics(k, dt)
		if k.remote then
			local f = math.min(1, dt * 10); k.x += (k.tx - k.x) * f; k.z += (k.tz - k.z) * f
			local dh = k.th - k.h; while dh > math.pi do dh -= 6.283 end while dh < -math.pi do dh += 6.283 end
			k.h += dh * f; return
		end
		local d = k.d
		local steer, gas, brake, drift = 0, 0, 0, false
		if k.ai or k.done or k.auto then
			local ahead = (k.idx + 14) % N
			local target = pts[ahead] + norm[ahead] * k.lane
			local want = math.atan2(target.X - k.x, target.Z - k.z)
			local diff = want - k.h; while diff > math.pi do diff -= 6.283 end while diff < -math.pi do diff += 6.283 end
			steer = math.clamp(diff * 2.2, -1, 1); gas = 1
			local gap = progress(me) - progress(k); k.rb = gap > 60 and 1.08 or gap < -60 and .9 or 1
			if math.random() < .005 then k.lane = math.random() * 8 - 4 end
		else
			steer = (input.l and 1 or 0) - (input.r and 1 or 0)
			if input.steer then steer = input.steer end
			gas = input.gas and 1 or 0; brake = input.brake and 1 or 0; drift = input.drift
		end
		local off = math.abs(k.lat or 0) > HALF + .8
		local top = d.top * (k.ai and (k.skill * (k.rb or 1)) or 1) * (off and .55 or 1) * (k.boost > 0 and 1.45 or 1)
		if gas > 0 then k.v += d.acc * dt * (k.v < top and 1 or -.6) else k.v -= 9 * dt end
		if brake > 0 then k.v -= 34 * dt end
		if k.v > top then k.v += (top - k.v) * math.min(1, dt * 2) end
		k.v = math.max(-8, k.v)
		if drift and math.abs(steer) > 0 and k.v > 14 then
			if k.driftDir == 0 then k.driftDir = steer > 0 and 1 or -1 end
			k.drift += dt
		else
			if k.drift > .9 then k.boost = math.min(1.6, .5 + k.drift * .5); boostSound() end
			k.drift = 0; k.driftDir = 0
		end
		local turn = d.grip * (k.driftDir ~= 0 and 1.35 or 1) * math.min(1, math.abs(k.v) / 9) * (k.v < 0 and -1 or 1)
		k.steer += (steer - k.steer) * math.min(1, dt * 10)
		k.h += k.steer * turn * dt
		k.x += math.sin(k.h) * k.v * dt; k.z += math.cos(k.h) * k.v * dt
		k.boost = math.max(0, k.boost - dt)
		local prev = k.idx; k.idx = nearestIdx(k, k.x, k.z)
		local n, p = norm[k.idx], pts[k.idx]
		k.lat = (k.x - p.X) * n.X + (k.z - p.Z) * n.Z
		if math.abs(k.lat) > HALF + 3.6 then local s = k.lat > 0 and 1 or -1; local ex = math.abs(k.lat) - HALF - 3.6; k.x -= n.X * ex * s; k.z -= n.Z * ex * s; k.v *= .7; if not k.ai then bump() end end
		for _, b in ipairs(BOOSTS) do
			if k.idx >= b - 3 and k.idx <= b + 3 then
				local bl = ((b % 2 == 1) and 1 or -1) * 3
				if math.abs(k.lat - bl) < 3 and k.boost < .9 then k.boost = 1.3; if not k.ai then boostSound() end end
			end
		end
		if prev > N * .45 and prev < N * .55 then k.half = true end
		if prev > N - 30 and k.idx < 30 and k.half and not k.done then
			k.lap += 1; k.half = false
			if not k.ai and k.lap < laps and k.lap > 0 then toast(k.lap == laps - 1 and "Final lap!" or ("Lap " .. (k.lap + 1))) end
			if k.lap >= laps and not k.done then k.done = true; k.time = raceT; table.insert(finishOrder, k); if not k.ai and not k.remote then finishRace() end end
		end
	end
	local function collide()
		for a = 1, #racers do for b = a + 1, #racers do
			local p, q = racers[a], racers[b]
			local dx, dz = q.x - p.x, q.z - p.z; local d = math.sqrt(dx * dx + dz * dz)
			if d < 2.6 and d > .01 then local push = (2.6 - d) / 2; p.x -= dx / d * push; p.z -= dz / d * push; q.x += dx / d * push; q.z += dz / d * push; if p == me or q == me then bump(.4) end end
		end end
	end
	local function place()
		local sorted = table.clone(racers)
		table.sort(sorted, function(a, b)
			if a.done and b.done then return a.time < b.time end
			if a.done ~= b.done then return a.done end
			return progress(a) > progress(b)
		end)
		return table.find(sorted, me)
	end
	local function fmt(t) if t == nil then return "-" end local m = math.floor(t / 60) return string.format("%d:%05.2f", m, t - m * 60) end
	local function ord(n) return n .. (({ "st", "nd", "rd", "th" })[n] or "th") end

	----------------------------------------------------------------- HUD
	local hud = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 29 }, gui); j:add(hud)
	local posL = W.hudText(hud, 56, { Position = UDim2.new(0, 16, 0, 62), TextXAlignment = Enum.TextXAlignment.Left, RichText = true })
	local lapL = W.hudText(hud, 24, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 64), TextXAlignment = Enum.TextXAlignment.Right })
	local timeL = W.hudText(hud, 20, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 94), TextXAlignment = Enum.TextXAlignment.Right })
	local spdL = W.hudText(hud, 22, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), TextXAlignment = Enum.TextXAlignment.Right })
	local countL = W.hudText(hud, 110, { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .4), Size = UDim2.new(1, 0, 0, 120), TextColor3 = UI.HI })
	local driftL = W.hudText(hud, 20, { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -70), Size = UDim2.new(1, 0, 0, 26), TextColor3 = Color3.fromRGB(255, 160, 32), Text = "DRIFT BOOST READY", TextTransparency = 1 })
	local toastL = W.hudText(hud, 30, { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .26), Size = UDim2.new(1, 0, 0, 40), Visible = false })
	local toastN = 0
	function toast(t) toastN += 1; local my = toastN; toastL.Text = t; toastL.Visible = true; task.delay(1.6, function() if my == toastN then toastL.Visible = false end end) end
	-- minimap (160 x 130 like the website's canvas)
	local mini = UI.new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -16), Size = UDim2.fromOffset(160, 130), BackgroundTransparency = 1, ZIndex = 30 }, hud)
	local minX, maxX, minZ, maxZ = 1e9, -1e9, 1e9, -1e9
	for i = 0, N - 1 do local p = pts[i]; minX = math.min(minX, p.X); maxX = math.max(maxX, p.X); minZ = math.min(minZ, p.Z); maxZ = math.max(maxZ, p.Z) end
	local ms = math.min(140 / (maxX - minX), 110 / (maxZ - minZ))
	local function MX(x) return 10 + (x - minX) * ms end
	local function MY(z) return 10 + (z - minZ) * ms end
	for i = 0, N - 1, 6 do
		local a, b = pts[i], pts[(i + 6) % N]
		local x1, y1, x2, y2 = MX(a.X), MY(a.Z), MX(b.X), MY(b.Z)
		local len = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
		UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2), Size = UDim2.fromOffset(len + 4, 5), Rotation = math.deg(math.atan2(y2 - y1, x2 - x1)), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = .15, BorderSizePixel = 0, ZIndex = 30 }, mini)
	end
	local dots = {}
	local quitB = UI.new("TextButton", { Text = "Quit", FontFace = UI.H, TextSize = 14, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .5, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 124), Size = UDim2.fromOffset(70, 32), ZIndex = 31 }, hud)
	UI.corner(quitB, 12); UI.stroke(quitB, Color3.new(1, 1, 1), 2).Transparency = .5
	-- touch buttons
	if UIS.TouchEnabled then
		for i, b in ipairs({ { "<", "l", 0, 0 }, { ">", "r", 1, 0 }, { "DRIFT", "drift", -2, 1 }, { "STOP", "brake", -1, 1 } }) do
			local right = b[4] == 1
			local btn = UI.new("TextButton", { Text = b[1], FontFace = UI.H, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .45, AnchorPoint = Vector2.new(right and 1 or 0, 1), Position = right and UDim2.new(1, -24 + b[3] * 96 + 96, 1, -24) or UDim2.new(0, 24 + b[3] * 96, 1, -160), Size = UDim2.fromOffset(86, 86), ZIndex = 31 }, hud)
			UI.corner(btn, 43)
			btn.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch then input[b[2]] = true end end)
			btn.InputEnded:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch then input[b[2]] = false end end)
		end
	end

	----------------------------------------------------------------- menu, results, online
	local card
	local function setCard(c) if card then card:Destroy() end card = c; if c then j:add(c) end end
	local showMenu
	local function startRace(opts)
		opts = opts or {}
		clearRacers()
		if opts.online then
			local info = online.info
			local mine = makeKart(save.char, opts.myD, save.char == "me" and AVC or nil)
			local theirs = makeKart("x", opts.oppD, opts.oppLook)
			racers = info.iFirst and { mine, theirs } or { theirs, mine }
			for i, k in ipairs(racers) do
				local side = (i == 2) and -1 or 1; local i0 = N - 6; k.idx = i0
				local p = pts[i0] + norm[i0] * side * 3.5
				k.x, k.z = p.X, p.Z; k.tx, k.tz = p.X, p.Z; k.h = math.atan2(tang[i0].X, tang[i0].Z); k.th = k.h; k.lap = 0; k.half = false
			end
			theirs.remote = true; online.opp = theirs; me = mine
		else
			online = nil
			local order = { save.char }
			for _, k in ipairs(ORDER) do if k ~= save.char and k ~= "me" and #order < 4 then table.insert(order, k) end end
			for i, key in ipairs(order) do
				local k = makeKart(key, DRIVERS[key], key == "me" and AVC or nil)
				local row, side = math.floor((i - 1) / 2), ((i - 1) % 2 == 1) and -1 or 1
				local i0 = (N - 6 - row * 6) % N; k.idx = i0
				local p = pts[i0] + norm[i0] * side * 3.5
				k.x, k.z = p.X, p.Z; k.h = math.atan2(tang[i0].X, tang[i0].Z); k.lap = 0; k.half = false
				k.lane = rnd(-3, 3); k.ai = i ~= 1; k.skill = DIFF[save.diff] * rnd(.97, 1.02)
				table.insert(racers, k)
			end
			me = racers[1]
		end
		for _, d in ipairs(dots) do d:Destroy() end dots = {}
		for _, r in ipairs(racers) do
			local dt = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(r == me and 10 or 8, r == me and 10 or 8), BackgroundColor3 = W.hex(r.d.col), ZIndex = r == me and 33 or 32 }, mini)
			UI.corner(dt, 6); if r == me then UI.stroke(dt, Color3.new(1, 1, 1), 2) end
			r.dot = dt; table.insert(dots, dt)
		end
		finishOrder = {}; raceT = 0; mode = "count"; count = 3.5; laps = 3; startEngine()
		setCard(nil); hud.Visible = true
	end
	function finishRace()
		if online then
			mode = "finish"; online.sess.send({ t = "fin", time = me.time })
			toast(online.oppFin and "FINISH! 2nd" or "FINISH! 1st!")
			local my = {}
			online.waitTok = my
			task.delay(online.oppFin and 1.5 or 20, function() if online and online.waitTok == my then showResults() end end)
			return
		end
		mode = "finish"
		local pos = place()
		toast(pos == 1 and "FINISH! 1st!" or ("FINISH! " .. ord(pos)))
		task.delay(2.5, function()
			if mode ~= "finish" then return end
			local rest = {}
			for _, r in ipairs(racers) do if not r.done then table.insert(rest, r) end end
			table.sort(rest, function(a, b) return progress(a) > progress(b) end)
			for i, r in ipairs(rest) do r.done = true; r.time = raceT + 2 + (i - 1) * 1.6; table.insert(finishOrder, r) end
			local myPos = table.find(finishOrder, me)
			if myPos == 1 then save.wins = (save.wins or 0) + 1 end
			local b = save.best[save.diff]; if not b or me.time < b then save.best[save.diff] = me.time end
			LS.set("bj_kart", save)
			local lines = {}
			for i, r in ipairs(finishOrder) do table.insert(lines, (r == me and "<b>" or "") .. i .. ". " .. r.d.name .. (r == me and " (you)" or "") .. "   " .. fmt(r.time) .. (r == me and "</b>" or "")) end
			hud.Visible = false; stopEngine()
			setCard(W.card(gui, ctx, { title = myPos == 1 and "You win!" or ({ "", "2nd place", "3rd place", "4th place" })[myPos], h2 = true, text = table.concat(lines, "\n"),
				small = "Best time (" .. save.diff .. "): " .. fmt(save.best[save.diff]) .. " · Wins: " .. save.wins,
				buttons = { { "Race again", function() startRace() end, go = true }, { "Menu", function() showMenu() end }, { "Big John home", function() ctx.back() end } } }))
		end)
	end
	function showResults()
		if not online or online.shown or not me.done then return end
		online.shown = true
		local opp = online.opp
		if not opp.done then opp.time = nil end
		local all = { me, opp }
		table.sort(all, function(a, b) return (a.time or 1e9) < (b.time or 1e9) end)
		local won = all[1] == me
		if won then save.wins = (save.wins or 0) + 1 end
		LS.set("bj_kart", save)
		local lines = {}
		for i, r in ipairs(all) do table.insert(lines, i .. ". " .. (r == me and "You" or online.info.opp.name) .. "   " .. (r.time == nil and (online.left and "left" or "did not finish") or fmt(r.time))) end
		hud.Visible = false; stopEngine()
		if online.lobby then online.lobby.free() end
		setCard(W.card(gui, ctx, { title = won and "You win!" or (online.info.opp.name .. " wins"), h2 = true, text = table.concat(lines, "\n"), small = "Online race · Wins: " .. save.wins,
			buttons = { { "Back to online", function() if online and online.sess then online.sess.close() end online = nil; showMenu(true) end, go = true }, { "Menu", function() showMenu() end }, { "Big John home", function() ctx.back() end } } }))
	end
	local Online = ctx.online()
	local function driverFromSpec(spec, name)
		if spec and spec.key == "me" and type(spec.av) == "table" then
			local lk = Look.sanitize(spec.av)
			return { name = name, col = tonumber(lk.c:sub(2), 16), top = 34.5, acc = 23, grip = 2.4 }, lk
		end
		local k = (spec and DRIVERS[spec.key] and spec.key ~= "me") and spec.key or "bj"
		local d = table.clone(DRIVERS[k]); d.name = name
		return d, W.CREW[k]
	end
	local function mySpec() return { key = save.char, av = save.char == "me" and AVC or nil } end
	local function startOnline(info)
		if online and online.sess then online.sess.close() end
		online = { info = info, oppSpec = nil, sentHi = false, oppFin = nil, left = false, lobby = online and online.lobby }
		setCard(W.card(gui, ctx, { title = "Connecting to " .. info.opp.name .. "…", h2 = true }))
		if online.lobby then online.lobby.playing() end
		local function go()
			local myD = table.clone(save.char == "me" and DRIVERS.me or DRIVERS[save.char]); myD.name = "You"
			local oppD, oppLook = driverFromSpec(online.oppSpec, info.opp.name)
			startRace({ online = true, myD = myD, oppD = oppD, oppLook = oppLook })
		end
		online.sess = Online.session(info, {
			onReady = function() online.sess.send({ t = "hi", spec = mySpec() }); online.sentHi = true end,
			onMsg = function(m)
				if not online then return end
				if m.t == "hi" then
					online.oppSpec = m.spec
					if not online.sentHi then online.sess.send({ t = "hi", spec = mySpec() }); online.sentHi = true end
					if info.iFirst and not online.started then online.started = true; online.sess.send({ t = "go" }); go() end
				elseif m.t == "go" and not online.started then online.started = true; go()
				elseif m.t == "st" and online.opp then
					local o = online.opp; o.tx = tonumber(m.x) or o.tx; o.tz = tonumber(m.z) or o.tz; o.th = tonumber(m.h) or o.th; o.v = tonumber(m.v) or 0
					o.idx = math.clamp(math.floor(tonumber(m.i) or 0), 0, N - 1); o.lap = math.floor(tonumber(m.l) or 0); o.half = m.hf == 1; o.boost = tonumber(m.b) or 0; o.driftDir = tonumber(m.dd) or 0; o.steer = tonumber(m.s) or 0
				elseif m.t == "fin" and online.opp then
					online.oppFin = tonumber(m.time); online.opp.done = true; online.opp.time = online.oppFin
					if not table.find(finishOrder, online.opp) then table.insert(finishOrder, online.opp) end
					if not me.done then toast(info.opp.name .. " finished!") else showResults() end
				end
			end,
			onLeft = function()
				if not online then return end
				online.left = true; toast(info.opp.name .. " left the race")
				if not online.started then showMenu() end
			end,
		})
	end
	function showMenu(toOnline)
		mode = "menu"; hud.Visible = false; stopEngine()
		if online and online.sess and not toOnline then online.sess.close(); online = nil end
		local c, parts
		if toOnline then
			c, parts = W.card(gui, ctx, { title = "Race online", h2 = true, small = "Online races are 1 v 1, 3 laps. You drive the John you picked on the menu.", buttons = { { "Back", function() showMenu() end } } })
			setCard(c)
			local holder = UI.new("Frame", { Size = UDim2.fromOffset(460, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = UI.CARD, LayoutOrder = 5, ZIndex = 42 }, parts.title.Parent.Parent)
			UI.corner(holder, 16); UI.pad(holder, 14)
			local _, api = Online.mount(holder, UI, { kind = "kart", onStart = startOnline })
			online = online or {}; online.lobby = api
			for _, d in ipairs(holder:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = math.max(d.ZIndex, 43) end end
			holder.DescendantAdded:Connect(function(d) if d:IsA("GuiObject") then d.ZIndex = math.max(d.ZIndex, 43) end end)
			return
		end
		c, parts = W.card(gui, ctx, { title = "JOHN KART", text = "",
			buttons = { { "Race!", function() startRace() end, go = true }, { "Race online", function() showMenu(true) end, go = true }, { "Big John home", function() ctx.back() end, newRow = true } },
			small = (save.best[save.diff] and ("Best time (" .. save.diff .. "): " .. fmt(save.best[save.diff]) .. "\n") or "") .. "3 laps. Orange arrows give you a boost. Hold drift while turning, then let go for a boost." })
		setCard(c)
		parts.text.Visible = false
		local col = parts.text.Parent
		local chars = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 64), BackgroundTransparency = 1, LayoutOrder = 3, ZIndex = 42 }, col)
		UI.list(chars, Enum.FillDirection.Horizontal, 8)
		for i, key in ipairs(ORDER) do
			local d = DRIVERS[key]
			local on = key == save.char
			local b = UI.new("TextButton", { Text = "", Size = UDim2.fromOffset(130, 60), BackgroundColor3 = on and W.hex(d.col) or Color3.new(0, 0, 0), BackgroundTransparency = on and 0 or .45, LayoutOrder = i, ZIndex = 42 }, chars)
			UI.corner(b, 12); UI.stroke(b, W.hex(d.col), 3)
			UI.label(b, key == "me" and "You" or d.name, 15, { Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 22), FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), ZIndex = 43 })
			UI.label(b, d.txt, 12, { Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 0, 18), FontFace = UI.B, TextColor3 = Color3.new(1, 1, 1), TextTransparency = .15, ZIndex = 43 })
			b.Activated:Connect(function() save.char = key; LS.set("bj_kart", save); showMenu() end)
		end
		local seg = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = 4, ZIndex = 42 }, col)
		UI.list(seg, Enum.FillDirection.Horizontal, 6)
		for i, dname in ipairs({ "easy", "normal", "hard" }) do
			local sel = dname == save.diff
			local b = UI.new("TextButton", { Text = dname:sub(1, 1):upper() .. dname:sub(2), FontFace = UI.H, TextSize = 15, TextColor3 = sel and UI.DARK or Color3.new(1, 1, 1), BackgroundColor3 = sel and UI.HI or Color3.new(0, 0, 0), BackgroundTransparency = sel and 0 or .5, Size = UDim2.fromOffset(100, 36), LayoutOrder = i, ZIndex = 42 }, seg)
			UI.corner(b, 12)
			b.Activated:Connect(function() save.diff = dname; LS.set("bj_kart", save); showMenu() end)
		end
	end
	quitB.Activated:Connect(function() showMenu() end)
	W.keys(j, function(k) if k == "escape" and mode ~= "menu" then showMenu() end end)

	----------------------------------------------------------------- loop
	local camPos = V(0, 8, 20)
	local menuT, sendT, lastCount = 0, 0, nil
	W.loop(j, function(dt)
		dt = math.min(.05, dt)
		-- keyboard + controller (RT gas, LT brake, X / RB drift, left stick steer) + touch
		local sx = 0
		for _, s in ipairs(UIS:GetGamepadState(Enum.UserInputType.Gamepad1)) do if s.KeyCode == Enum.KeyCode.Thumbstick1 and math.abs(s.Position.X) > .2 then sx = s.Position.X end end
		local pad = UIS:GetGamepadConnected(Enum.UserInputType.Gamepad1)
		local function gp(kc) return pad and UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, kc) end
		local touchL, touchR = input._tl, input._tr
		input.steer = sx ~= 0 and -sx or nil
		local kl, kr = W.held("arrowleft") or W.held("a"), W.held("arrowright") or W.held("d")
		if UIS.TouchEnabled then
			-- touch buttons set input.l / input.r directly; phones accelerate by themselves
			input.gas = not input.brake
		else
			input.l = kl or gp(Enum.KeyCode.DPadLeft); input.r = kr or gp(Enum.KeyCode.DPadRight)
			input.gas = W.held("arrowup") or W.held("w") or gp(Enum.KeyCode.ButtonR2) or gp(Enum.KeyCode.ButtonA)
			input.brake = W.held("arrowdown") or W.held("s") or gp(Enum.KeyCode.ButtonL2)
			input.drift = W.held(" ") or W.held("shift") or gp(Enum.KeyCode.ButtonX) or gp(Enum.KeyCode.ButtonR1)
		end
		if mode == "menu" then
			menuT += dt * .06
			local i = math.floor((menuT % 1) * N); local p = pts[i]
			C.look(toWorld(V(p.X + 30, 22, p.Z + 30)), toWorld(V(p.X, 0, p.Z)))
			return
		end
		if mode == "count" then
			count -= dt
			local c = math.ceil(count)
			if c ~= lastCount then lastCount = c; countL.Text = (c > 0 and c <= 3) and tostring(c) or ""; if c > 0 and c <= 3 then beep(440, .2) end end
			if count <= 0 then mode = "race"; countL.Text = "GO!"; beep(880, .4); task.delay(.7, function() if countL.Text == "GO!" then countL.Text = "" end end) end
		end
		if mode == "race" or mode == "finish" then
			raceT += dt
			for _, k in ipairs(racers) do physics(k, dt) end
			if not online then collide() end
		end
		bumpT = math.max(0, bumpT - dt)
		if eng and me then local f = 60 + math.abs(me.v) * 6; eng.o.frequency:setTargetAtTime(f, Snd.now(), .05); eng.o2.frequency:setTargetAtTime(f * .5, Snd.now(), .05) end
		if online and online.sess and me and (mode == "race" or mode == "finish" or mode == "count") then
			sendT -= dt
			if sendT <= 0 then
				sendT = 1 / 15
				online.sess.send({ t = "st", x = math.floor(me.x * 100) / 100, z = math.floor(me.z * 100) / 100, h = math.floor(me.h * 1000) / 1000, v = math.floor(me.v * 10) / 10, i = me.idx, l = me.lap, hf = me.half and 1 or 0, b = math.floor(me.boost * 100) / 100, dd = me.driftDir, s = math.floor(me.steer * 100) / 100 })
			end
		end
		for _, k in ipairs(racers) do
			local cf = CFrame.new(toWorld(V(k.x, 0, k.z))) * CFrame.Angles(0, k.h + (k.driftDir ~= 0 and k.driftDir * .35 or 0), 0)
			k.g:PivotTo(cf)
			k.flame.Transparency = k.boost > 0 and .15 or 1
			k.john.cf(cf * CFrame.new(0, .02 * S, -.35 * S) * CFrame.Angles(0, math.pi, 0))
			if k.dot then k.dot.Position = UDim2.fromOffset(MX(k.x), MY(k.z)) end
		end
		if me then
			local back = V(-math.sin(me.h) * 9, 4.2, -math.cos(me.h) * 9)
			camPos = camPos:Lerp(V(me.x, 0, me.z) + back, math.min(1, dt * 6))
			C.look(toWorld(camPos), toWorld(V(me.x + math.sin(me.h) * 6, 1.5, me.z + math.cos(me.h) * 6)))
			C.fov(66 + (me.boost > 0 and 10 or 0) + math.max(0, me.v - 20) * .3)
			local pos = place() or 1
			posL.Text = pos .. "<font size=\"26\">" .. (({ "st", "nd", "rd", "th" })[pos] or "th") .. "</font>"
			lapL.Text = "Lap " .. math.min(laps, math.max(1, me.lap + 1)) .. "/" .. laps
			timeL.Text = fmt(raceT); spdL.Text = math.floor(math.abs(me.v) * 3.6 + .5) .. " km/h"
			driftL.TextTransparency = me.drift > .9 and 0 or me.drift > 0 and .5 or 1
		end
	end, .05)
	j:add(function() clearRacers(); if online and online.sess then online.sess.close() end end)
	-- the real character waits out of sight
	local real = W.body(j); real.setHidden(true)
	j:add(game:GetService("RunService").Heartbeat:Connect(function() real.set(O + V(0, -300, 0), 0) end))
	if Online.pending and Online.pending.kind == "kart" then showMenu(true) else showMenu() end
	return { stop = function() j:clean() end, debug = { start = startRace, input = input, state = function() return { mode = mode, me = me and { x = me.x, z = me.z, v = me.v, lap = me.lap, idx = me.idx }, n = #racers } end } }
end
