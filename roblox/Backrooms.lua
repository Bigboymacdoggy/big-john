-- Big John's Backrooms: a port of the website's backrooms/bk.js. Endless rooms made from the same hashed grid (4 m cells,
-- 6x6 cell chunks, walls, halls, pillars and ceiling lights), the same three levels and textures, first-person movement
-- with stamina, noise and a torch, tapes, the exit door, and Big John's AI (sight lines across the grid, hearing, BFS paths,
-- wander / search / chase). With friends: up to 4 players in a room; the host runs Big John, like the website.
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Z = require(BJ:WaitForChild("Zone"))
local W = require(BJ:WaitForChild("Web3D"))
local Snd = require(BJ:WaitForChild("Snd"))
local tone, noise = Snd.tone, Snd.noise
local Look = require(BJ:WaitForChild("JohnLook"))
local Tex = require(BJ:WaitForChild("Tex3D"))

local V = Vector3.new
local C, H, CH = 4, 3, 6
local LEVELS = {
	{ name = "Level 0", sub = "The Yellow Rooms", fog = 0xb8a65a, fogN = 3, fogF = 24, amb = 0xfff2b0, ambI = .55, wall = .38, hall = .22, lit = .6, light = 0xfff4c8, lightI = 7, chase = 5.0, walk = 2.3, tapes = 5, dark = false, tx = { "bk_wall", "bk_carpet", "bk_ceiling" } },
	{ name = "Level 1", sub = "The Car Park", fog = 0x08090b, fogN = 2, fogF = 20, amb = 0x8090a0, ambI = .12, wall = .25, hall = .5, lit = .22, light = 0xd8e8ff, lightI = 6, chase = 5.5, walk = 2.6, tapes = 5, dark = true, tx = { "bk1_wall", "bk1_floor", "bk1_ceil" } },
	{ name = "Level 2", sub = "The Pool Rooms", fog = 0xcfe8f0, fogN = 4, fogF = 28, amb = 0xe0f4ff, ambI = .9, wall = .33, hall = .35, lit = .7, light = 0xffffff, lightI = 6, chase = 6.0, walk = 2.8, tapes = 5, dark = false, water = true, tx = { "bk2_wall", "bk2_floor", "bk2_ceil" } },
}
local QC = { "Over here!", "RUN!", "Found something", "Wait for me!" }

-- 32-bit integer helpers so the hash matches the website's bit maths
local TWO32 = 4294967296
local function u32(x) return x % TWO32 end
local function imul(a, b)
	a, b = u32(a), u32(b)
	local al, ah = a % 65536, math.floor(a / 65536)
	local bl, bh = b % 65536, math.floor(b / 65536)
	return u32(((ah * bl + al * bh) % 65536) * 65536 + al * bl)
end

return function(gui, ctx)
	local UI, LS = ctx.UI, ctx.LS
	local j = Z.janitor()
	-- bk.js sounds
	local hum
	local function humOn()
		if hum or not Snd.on then return end
		local o, o2, f, g = Snd.osc("sawtooth", 120), Snd.osc("square", 240.6), Snd.filter("bandpass", 900, 2), Snd.gain(0)
		Snd.connect(o, f, g); Snd.connect(o2, f, g); o:start(); o2:start()
		local ns, lp, ng = Snd.buffer(2, nil, true), Snd.filter("lowpass", 180), Snd.gain(0)
		Snd.connect(ns, lp, ng); ns:start()
		local c1, c2, cg, cl = Snd.osc("sawtooth", 55), Snd.osc("sawtooth", 58.3), Snd.gain(0), Snd.filter("lowpass", 400)
		Snd.connect(c1, cl, cg); Snd.connect(c2, cl, cg); c1:start(); c2:start()
		hum = { o = o, o2 = o2, g = g, ns = ns, ng = ng, c1 = c1, c2 = c2, cg = cg }
	end
	local function humOff() if not hum then return end for _, k in ipairs({ "o", "o2", "ns", "c1", "c2" }) do hum[k]:stop() end hum = nil end
	j:add(humOff)
	local function blip(f1, f2, d, type, v, p, delay) Snd.tone(f1, f2, d, type, v, delay) end
	local function thud(v, p, lp) Snd.noise(.2, v, lp or 200, 3) end
	local function radarSnd(v, p, f) f = f or 1; blip(1400 * f, 1300 * f, .07, "square", .03 * v, p) end
	local function stepSnd(d) local v = math.min(1.2, 5 / math.max(1, d * d * .25)); if v < .02 then return end thud(v, 0, 160 + 400 / math.max(1, d)); blip(70, 45, .15, "sine", v * .4) end
	local function spottedSnd() W.rumble(.6, .3); blip(60, 35, 1.2, "sawtooth", .35); thud(1.2, 0, 900); blip(1800, 500, .6, "sawtooth", .05) end
	local function ambient()
		local r = math.random()
		if r < .3 then for i = 0, 2 do task.delay(i * .33, function() thud(.35, 0, 300) end) end
		elseif r < .55 then blip(180, 120, 2.5, "sawtooth", .015)
		elseif r < .75 then blip(300, 296, 1.8, "sine", .02); blip(302, 299, 1.8, "sine", .02)
		else thud(.6, 0, 120) end
	end
	local ambT, radarT = 6, 0
	ctx.lock(true)
	local S = W.K
	local O = Z.origin("Backrooms")
	local F = Instance.new("Folder"); F.Name = "Backrooms"; F.Parent = workspace; j:add(F)
	local B = W.builder(F, O, S)
	local function toWorld(p) return O + p * S end
	local Cam = W.camera(j, 72)
	local cam = Cam.cam

	local LV, lvI, seed = LEVELS[1], 0, 1
	local function hash(x, z, s)
		local h = u32(x * 374761393 + z * 668265263 + s * 2246822519 + seed * 3266489917)
		h = imul(bit32.bxor(h, bit32.rshift(h, 13)), 1274126177)
		h = bit32.bxor(h, bit32.rshift(h, 16))
		return u32(h) / TWO32
	end
	local function hall(cx, cz) return hash(math.floor(cx / 5), math.floor(cz / 5), 9) < LV.hall end
	local function safe(cx, cz) return math.abs(cx) <= 1 and math.abs(cz) <= 1 end
	local function wallE(cx, cz)
		if safe(cx, cz) and safe(cx + 1, cz) then return false end
		if hall(cx, cz) and hall(cx + 1, cz) then return hash(cx, cz, 1) < .06 end
		return hash(cx, cz, 1) < LV.wall
	end
	local function wallS(cx, cz)
		if safe(cx, cz) and safe(cx, cz + 1) then return false end
		if hall(cx, cz) and hall(cx, cz + 1) then return hash(cx, cz, 2) < .06 end
		return hash(cx, cz, 2) < LV.wall
	end
	local function pillar(cx, cz) return hall(cx, cz) and hash(cx, cz, 3) < .5 and not safe(cx, cz) end
	local function lightAt(cx, cz) local r = hash(cx, cz, 4) return r < LV.lit and (hash(cx, cz, 5) < .12 and 2 or 1) or 0 end
	local function blocked(ax, az, bx, bz)
		if bx == ax + 1 then return wallE(ax, az) elseif bx == ax - 1 then return wallE(bx, az) elseif bz == az + 1 then return wallS(ax, az) else return wallS(ax, bz) end
	end

	----------------------------------------------------------------- chunks
	local chunks = {}
	local function texPart(p, name, faces, u, v)
		for _, f in ipairs(faces) do
			local t = Instance.new("Texture"); t.Texture = Tex.TEX[name]; t.Face = f; t.StudsPerTileU = u * S; t.StudsPerTileV = v * S; t.Parent = p
		end
	end
	local SIDES = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }
	local function buildChunk(kx, kz)
		local g = Instance.new("Folder"); g.Name = kx .. "," .. kz
		local x0, z0 = kx * CH * C, kz * CH * C
		local size = CH * C
		local fl = B.box(x0 + size / 2, -.05, z0 + size / 2, size, .1, size, 0xffffff, { Parent = g }); texPart(fl, LV.tx[2], { Enum.NormalId.Top }, size / CH, size / CH)
		local ce = B.box(x0 + size / 2, H + .05, z0 + size / 2, size, .1, size, 0xffffff, { Parent = g }); texPart(ce, LV.tx[3], { Enum.NormalId.Bottom }, size / (CH * 2), size / (CH * 2))
		if LV.water then B.box(x0 + size / 2, .12, z0 + size / 2, size, .02, size, 0x6fc4dc, { Parent = g, Transparency = .65, Reflectance = .2 }) end
		for i = 0, CH - 1 do for k = 0, CH - 1 do
			local cx, cz = kx * CH + i, kz * CH + k
			if wallE(cx, cz) then local w = B.box((cx + 1) * C, H / 2, cz * C + C / 2, .2, H, C + .2, 0xffffff, { Parent = g }); texPart(w, LV.tx[1], { Enum.NormalId.Left, Enum.NormalId.Right }, C + .2, H / .75) end
			if wallS(cx, cz) then local w = B.box(cx * C + C / 2, H / 2, (cz + 1) * C, C + .2, H, .2, 0xffffff, { Parent = g }); texPart(w, LV.tx[1], { Enum.NormalId.Front, Enum.NormalId.Back }, C + .2, H / .75) end
			if pillar(cx, cz) then local p = B.box(cx * C, H / 2, cz * C, .7, H, .7, 0xffffff, { Parent = g }); texPart(p, LV.tx[1], SIDES, C + .2, H / .75) end
			local l = lightAt(cx, cz)
			B.box(cx * C + C / 2, H - .02, cz * C + C / 2, 1.2, .04, .6, l > 0 and W.hex(LV.light) or W.hex(0x777766), { Parent = g, Material = l > 0 and Enum.Material.Neon or Enum.Material.SmoothPlastic })
		end end
		g.Parent = F
		return g
	end
	local function updateChunks(px, pz)
		local kx, kz = math.floor(px / (C * CH)), math.floor(pz / (C * CH))
		local want = {}
		for i = -2, 2 do for k = -2, 2 do
			local key = (kx + i) .. "," .. (kz + k); want[key] = true
			if not chunks[key] then chunks[key] = buildChunk(kx + i, kz + k) end
		end end
		for key, c in pairs(chunks) do if not want[key] then c:Destroy(); chunks[key] = nil end end
	end
	local function clearChunks() for key, c in pairs(chunks) do c:Destroy(); chunks[key] = nil end end

	-- real lights: the nearest working ceiling lights
	local pls = {}
	for i = 1, 7 do
		local a = B.box(0, 0, 0, .02, .02, .02, 0, { Transparency = 1 })
		local l = Instance.new("PointLight"); l.Range = 9 * S; l.Brightness = 0; l.Shadows = false; l.Parent = a
		pls[i] = { a = a, l = l }
	end
	local torchPart = B.box(0, 0, 0, .02, .02, .02, 0, { Transparency = 1 })
	local torch = Instance.new("SpotLight"); torch.Range = 55; torch.Angle = 52; torch.Brightness = 0; torch.Color = W.hex(0xfff6e0); torch.Face = Enum.NormalId.Front; torch.Shadows = false; torch.Parent = torchPart
	local lastLightCell
	local bj
	local function updateLights(px, pz, t)
		local cx, cz = math.floor(px / C), math.floor(pz / C)
		local key = cx .. "," .. cz
		if key ~= lastLightCell then
			lastLightCell = key
			local list = {}
			for i = -4, 4 do for k = -4, 4 do local l = lightAt(cx + i, cz + k); if l > 0 then table.insert(list, { cx + i, cz + k, l, i * i + k * k }) end end end
			table.sort(list, function(a, b) return a[4] < b[4] end)
			for n, p in ipairs(pls) do
				local it = list[n]; p.it = it
				if it then p.a.CFrame = CFrame.new(toWorld(V(it[1] * C + C / 2, H - .3, it[2] * C + C / 2))) end
			end
		end
		for _, p in ipairs(pls) do
			local it = p.it
			if not it then p.l.Brightness = 0
			else
				local k = 1
				if it[3] == 2 then k = (math.sin(t * 23 + it[1]) > .2 or math.random() < .1) and 1 or .05 end
				if bj and bj.hunt and math.sqrt((it[1] * C + C / 2 - bj.x) ^ 2 + (it[2] * C + C / 2 - bj.z) ^ 2) < 6 and math.random() < .3 then k *= .1 end
				p.l.Brightness = LV.lightI * .3 * k; p.l.Color = W.hex(LV.light)
			end
		end
	end

	----------------------------------------------------------------- collision, sight, paths
	local PR = .32
	local function pushBox(p, bx, bz, hx, hz)
		local nx, nz = math.clamp(p.x, bx - hx, bx + hx), math.clamp(p.z, bz - hz, bz + hz)
		local dx, dz = p.x - nx, p.z - nz; local d = math.sqrt(dx * dx + dz * dz)
		if d < PR then if d < 1e-5 then p.x += PR return end p.x = nx + dx / d * PR; p.z = nz + dz / d * PR end
	end
	local function collide(p)
		local cx, cz = math.floor(p.x / C), math.floor(p.z / C)
		for i = -1, 1 do for k = -1, 1 do
			local x, z = cx + i, cz + k
			if wallE(x, z) then pushBox(p, (x + 1) * C, z * C + C / 2, .1, C / 2 + .1) end
			if wallS(x, z) then pushBox(p, x * C + C / 2, (z + 1) * C, C / 2 + .1, .1) end
			if pillar(x, z) then pushBox(p, x * C, z * C, .35, .35) end
		end end
	end
	local function cellOf(x, z) return math.floor(x / C), math.floor(z / C) end
	local function sees(ax, az, bx, bz, maxD)
		local dx, dz = bx - ax, bz - az; local d = math.sqrt(dx * dx + dz * dz)
		if d > maxD then return false end
		local n = math.ceil(d / .3)
		local pcx, pcz = cellOf(ax, az)
		for i = 1, n do
			local x, z = ax + dx * i / n, az + dz * i / n
			local cx, cz = cellOf(x, z)
			if cx ~= pcx or cz ~= pcz then
				if cx ~= pcx and cz ~= pcz then
					if (blocked(pcx, pcz, cx, pcz) or blocked(cx, pcz, cx, cz)) and (blocked(pcx, pcz, pcx, cz) or blocked(pcx, cz, cx, cz)) then return false end
				elseif blocked(pcx, pcz, cx, cz) then return false end
				pcx, pcz = cx, cz
			end
			local rx, rz = math.floor(x / C + .5), math.floor(z / C + .5)
			if pillar(rx, rz) and math.abs(x - rx * C) < .35 and math.abs(z - rz * C) < .35 then return false end
		end
		return true
	end
	local function bfs(sx, sz, R, stop)
		local seen, q, head = {}, { { sx, sz } }, 1
		seen[sx .. "," .. sz] = { sx, sz, 0, nil }
		while head <= #q do
			local x, z = q[head][1], q[head][2]; head += 1
			local cur = seen[x .. "," .. z]
			if stop and stop(x, z, cur[3]) then return seen, x .. "," .. z end
			for _, nb in ipairs({ { x + 1, z }, { x - 1, z }, { x, z + 1 }, { x, z - 1 } }) do
				local nx, nz = nb[1], nb[2]
				if math.abs(nx - sx) <= R and math.abs(nz - sz) <= R then
					local k = nx .. "," .. nz
					if not seen[k] and not blocked(x, z, nx, nz) then seen[k] = { nx, nz, cur[3] + 1, x .. "," .. z }; table.insert(q, { nx, nz }) end
				end
			end
		end
		return seen, nil
	end
	local function values(t) local out = {} for _, v in pairs(t) do table.insert(out, v) end return out end

	----------------------------------------------------------------- player, tapes, exit
	local P = { x = C / 2, z = C / 2, yaw = 0, pitch = 0, stam = 1, batt = 1, light = false, bob = 0, noise = 0 }
	local mode, tapes, got, exitDoor, deaths, timeT = "menu", {}, 0, nil, 0, 0
	local progress = LS.get("bj_back_prog", nil) or { lv = 0 }
	local tapeCells, collected = {}, {}
	local inGame = false
	local mp = nil
	local say
	local function makeTape(cx, cz, k)
		local m = Instance.new("Model")
		local b = B.box(0, 0, 0, .38, .07, .22, 0x1a1a1a, { Parent = m }); m.PrimaryPart = b
		local lab = B.box(0, .036, 0, .26, .002, .13, 0xffffff, { Parent = m, Transparency = 1 }); B.decal(lab, "bk_tape", Enum.NormalId.Top)
		local glow = Instance.new("PointLight"); glow.Color = W.hex(0xff3050); glow.Range = 3 * S; glow.Brightness = .5; glow.Parent = b
		m.Parent = F
		local x, z = cx * C + C / 2 + (hash(cx, cz, 7) - .5) * 1.6, cz * C + C / 2 + (hash(cx, cz, 8) - .5) * 1.6
		return { g = m, cx = cx, cz = cz, k = k, x = x, z = z, ry = hash(cx, cz, 6) * 6 }
	end
	local function spreadTapes()
		local pcx, pcz = cellOf(P.x, P.z)
		local seen = bfs(pcx, pcz, 26)
		local far = {}
		for _, c in pairs(seen) do if c[3] >= 7 and c[3] <= 22 then table.insert(far, c) end end
		local pick = {}
		for _ = 1, 400 do
			if #pick >= LV.tapes or #far == 0 then break end
			local c = far[math.random(1, #far)]
			local ok = true
			for _, q in ipairs(pick) do if math.abs(q[1] - c[1]) + math.abs(q[2] - c[2]) <= 6 then ok = false end end
			if ok then table.insert(pick, { c[1], c[2] }) end
		end
		return pick
	end
	local function buildTapes(cells, col)
		for _, t in ipairs(tapes) do t.g:Destroy() end
		tapeCells = cells; collected = {}; for _, k in ipairs(col or {}) do collected[k] = true end
		tapes = {}
		for k, c in ipairs(cells) do if not collected[k] then table.insert(tapes, makeTape(c[1], c[2], k)) end end
		got = 0; for _ in pairs(collected) do got += 1 end
	end
	local exitParts
	local function openExit(at)
		if exitDoor then return end
		local c = at
		if not c then
			local pcx, pcz = cellOf(P.x, P.z)
			local seen = bfs(pcx, pcz, 26)
			local far = {}
			for _, q in pairs(seen) do if q[3] >= 9 and q[3] <= 16 then table.insert(far, q) end end
			c = far[1] and far[math.random(1, #far)] or { pcx + 3, pcz }
			c = { c[1], c[2] }
		end
		local m = Instance.new("Model")
		local root = B.box(0, 0, 0, .02, .02, .02, 0, { Parent = m, Transparency = 1 }); m.PrimaryPart = root
		B.box(0, 1.05, 0, 1.1, 2.1, .08, 0xffffff, { Parent = m, Material = Enum.Material.Neon })
		for _, s in ipairs({ -1, 1 }) do B.box(s * .6, 1.1, 0, .12, 2.2, .2, 0x555555, { Parent = m }) end
		B.box(0, 2.2, 0, 1.32, .12, .2, 0x555555, { Parent = m })
		local sign = B.box(0, 2.5, 0, .7, .26, .02, 0x003366, { Parent = m, Color = Color3.fromRGB(0, 102, 51) })
		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.CanvasSize = Vector2.new(128, 48); sg.LightInfluence = 0; sg.Parent = sign
			local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Text = "EXIT"; l.TextColor3 = Color3.fromRGB(125, 255, 176); l.FontFace = UI.H; l.TextSize = 34; l.Parent = sg
		end
		local la = B.box(0, 1.4, .8, .02, .02, .02, 0, { Parent = m, Transparency = 1 })
		local pl = Instance.new("PointLight"); pl.Color = W.hex(0xe8fff0); pl.Range = 8 * S; pl.Brightness = 2; pl.Parent = la
		m.Parent = F
		local x, z = c[1] * C + C / 2, c[2] * C + C / 2
		m:PivotTo(CFrame.new(toWorld(V(x, 0, z))) * CFrame.Angles(0, hash(c[1], c[2], 11) * 6.28, 0))
		exitDoor = { g = m, cx = c[1], cz = c[2], x = x, z = z }
		say("The exit is open. Follow the signal."); radarSnd(1, 0, 1.5)
	end

	----------------------------------------------------------------- Big John
	local bjm = W.puppet(F, "bj", 1.25); bjm.face("creepy")
	bj = { x = 0, z = 0, ry = 0, rot = 0, moving = false, speed = 2, spotted = 0, state = "wander", path = {}, repath = 0, lastSeen = nil, searchT = 0, hunt = false, seenT = 0, spawnT = 0 }
	local function meAlive() return mode == "play" or mode == "paused" or mode == "intro" end
	local function targets()
		local t = {}
		if meAlive() then table.insert(t, { x = P.x, z = P.z, noise = P.noise, light = P.light }) end
		if mp then for _, p in pairs(mp.peers) do if p.alive and p.inGame then table.insert(t, { x = p.x, z = p.z, noise = p.noise, light = p.light }) end end end
		return t
	end
	local function placeBJ()
		local tg = targets()
		local from = #tg > 0 and tg[math.random(1, #tg)] or { x = P.x, z = P.z }
		local pcx, pcz = cellOf(from.x, from.z)
		local seen = bfs(pcx, pcz, 24)
		local far = {}
		for _, c in pairs(seen) do
			if c[3] >= 12 and c[3] <= 18 then
				local ok = true
				for _, t in ipairs(tg) do if math.sqrt((t.x - (c[1] * C + 2)) ^ 2 + (t.z - (c[2] * C + 2)) ^ 2) <= 30 then ok = false end end
				if ok then table.insert(far, c) end
			end
		end
		local c = far[1] and far[math.random(1, #far)] or { pcx + 10, pcz }
		bj.x, bj.z = c[1] * C + C / 2, c[2] * C + C / 2
		bj.state = "wander"; bj.path = {}; bj.lastSeen = nil; bj.hunt = false; bj.spawnT = 8
	end
	local function pathTo(tx, tz)
		local sx, sz = cellOf(bj.x, bj.z)
		local seen, e = bfs(sx, sz, 22, function(x, z) return x == tx and z == tz end)
		if not e then return {} end
		local out, k = {}, e
		while k do local c = seen[k]; table.insert(out, 1, { c[1], c[2] }); k = c[4] end
		table.remove(out, 1)
		return out
	end
	local function bjAI(dt)
		bj.spawnT -= dt
		local tg = targets(); if #tg == 0 then return end
		local seenT, sd, heardT, hl, near = nil, 1e9, nil, 0, 1e9
		for _, t in ipairs(tg) do
			local d = math.sqrt((t.x - bj.x) ^ 2 + (t.z - bj.z) ^ 2)
			near = math.min(near, d)
			local range = LV.dark and (t.light and 26 or 9) or 22
			if bj.spawnT <= 0 and d < sd and sees(bj.x, bj.z, t.x, t.z, range) then seenT = t; sd = d end
			if bj.spawnT <= 0 and d < t.noise and t.noise / math.max(1, d) > hl then heardT = t; hl = t.noise / math.max(1, d) end
		end
		if seenT then
			bj.seenT += dt
			if bj.seenT > (bj.state == "chase" and 0 or .35) then
				if bj.state ~= "chase" then bj.path = {}; bj.repath = 0; bj.spotted += 1 end
				bj.state = "chase"; bj.lastSeen = { x = seenT.x, z = seenT.z }
			end
		else
			bj.seenT = 0
			if bj.state == "chase" then bj.state = "search"; bj.searchT = 7; bj.repath = 0 end
		end
		if heardT and bj.state ~= "chase" then if bj.state ~= "search" then bj.path = {} end bj.state = "search"; bj.searchT = 7; bj.lastSeen = { x = heardT.x, z = heardT.z }; bj.repath = 0 end
		bj.hunt = bj.state == "chase"; bj.repath -= dt
		local speed = LV.walk
		if bj.state == "chase" then
			speed = LV.chase
			local me = bj.lastSeen
			local pcx, pcz = cellOf(me.x, me.z); local bcx, bcz = cellOf(bj.x, bj.z)
			if (pcx == bcx and pcz == bcz) or sees(bj.x, bj.z, me.x, me.z, 6) then bj.path = { { me.x, me.z, true } }
			elseif bj.repath <= 0 then bj.path = pathTo(pcx, pcz); bj.repath = .4 end
		elseif bj.state == "search" then
			bj.searchT -= dt; speed = LV.walk * 1.6
			if bj.repath <= 0 then local cx, cz = cellOf(bj.lastSeen.x, bj.lastSeen.z); bj.path = pathTo(cx, cz); bj.repath = 1.5 end
			if bj.searchT <= 0 then bj.state = "wander" end
		else
			if #bj.path == 0 or bj.repath <= 0 then
				local bcx, bcz = cellOf(bj.x, bj.z)
				local nt = tg[1]
				for _, t in ipairs(tg) do if (t.x - bj.x) ^ 2 + (t.z - bj.z) ^ 2 < (nt.x - bj.x) ^ 2 + (nt.z - bj.z) ^ 2 then nt = t end end
				local pcx, pcz = cellOf(nt.x, nt.z)
				local tx = math.floor(bcx + (pcx - bcx) * .5 + (math.random() - .5) * 10 + .5)
				local tz = math.floor(bcz + (pcz - bcz) * .5 + (math.random() - .5) * 10 + .5)
				bj.path = pathTo(tx, tz); bj.repath = 8
			end
		end
		if near > 70 and bj.state == "wander" then placeBJ() end
		local nx = bj.path[1]
		bj.moving = nx ~= nil; bj.speed = speed
		if nx then
			local tx = nx[3] and nx[1] or nx[1] * C + C / 2
			local tz = nx[3] and nx[2] or nx[2] * C + C / 2
			local dx, dz = tx - bj.x, tz - bj.z; local dd = math.sqrt(dx * dx + dz * dz)
			if dd < .25 then table.remove(bj.path, 1)
			else local st = math.min(dd, speed * dt); bj.x += dx / dd * st; bj.z += dz / dd * st; bj.ry = math.atan2(dx, dz) end
		end
	end
	local caught
	local lastSpotted = 0
	local function bjVisual(dt, t)
		local d = math.sqrt((bj.x - P.x) ^ 2 + (bj.z - P.z) ^ 2)
		if mp and not mp.host and mp.bjT then
			local bt = mp.bjT
			local dx, dz = bt.x - bj.x, bt.z - bj.z
			if math.sqrt(dx * dx + dz * dz) > 6 then bj.x, bj.z = bt.x, bt.z else bj.x += dx * math.min(1, dt * 10); bj.z += dz * math.min(1, dt * 10) end
			bj.ry = bt.ry; bj.hunt = bt.hunt; bj.state = bt.state; bj.moving = bt.moving; bj.speed = bt.hunt and LV.chase or LV.walk; bj.spotted = bt.spotted
		end
		if bj.spotted ~= lastSpotted then lastSpotted = bj.spotted; if meAlive() and d < 30 then spottedSnd(); say(({ "He saw you. RUN.", "RUN.", "He knows where you are." })[math.random(1, 3)]) end end
		bj.stepT = (bj.stepT or .55) - dt * (bj.moving and bj.speed / 2.2 or 0); if bj.stepT <= 0 and bj.moving then bj.stepT = .55; stepSnd(d) end
		local a = bj.ry - bj.rot
		while a > math.pi do a -= 6.283 end while a < -math.pi do a += 6.283 end
		bj.rot += a * math.min(1, dt * 8)
		local sw = bj.moving and math.sin(t * 1000 / (bj.hunt and 90 or 170)) or 0
		bjm.arms(bj.hunt and -1.5 + sw * .3 or sw * .5, bj.hunt and -1.5 - sw * .3 or -sw * .5)
		bjm.at(toWorld(V(bj.x, math.abs(sw) * .05, bj.z)), bj.rot)
		if d < 1.05 and mode == "play" then caught() end
		return d
	end

	----------------------------------------------------------------- HUD
	local hudF = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 29 }, gui); j:add(hudF)
	local vig = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 28 }, gui); j:add(vig)
	UI.new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.3, 1), NumberSequenceKeypoint.new(.7, 1), NumberSequenceKeypoint.new(1, 0) }) }, vig)
	local tapesL = W.hudText(hudF, 22, { Position = UDim2.new(0, 16, 0, 64), TextXAlignment = Enum.TextXAlignment.Left })
	local lvNameL = UI.label(hudF, "", 14, { Position = UDim2.new(0, 16, 0, 92), Size = UDim2.fromOffset(400, 20), TextXAlignment = Enum.TextXAlignment.Left, FontFace = UI.B, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = .3, ZIndex = 30 })
	local sigF = UI.new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 64), Size = UDim2.fromOffset(170, 26), BackgroundTransparency = 1, ZIndex = 30 }, hudF)
	UI.label(sigF, "SIGNAL", 15, { Size = UDim2.fromOffset(70, 26), FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = .3, ZIndex = 30 })
	local sigBars = {}
	for i = 1, 5 do local b = UI.new("Frame", { Position = UDim2.fromOffset(74 + (i - 1) * 16, 4), Size = UDim2.fromOffset(11, 18), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 30 }, sigF); UI.stroke(b, Color3.new(1, 1, 1), 1); sigBars[i] = b end
	local function bar(label, y)
		UI.label(hudF, label, 13, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -132, 1, y), Size = UDim2.fromOffset(80, 14), TextXAlignment = Enum.TextXAlignment.Right, FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = .3, ZIndex = 30 })
		local bg = UI.new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, y), Size = UDim2.fromOffset(110, 10), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .4, ZIndex = 30 }, hudF)
		UI.corner(bg, 5)
		local fill = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 31 }, bg); UI.corner(fill, 5)
		return fill
	end
	local stamBar = bar("STAMINA", -40); local battBar = bar("TORCH", -20)
	local sayL = W.hudText(gui, 24, { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, .82, 0), Size = UDim2.new(1, 0, 0, 30), TextTransparency = 1, ZIndex = 33 }); j:add(sayL)
	local sayN = 0
	function say(t) sayN += 1; local my = sayN; sayL.Text = t; sayL.TextTransparency = 0; sayL:FindFirstChildOfClass("UIStroke").Transparency = 0; task.delay(2.6, function() if sayN == my then sayL.TextTransparency = 1; sayL:FindFirstChildOfClass("UIStroke").Transparency = 1 end end) end
	local fx = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 44 }, gui); j:add(fx)
	local plist = UI.label(gui, "", 14, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -16), Size = UDim2.fromOffset(240, 90), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, FontFace = UI.B, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = .3, RichText = true, ZIndex = 33 }); j:add(plist)
	local qcF = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -16), Size = UDim2.fromOffset(560, 36), BackgroundTransparency = 1, Visible = false, ZIndex = 33 }, gui); j:add(qcF)
	UI.list(qcF, Enum.FillDirection.Horizontal, 6)
	local function sendQC(i) if mp and inGame then mp.send("e", { t = "qc", m = i - 1 }); say("You: " .. QC[i]); blip(660, 880, .12, "triangle", .06) end end
	for i, q in ipairs(QC) do
		local b = UI.new("TextButton", { Text = i .. " " .. q, FontFace = UI.B, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .45, Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 34 }, qcF)
		UI.corner(b, 8); UI.pad(b, 0, 10)
		b.Activated:Connect(function() sendQC(i) end)
	end
	local function hud()
		tapesL.Text = exitDoor and "Find the EXIT" or ("Tapes " .. got .. "/" .. LV.tapes)
		stamBar.Size = UDim2.fromScale(P.stam, 1); battBar.Size = UDim2.fromScale(P.batt, 1)
	end
	local card
	local function setCard(c) if card then card:Destroy() end card = c; if c then j:add(c) end end
	local function mouseFree(free) UIS.MouseBehavior = free and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter; UIS.MouseIconEnabled = free end
	j:add(function() mouseFree(true) end)

	----------------------------------------------------------------- flow
	local showMenu, levelDone, wipe
	local lightsJ
	local function startLevel(i, o)
		o = o or {}
		lvI = i; LV = LEVELS[i + 1]; seed = o.seed or math.random(0, 999999); inGame = true; humOff(); humOn()
		for _, t in ipairs(tapes) do t.g:Destroy() end tapes = {}
		if exitDoor then exitDoor.g:Destroy(); exitDoor = nil end
		got = 0; timeT = 0
		if lightsJ then lightsJ:clean() end
		lightsJ = Z.janitor(); j:add(function() lightsJ:clean() end)
		W.lights(lightsJ, { fog = { LV.fog, LV.fogN, LV.fogF }, S = S, hemi = { LV.amb, LV.dark and 0x050505 or 0x554a22, LV.ambI } })
		clearChunks(); lastLightCell = nil
		local sl = o.slot or 0
		P.x = C / 2 + ({ 0, -1.1, 1.1, 0 })[sl % 4 + 1]; P.z = C / 2 + ({ 0, 0, 0, 1.2 })[sl % 4 + 1]
		P.yaw = 0; P.pitch = 0; P.stam = 1; P.batt = 1; P.light = LV.dark
		updateChunks(P.x, P.z)
		buildTapes(o.tapes or spreadTapes(), o.col)
		if o.exit then openExit(o.exit) end
		if not mp or mp.host then placeBJ() else bj.x, bj.z = 1e4, 1e4; mp.bjT = nil end
		bj.spotted = 0; lastSpotted = 0
		if mp then mp.levelStarted(); qcF.Visible = true else qcF.Visible = false end
		lvNameL.Text = LV.name .. ": " .. LV.sub
		bjm.face("creepy"); fx.BackgroundTransparency = 1
		mode = "intro"
		setCard(W.card(gui, ctx, { title = LV.name, text = LV.sub }))
		task.delay(o.quick and .6 or 2.6, function()
			if mode ~= "intro" then return end
			setCard(nil); mode = "play"; hudF.Visible = true
			if not UIS.TouchEnabled then mouseFree(false) end
			say(mp and ("Find " .. LV.tapes .. " tapes together. Stick close.") or ("Find " .. LV.tapes .. " tapes. Don't let Big John see you."))
		end)
		progress.lv = math.max(progress.lv, i); LS.set("bj_back_prog", progress); hud()
	end
	local function collectTape(k, who)
		if collected[k] then return end
		collected[k] = true; got = 0; for _ in pairs(collected) do got += 1 end
		for i, t in ipairs(tapes) do if t.k == k then t.g:Destroy(); table.remove(tapes, i) break end end
		for jj, q in ipairs({ 880, 1320 }) do blip(q, q, .15, "triangle", .1, 0, (jj - 1) * .08) end
		say(got < LV.tapes and ((who and (who .. " found a tape") or "Tape") .. " " .. got .. " of " .. LV.tapes .. ".") or "All tapes found.")
		if got >= LV.tapes and not exitDoor and (not mp or mp.host) then openExit(); if mp then mp.sendState() end
		elseif got >= 2 and bj.state == "wander" and (not mp or mp.host) then bj.state = "search"; bj.searchT = 6; bj.lastSeen = { x = P.x, z = P.z }; bj.repath = 0 end
	end
	local scareT = 0
	local specI = 1
	function caught()
		mode = "caught"; scareT = 0; deaths += 1; bjm.face("scream"); mouseFree(true); humOff()
		W.rumble(1, .6); blip(900, 110, 1.2, "sawtooth", .35); blip(1350, 180, 1.1, "square", .2); thud(2, 0, 3000); blip(60, 40, 1, "sine", .6)
		hudF.Visible = false
		task.spawn(function()
			for _, st in ipairs({ { .1, Color3.new(1, 1, 1), .1 }, { .13, W.hex(0xc8102e), .3 }, { .25, Color3.new(0, 0, 0), 1 }, { .2, W.hex(0x330000), .5 } }) do fx.BackgroundColor3 = st[2]; fx.BackgroundTransparency = st[3]; task.wait(st[1]) end
			fx.BackgroundTransparency = 1
		end)
		if mp then
			mp.send("e", { t = "caught" })
			if mp.host then task.delay(1.7, function() if mp then mp.checkWipe() end end) end
			task.delay(1.6, function() if mode ~= "caught" then return end bjm.face("creepy"); humOn(); mode = "spec"; say("You're out. Watching the others…") end)
			return
		end
		task.delay(1.5, function()
			if mode ~= "caught" then return end
			mode = "dead"
			setCard(W.card(gui, ctx, { title = "CAUGHT", h2 = true, text = ({ "Big John found you.", "He was right behind you.", "Nobody leaves the Backrooms. Except you, next time.", "Big John says: you were too loud." })[math.random(1, 4)],
				buttons = { { "Try again", function() startLevel(lvI) end, go = true }, { "Menu", function() showMenu() end } } }))
		end)
	end
	function levelDone(final)
		if mp and not final then
			if mode == "play" then mode = "exiting"; say("Out you go…"); if mp.host then mp.nextLevel() else mp.send("e", { t = "exit" }) end end
			return
		end
		inGame = false; mode = "won"; mouseFree(true); hudF.Visible = false; humOff()
		for i, f in ipairs({ 523, 659, 784, 1047 }) do blip(f, f, .5, "triangle", .1, 0, (i - 1) * .15) end
		local h, txt, nb, n
		if lvI < #LEVELS - 1 then h = "You got out…"; txt = "…into " .. LEVELS[lvI + 2].name .. ": " .. LEVELS[lvI + 2].sub .. "."; nb = "Keep going"; n = lvI + 1; progress.lv = math.max(progress.lv, lvI + 1)
		else h = "You escaped!"; txt = "You got out of the Backrooms. Big John is still in there. Probably. Falls: " .. deaths .. "."; nb = "Play again"; n = 0; progress.done = true end
		LS.set("bj_back_prog", progress)
		setCard(W.card(gui, ctx, { title = h, h2 = true, text = txt, buttons = { { nb, function() if mp then if mp.host then mp.startGame(n) else say("Waiting for the host…") end else startLevel(n) end end, go = true }, { "Menu", function() showMenu() end } } }))
	end
	function wipe()
		mode = "dead"; inGame = false
		setCard(W.card(gui, ctx, { title = "EVERYONE CAUGHT", h2 = true, text = "Big John got the whole group. The host restarts the level in a moment.", buttons = { { "Menu", function() showMenu() end } } }))
	end
	local function pause()
		if mode ~= "play" then return end
		mode = "paused"; mouseFree(true); if hum then hum.g.gain:set(0); hum.ng.gain:set(0); hum.cg.gain:set(0) end
		setCard(W.card(gui, ctx, { title = "PAUSED", h2 = true, buttons = { { "Resume", function() setCard(nil); mode = "play"; if not UIS.TouchEnabled then mouseFree(false) end end, go = true }, { "Menu", function() showMenu() end } } }))
	end

	----------------------------------------------------------------- with friends (rooms through the Roblox server)
	local Room = BJ:WaitForChild("Remotes"):WaitForChild("Room")
	local myId = Players.LocalPlayer.UserId
	local function makePeer(id, name, m)
		local a = type(m.a) == "table" and m.a or {}
		local look = Look.sanitize({ c = a[1], h = a[2], s = a[3] })
		local pj = W.puppet(F, look, .65)
		local tag = Instance.new("BillboardGui"); tag.Size = UDim2.fromOffset(150, 26); tag.StudsOffsetWorldSpace = V(0, 2.5, 0); tag.AlwaysOnTop = true; tag.MaxDistance = 80; tag.Adornee = pj.model.Head; tag.Parent = pj.model
		local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundColor3 = Color3.new(0, 0, 0); tl.BackgroundTransparency = .4; tl.TextColor3 = Color3.new(1, 1, 1); tl.TextScaled = true; tl.FontFace = UI.B; tl.Text = name; tl.Parent = tag
		local lamp = Instance.new("PointLight"); lamp.Color = W.hex(0xfff6e0); lamp.Range = 7 * S; lamp.Brightness = 0; lamp.Parent = pj.model.Head
		return { id = id, name = name, j = pj, tag = tl, lamp = lamp, x = m.x or 0, z = m.z or 0, tx = m.x or 0, tz = m.z or 0, yaw = 0, tYaw = 0, noise = 0, light = false, alive = true, inGame = false, seen = os.clock(), lv = -1, walk = 0, bubbleT = 0 }
	end
	local function createMP()
		local M = { peers = {}, host = false, roster = {}, bjT = nil, last = 0, lastH = 0, started = false, dead = {}, code = "----", conns = {} }
		function M.send(kind, obj) Room:FireServer({ t = "pub", k = kind, m = obj }) end
		function M.sendState()
			if not M.host or not inGame then return end
			local col = {}; for k in pairs(collected) do table.insert(col, k) end
			local dead = {}; for k in pairs(M.dead) do table.insert(dead, k) end
			M.send("h", { lv = lvI, seed = seed, tapes = tapeCells, col = col, exit = exitDoor and { exitDoor.cx, exitDoor.cz } or nil, bj = { bj.x, bj.z, bj.ry, bj.hunt and 1 or 0, bj.state, bj.moving and 1 or 0, bj.spotted }, dead = dead })
		end
		function M.ids() local out = {} for _, r in ipairs(M.roster) do table.insert(out, r.id) end return out end
		function M.recalcHost()
			local h = M.roster[1] and M.roster[1].id
			local was = M.host; M.host = h == myId; M.hostId = h
			if M.host and not was and inGame then bj.path = {}; bj.repath = 0; if bj.state == "chase" then bj.state = "search" end if bj.x > 9000 then placeBJ() end say("You are now the host.") end
		end
		function M.startGame(lv)
			if not M.host then return end
			M.dead = {}
			local s0 = math.random(0, 999999)
			seed = s0; LV = LEVELS[lv + 1]
			local kx, kz = P.x, P.z; P.x, P.z = C / 2, C / 2
			local cells = spreadTapes(); P.x, P.z = kx, kz
			local m = { t = "start", lv = lv, seed = s0, tapes = cells, ids = M.ids() }
			M.send("e", m); M.begin(m)
		end
		function M.begin(m)
			M.started = true; M.dead = {}
			local slot = math.max(0, (table.find(m.ids or {}, myId) or 1) - 1)
			startLevel(m.lv, { seed = m.seed, tapes = m.tapes, slot = slot, col = m.col, exit = m.exit, quick = m.quick })
		end
		function M.levelStarted() for _, p in pairs(M.peers) do p.alive = true end end
		function M.grab(k)
			if M.grabbed == k then return end
			M.grabbed = k
			if M.host then collectTape(k, nil); M.send("e", { t = "got", k = k, n = Players.LocalPlayer.DisplayName }); M.sendState() else M.send("e", { t = "grab", k = k }) end
			task.delay(.8, function() if M.grabbed == k then M.grabbed = nil end end)
		end
		function M.leave()
			Room:FireServer({ t = "leave" })
			for _, c in ipairs(M.conns) do c:Disconnect() end
			for _, p in pairs(M.peers) do p.j.destroy() end
			M.peers = {}; mp = nil; plist.Text = ""; qcF.Visible = false
		end
		function M.onP(from, name, m)
			local p = M.peers[from]
			if not p then local n = 0 for _ in pairs(M.peers) do n += 1 end if n >= 3 then return end p = makePeer(from, name, m); M.peers[from] = p; if M.started or inGame then say(name .. " joined.") end end
			p.seen = os.clock(); p.tx = tonumber(m.x) or p.tx; p.tz = tonumber(m.z) or p.tz; p.tYaw = tonumber(m.yaw) or 0; p.noise = tonumber(m.nz) or 0; p.light = m.li == 1; p.alive = m.al == 1; p.inGame = m.ig == 1; p.lv = m.lv
		end
		function M.onH(from, m)
			if from ~= M.hostId then return end
			if not inGame or m.lv ~= lvI or m.seed ~= seed then
				if M.started or not inGame then M.begin({ lv = m.lv, seed = m.seed, tapes = m.tapes, ids = M.ids(), col = m.col, exit = m.exit, quick = true }) end
				return
			end
			for _, k in ipairs(m.col or {}) do if not collected[k] then collectTape(k, nil) end end
			if m.exit and not exitDoor then openExit(m.exit) end
			local b = m.bj
			M.bjT = { x = b[1], z = b[2], ry = b[3], hunt = b[4] == 1, state = b[5], moving = b[6] == 1, spotted = b[7] }
			M.dead = {}; for _, k in ipairs(m.dead or {}) do M.dead[k] = true end
		end
		function M.onE(from, name, m)
			local p = M.peers[from]
			local who = p and p.name or name or "Someone"
			if m.t == "start" then M.begin(m)
			elseif m.t == "grab" and M.host and inGame then if not collected[m.k] then collectTape(m.k, who); M.send("e", { t = "got", k = m.k, n = who }); M.sendState() end
			elseif m.t == "got" and not M.host then collectTape(m.k, m.n ~= Players.LocalPlayer.DisplayName and m.n or nil)
			elseif m.t == "caught" then M.dead[from] = true; if p then p.alive = false end say("Big John got " .. who .. "."); thud(.8, 0, 300); if M.host then M.checkWipe() end
			elseif m.t == "exit" and M.host then M.nextLevel()
			elseif m.t == "qc" then local i = math.clamp(math.floor(tonumber(m.m) or 0), 0, 3) + 1; say(who .. ": " .. QC[i]); if p then p.tag.Text = p.name .. ": " .. QC[i]; p.bubbleT = 3; blip(660, 880, .12, "triangle", .08) end
			elseif m.t == "win" then levelDone(true)
			elseif m.t == "wipe" then wipe() end
		end
		function M.nextLevel() if lvI >= #LEVELS - 1 then M.send("e", { t = "win" }); levelDone(true) else M.startGame(lvI + 1) end end
		function M.checkWipe()
			local alive = meAlive() and 1 or 0
			for _, q in pairs(M.peers) do if q.alive and q.inGame then alive += 1 end end
			if alive == 0 and inGame then M.send("e", { t = "wipe" }); wipe(); task.delay(4.5, function() if mp and mp.host then mp.startGame(lvI) end end) end
		end
		function M.tick(dt, t)
			local now = os.clock()
			if now - M.last > .1 then
				M.last = now
				local lk = W.myLook()
				M.send("p", { a = { lk.c, lk.h, lk.s }, x = math.floor(P.x * 100) / 100, z = math.floor(P.z * 100) / 100, yaw = math.floor(P.yaw * 100) / 100, nz = meAlive() and P.noise or 0, li = P.light and 1 or 0, al = meAlive() and 1 or 0, ig = inGame and 1 or 0, lv = lvI })
			end
			if M.host and now - M.lastH > .1 then M.lastH = now; M.sendState() end
			local lines = { "• " .. Players.LocalPlayer.DisplayName .. " (you)" .. (M.host and " · host" or "") }
			for id, p in pairs(M.peers) do
				if now - p.seen > 6 then p.j.destroy(); M.peers[id] = nil; say(p.name .. " left."); if M.host then M.checkWipe() end
				else
					local ox, oz = p.x, p.z
					p.x += (p.tx - p.x) * math.min(1, dt * 10); p.z += (p.tz - p.z) * math.min(1, dt * 10)
					local a = p.tYaw - p.yaw
					while a > math.pi do a -= 6.283 end while a < -math.pi do a += 6.283 end
					p.yaw += a * math.min(1, dt * 10)
					local sp = math.sqrt((p.x - ox) ^ 2 + (p.z - oz) ^ 2) / math.max(dt, 1e-3)
					p.walk += sp * dt * 2.2
					local sw = sp > .5 and math.sin(p.walk) * .7 or 0
					p.j.at(toWorld(V(p.x, 0, p.z)), p.yaw + math.pi); p.j.arms(sw, -sw)
					p.j.show(p.alive and p.inGame and p.lv == lvI)
					p.lamp.Brightness = p.light and 2 or 0
					if p.bubbleT > 0 then p.bubbleT -= dt; if p.bubbleT <= 0 then p.tag.Text = p.name end end
					table.insert(lines, (p.alive and "• " or "x ") .. p.name .. (id == M.hostId and " · host" or ""))
				end
			end
			plist.Text = table.concat(lines, "\n")
		end
		table.insert(M.conns, Room.OnClientEvent:Connect(function(from, name, kind, m)
			if type(m) ~= "table" then return end
			if kind == "sys" then
				if m.t == "joined" then M.code = m.code; M.lobby()
				elseif m.t == "joinFail" then say(m.why or "Couldn't join."); M.leave(); showMenu()
				elseif m.t == "roster" then M.roster = m.list or {}; M.recalcHost(); if M.lobbyRefresh then M.lobbyRefresh() end end
			elseif kind == "p" then M.onP(from, name, m)
			elseif kind == "h" then M.onH(from, m)
			elseif kind == "e" then M.onE(from, name, m) end
		end))
		function M.lobby()
			if M.started then return end
			local c, parts = W.card(gui, ctx, { title = "ROOM " .. M.code, h2 = true, text = "Tell your friends this code. They join from With friends → Join room.",
				buttons = { { "Start", function() if M.host then M.startGame(0) end end, go = true }, { "Leave", function() M.leave(); showMenu() end } } })
			setCard(c)
			local listL = UI.label(parts.text.Parent, "", 16, { LayoutOrder = 3, Size = UDim2.new(0, 400, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, FontFace = UI.B, TextColor3 = Color3.new(1, 1, 1), ZIndex = 42 })
			function M.lobbyRefresh()
				local names = {}
				for i, r in ipairs(M.roster) do table.insert(names, r.name .. (i == 1 and " (host)" or "")) end
				listL.Text = table.concat(names, "\n") .. "\n" .. #M.roster .. "/4 players" .. (M.host and "" or "\nWaiting for the host to start…")
			end
			M.lobbyRefresh()
		end
		return M
	end
	local function openRoom(how, code)
		if mp then mp.leave() end
		mp = createMP()
		setCard(W.card(gui, ctx, { title = "Connecting…", h2 = true }))
		if how == "quick" then Room:FireServer({ t = "quick", game = "bk" })
		elseif how == "create" then Room:FireServer({ t = "create", game = "bk", public = false })
		else Room:FireServer({ t = "join", game = "bk", code = code }) end
	end
	local function friendsMenu()
		local c, parts = W.card(gui, ctx, { title = "WITH FRIENDS", h2 = true, text = "Up to 4 players. Big John hunts whoever is loudest. If he gets you, you watch the others until the next level.",
			buttons = { { "Quick play", function() openRoom("quick") end, go = true }, { "Create room", function() openRoom("create") end, go = true }, { "Back", function() showMenu() end, newRow = true } },
			small = "Playing as " .. Players.LocalPlayer.DisplayName })
		setCard(c)
		local row = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, LayoutOrder = 50, ZIndex = 42 }, parts.text.Parent)
		UI.list(row, Enum.FillDirection.Horizontal, 8)
		local box = UI.new("TextBox", { PlaceholderText = "CODE", Text = "", FontFace = UI.H, TextSize = 20, TextColor3 = UI.INK, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(120, 40), ClearTextOnFocus = false, ZIndex = 43 }, row)
		UI.corner(box, 10)
		box:GetPropertyChangedSignal("Text"):Connect(function() local t = box.Text:upper():gsub("[^A-Z]", ""):sub(1, 4); if t ~= box.Text then box.Text = t end end)
		local jb = UI.new("TextButton", { Text = "Join room", FontFace = UI.H, TextSize = 16, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .5, Size = UDim2.fromOffset(120, 40), ZIndex = 43 }, row)
		UI.corner(jb, 12); UI.stroke(jb, Color3.new(1, 1, 1), 2).Transparency = .5
		jb.Activated:Connect(function() if #box.Text == 4 then openRoom("join", box.Text) else say("Room codes are 4 letters.") end end)
	end
	function showMenu()
		mode = "menu"; inGame = false; hudF.Visible = false; mouseFree(true); humOff()
		if mp then mp.leave() end
		if lightsJ then lightsJ:clean() end
		lightsJ = Z.janitor()
		LV = LEVELS[1]; seed = 7
		W.lights(lightsJ, { fog = { LV.fog, LV.fogN, LV.fogF }, S = S, hemi = { LV.amb, 0x554a22, LV.ambI } })
		clearChunks(); lastLightCell = nil; updateChunks(C / 2, C / 2)
		for _, t in ipairs(tapes) do t.g:Destroy() end tapes = {}
		if exitDoor then exitDoor.g:Destroy(); exitDoor = nil end
		bj.x, bj.z = C / 2 + 9, C / 2 - 1; bj.ry = -math.pi / 2; bj.rot = bj.ry; bj.moving = false; bj.hunt = false
		bjm.face("creepy"); bjm.at(toWorld(V(bj.x, 0, bj.z)), bj.rot)
		local buttons = { { "Enter alone", function() startLevel(0) end, go = true } }
		if progress.lv > 0 then table.insert(buttons, { "Continue: " .. LEVELS[progress.lv + 1].name, function() startLevel(progress.lv) end, go = true }) end
		table.insert(buttons, { "With friends · online", function() friendsMenu() end, go = true })
		table.insert(buttons, { "Big John home", function() ctx.back() end, newRow = true })
		setCard(W.card(gui, ctx, { title = "THE BACKROOMS", text = "You've noclipped out of reality into endless yellow rooms. The lights buzz. The carpet is damp. And Big John is in here with you.",
			buttons = buttons, small = "Find the tapes; the signal bars fill up when you're close. Sprinting is loud. If he sees you, break his line of sight. Contains jump scares." .. (progress.done and "\nYou have escaped before. Can you do it again?" or "") }))
	end

	----------------------------------------------------------------- input
	local function toggleLight() if P.batt <= 0 and not P.light then say("The torch is dead.") return end P.light = not P.light; blip(2200, 2000, .03, "square", .05) end
	W.keys(j, function(k)
		if mode == "play" then
			if k == "f" or k == "e" then toggleLight() end
			if k == "escape" or k == "p" then pause() end
			if mp then for i = 1, 4 do if k == tostring(i) or k == ({ "one", "two", "three", "four" })[i] then sendQC(i) end end end
		end
	end)
	W.touchPad(j, gui, { { "RUN", "shift" }, { "TORCH", "_torch", function(on) if on and mode == "play" then toggleLight() end end } })
	local lookTouch
	j:add(UIS.TouchStarted:Connect(function(io, gp) if not gp and io.Position.X > workspace.CurrentCamera.ViewportSize.X * .4 then lookTouch = io end end))
	j:add(UIS.TouchEnded:Connect(function(io) if io == lookTouch then lookTouch = nil end end))
	j:add(UIS.TouchMoved:Connect(function(io) if io == lookTouch and mode == "play" then P.yaw -= io.Delta.X * .006; P.pitch = math.clamp(P.pitch - io.Delta.Y * .006, -1.3, 1.3) end end))

	----------------------------------------------------------------- loop
	local real = W.body(j); real.setHidden(true)
	local menuA, t = 0, 0
	W.loop(j, function(dt)
		dt = math.min(.05, dt); t += dt
		real.set(O + V(0, -200, 0), 0)
		if mode == "play" then
			timeT += dt
			local f = (W.held("w") or W.held("arrowup")) and 1 or (W.held("s") or W.held("arrowdown")) and -1 or 0
			local r = (W.held("d") and 1 or 0) - (W.held("a") and 1 or 0)
			if W.held("arrowleft") then P.yaw += 2.2 * dt end
			if W.held("arrowright") then P.yaw -= 2.2 * dt end
			local sf, sr = W.stick(); if sf ~= 0 or sr ~= 0 then f, r = sf, sr end
			local rx, ry = W.rstick(); P.yaw -= rx * 2.6 * dt; P.pitch = math.clamp(P.pitch + ry * 2 * dt, -1.3, 1.3)
			if UIS.MouseBehavior == Enum.MouseBehavior.LockCenter then local md = UIS:GetMouseDelta(); P.yaw -= md.X * .0022; P.pitch = math.clamp(P.pitch - md.Y * .0022, -1.3, 1.3) end
			local run = W.held("shift") and P.stam > .02 and (f ~= 0 or r ~= 0)
			local sp = run and 6.3 or 3.4
			local l = math.min(1, math.sqrt(f * f + r * r)); local n = math.sqrt(f * f + r * r); if n == 0 then n = 1 end
			local sx, cz = math.sin(P.yaw), math.cos(P.yaw)
			local mx, mz = (-f * sx + r * cz) / n * l, (-f * cz - r * sx) / n * l
			P.x += mx * sp * dt; P.z += mz * sp * dt; collide(P); collide(P)
			P.stam = math.clamp(P.stam + (run and -dt / 4.5 or dt / 7), 0, 1)
			P.noise = run and 20 or l > .1 and 7 or 2.5
			if l > .1 then local was = math.sin(P.bob); P.bob += dt * sp * 2.2; if was < 0 and math.sin(P.bob) >= 0 then thud(run and .25 or .12, 0, 400) end end
			ambT -= dt; if ambT <= 0 then ambT = 6 + math.random() * 10; ambient() end
			if hum then local bd = math.sqrt((bj.x - P.x) ^ 2 + (bj.z - P.z) ^ 2); local now = Snd.now(); hum.g.gain:setTargetAtTime(LV.dark and .004 or .012, now, .3); hum.ng.gain:setTargetAtTime(math.min(.5, 3 / math.max(1, bd)), now, .3); hum.cg.gain:setTargetAtTime(bj.hunt and .09 or bj.state == "search" and .03 or 0, now, .4) end
			if P.light then P.batt = math.max(0, P.batt - dt / (LV.dark and 140 or 90)); if P.batt <= 0 then P.light = false; say("The torch is dead.") end end
			torch.Brightness = P.light and 3 * ((P.batt < .15 and math.random() < .2) and .2 or 1) or 0
			updateChunks(P.x, P.z); updateLights(P.x, P.z, t)
			for i = #tapes, 1, -1 do
				local tp = tapes[i]
				tp.ry += dt
				tp.g:PivotTo(CFrame.new(toWorld(V(tp.x, .06 + math.sin(t * 3 + i) * .02, tp.z))) * CFrame.Angles(0, tp.ry, 0))
				if math.sqrt((tp.x - P.x) ^ 2 + (tp.z - P.z) ^ 2) < .9 then if mp then mp.grab(tp.k) else collectTape(tp.k) end end
			end
			if exitDoor and math.sqrt((exitDoor.x - P.x) ^ 2 + (exitDoor.z - P.z) ^ 2) < 1 then levelDone() end
			-- signal bars: fuller the closer you are to a tape (or the exit)
			local gd = 1e9
			if exitDoor then gd = math.sqrt((exitDoor.x - P.x) ^ 2 + (exitDoor.z - P.z) ^ 2) else for _, tp in ipairs(tapes) do gd = math.min(gd, math.sqrt((tp.x - P.x) ^ 2 + (tp.z - P.z) ^ 2)) end end
			local full = math.max(1, 5 - math.floor(gd / 12))
			radarT -= dt; if gd < 1e9 and radarT <= 0 then radarT = math.max(.12, math.min(2.2, gd / 14)); radarSnd(gd < 40 and 1 or .4, 0, exitDoor and 1.3 or 1) end
			for i, b in ipairs(sigBars) do b.BackgroundTransparency = i <= full and 0 or 1 end
			local d = math.sqrt((bj.x - P.x) ^ 2 + (bj.z - P.z) ^ 2)
			vig.BackgroundTransparency = 1 - (bj.hunt and .9 or math.max(0, .6 - d / 40))
			hud()
			local bob = l > .1 and math.sin(P.bob) * (run and .07 or .035) or 0
			cam.CFrame = CFrame.new(toWorld(V(P.x, 1.6 + bob, P.z))) * CFrame.fromEulerAnglesYXZ(P.pitch, P.yaw, bj.hunt and math.sin(t * 9) * .01 or 0)
			torchPart.CFrame = cam.CFrame * CFrame.new(.15 * S, -.12 * S, 0)
		elseif mode == "caught" then
			scareT += dt
			local to = math.atan2(bj.x - P.x, bj.z - P.z) + math.pi
			P.yaw += (to - P.yaw) * math.min(1, dt * 12); P.pitch += (.05 - P.pitch) * math.min(1, dt * 10)
			local dd = math.max(.75, 1.4 - scareT * 3)
			bj.x, bj.z = P.x - math.sin(P.yaw) * dd, P.z - math.cos(P.yaw) * dd
			bjm.at(toWorld(V(bj.x, -1.45 + math.sin(scareT * 40) * .03, bj.z)), P.yaw)
			bjm.arms(-1.9 + math.sin(scareT * 25) * .2, -1.9 + math.sin(scareT * 25 + 1) * .2)
			cam.CFrame = CFrame.new(toWorld(V(P.x + (math.random() - .5) * .08, 1.6 + (math.random() - .5) * .08, P.z))) * CFrame.fromEulerAnglesYXZ(P.pitch, P.yaw, (math.random() - .5) * .1)
			torch.Brightness = 4; torchPart.CFrame = cam.CFrame
		elseif mode == "spec" or mode == "exiting" then
			-- watch someone who's still in
			local list = {}
			if mp then for _, p in pairs(mp.peers) do if p.alive and p.inGame then table.insert(list, p) end end end
			local p = list[(specI - 1) % math.max(1, #list) + 1]
			local px, pz = p and p.x or P.x, p and p.z or P.z
			updateChunks(px, pz); updateLights(px, pz, t)
			local a = t * .3
			cam.CFrame = CFrame.lookAt(toWorld(V(px + math.sin(a) * 2.5, 2.2, pz + math.cos(a) * 2.5)), toWorld(V(px, 1.2, pz)))
		elseif mode == "menu" then
			menuA += dt * .08
			local cx, cz = C / 2 + math.sin(menuA) * 3, C / 2 + math.cos(menuA) * 3
			cam.CFrame = CFrame.new(toWorld(V(cx, 1.6, cz))) * CFrame.Angles(0, menuA + math.pi * .5, 0)
			updateLights(cx, cz, t)
		end
		if inGame then
			if not mp or mp.host then if mode == "play" or (mp and mode ~= "menu") then bjAI(dt) end end
			if mode ~= "caught" then bjVisual(dt, t) end
			if mp then mp.tick(dt, t) end
		end
	end, .05)
	j:add(function() if mp then mp.leave() end end)
	j:add(UIS.InputBegan:Connect(function(io) if mode == "spec" and io.UserInputType == Enum.UserInputType.MouseButton1 then specI += 1 end end))
	showMenu()
	return { stop = function() j:clean() end, debug = { startLevel = startLevel, P = P, bj = bj, state = function() return { mode = mode, got = got, lv = lvI, bjState = bj.state, bjx = bj.x, bjz = bj.z, chunks = (function() local n = 0 for _ in pairs(chunks) do n += 1 end return n end)() } end } }
end
