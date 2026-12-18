-- John Ragdoll Engine: a port of the website's ragdoll/rag.js. Same island, tower, slide, ramp, trampolines, launch pads,
-- spinner arena, wrecking ball and crates; the same walking physics (spheres against turned boxes, gravity 34) and the same
-- Verlet ragdoll with "Euphoria" muscles (balance steps, bracing, windmilling, squirming). Every John is drawn from the
-- 12 ragdoll points like the website, by placing his six body parts. Online uses a small Roblox relay instead of MQTT.
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local Players = game:GetService("Players")
local Z = require(BJ:WaitForChild("Zone"))
local W = require(BJ:WaitForChild("Web3D"))
local Snd = require(BJ:WaitForChild("Snd"))
local tone, noise = Snd.tone, Snd.noise
local Look = require(BJ:WaitForChild("JohnLook"))
local HttpService = game:GetService("HttpService")

local V = Vector3.new
local REST = { V(0, 2.38, 0), V(0, 1.78, 0), V(0, 1.05, 0), V(-.55, 1.78, 0), V(.55, 1.78, 0), V(-.55, .72, 0), V(.55, .72, 0), V(-.22, 1.03, 0), V(.22, 1.03, 0), V(-.22, .06, 0), V(.22, .06, 0), V(0, 1.4, .26) }
local RAD = { .38, .3, .3, .18, .18, .14, .14, .18, .18, .15, .15, .2 }
local STICKS = {}
do
	local torso = { 1, 2, 3, 4, 7, 8, 11 }
	for i = 1, #torso do for k = i + 1, #torso do table.insert(STICKS, { torso[i], torso[k], 1 }) end end
	for _, t in ipairs({ 1, 3, 4, 11 }) do table.insert(STICKS, { 0, t, 1 }) end
	for _, s in ipairs({ { 3, 5, 1 }, { 4, 6, 1 }, { 7, 9, 1 }, { 8, 10, 1 }, { 5, 11, -.45 }, { 6, 11, -.45 }, { 9, 2, -.55 }, { 10, 2, -.55 }, { 9, 10, -.25 }, { 5, 7, -.3 }, { 6, 8, -.3 } }) do table.insert(STICKS, s) end
	for _, s in ipairs(STICKS) do s[1] += 1; s[2] += 1; s[4] = (REST[s[1]] - REST[s[2]]).Magnitude end -- Lua arrays start at 1
end
local ARM, LEG = 1.06, .97
local G = 34
local STEP, FEET, TOP, CR = 1 / 120, .45, 2.3, .45

-- a John drawn from 12 points: his six skeleton parts are anchored and placed like the website's bones
local BONES = { -- rig part -> website bone (the rig is turned round, so its right arm is the website's left)
	Torso = { "torso", V(0, 1.05, 0) }, Head = { "head", V(0, 2.02, 0) },
	["Right Arm"] = { "armL", V(-.55, 1.78, 0) }, ["Left Arm"] = { "armR", V(.55, 1.78, 0) },
	["Right Leg"] = { "legL", V(-.22, 1.03, 0) }, ["Left Leg"] = { "legR", V(.22, 1.03, 0) },
}
local function bonePuppet(parent, look, name, S)
	local m = BJ:FindFirstChild("JohnRig"):Clone(); m.Name = "RagJohn"
	Look.apply(m, look)
	local hrp = m:FindFirstChild("HumanoidRootPart")
	local parts = {}
	for n in pairs(BONES) do parts[n] = m:FindFirstChild(n) end
	local rest = {}
	for n, p in pairs(parts) do rest[n] = CFrame.new(0, W.HIP, 0) * hrp.CFrame:ToObjectSpace(p.CFrame) end
	for _, x in ipairs(m:GetDescendants()) do
		if x:IsA("Script") or x:IsA("LocalScript") or x:IsA("Humanoid") or x:IsA("Motor6D") then x:Destroy()
		elseif x:IsA("BasePart") then x.CanCollide = false; x.CanQuery = false; x.CanTouch = false; x.Anchored = false; x.Massless = true end
	end
	hrp:Destroy()
	for _, p in pairs(parts) do p.Anchored = true end
	local turn = CFrame.Angles(0, math.pi, 0)
	local off = {}
	for n, b in pairs(BONES) do off[n] = CFrame.new(-b[2] * W.K) * turn * rest[n] end
	local tag
	if name then
		tag = Instance.new("BillboardGui"); tag.Size = UDim2.fromOffset(160, 30); tag.StudsOffsetWorldSpace = Vector3.new(0, 3, 0); tag.AlwaysOnTop = true; tag.MaxDistance = 120
		local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundColor3 = Color3.new(0, 0, 0); l.BackgroundTransparency = .45; l.TextColor3 = Color3.new(1, 1, 1); l.Text = name; l.TextScaled = true
		l.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold); l.Parent = tag
		Instance.new("UICorner", l).CornerRadius = UDim.new(0, 14)
		tag.Adornee = parts.Head; tag.Parent = m
	end
	m.Parent = parent
	local D = { model = m }
	-- P: the 12 points in website units, toWorld: website position -> studs
	function D.draw(P, toWorld)
		local right = (P[5] - P[4]); right = right.Magnitude > 1e-6 and right.Unit or V(1, 0, 0)
		local function place(n, o, up)
			up = up.Magnitude > 1e-6 and up.Unit or V(0, 1, 0)
			local nn = right - up * right:Dot(up)
			if nn.Magnitude < 1e-3 then nn = V(1, 0, 0) end
			nn = nn.Unit
			parts[n].CFrame = CFrame.fromMatrix(toWorld(o), nn, up) * off[n]
		end
		place("Torso", P[3], P[2] - P[3])
		local nk = P[1] - P[2]; local neck = P[2] + (nk.Magnitude > 0 and nk.Unit or V(0, 1, 0)) * .24
		place("Head", neck, P[1] - P[2])
		place("Right Arm", P[4], P[4] - P[6]); place("Left Arm", P[5], P[5] - P[7])
		place("Right Leg", P[8], P[8] - P[10]); place("Left Leg", P[9], P[9] - P[11])
	end
	function D.destroy() m:Destroy() end
	return D
end

return function(gui, ctx)
	local UI, LS = ctx.UI, ctx.LS
	local j = Z.janitor()
	ctx.lock(true)
	local S = W.K
	local O = Vector3.new(0, 1400, 9000)
	local F = Instance.new("Folder"); F.Name = "Ragdoll"; F.Parent = workspace; j:add(F)
	local B = W.builder(F, O, S)
	local function toWorld(p) return O + p * S end
	W.lights(j, { sky = "rag", fog = { 0xa8d8ff, 70, 170 }, S = S, hemi = { 0xffffff, 0x6b8f5a, 1.15 }, sun = { 0xffffff, 1.5, V(40, 80, 25) } })
	local C = W.camera(j, 62)
	local rng = Random.new(77)

	------------------------------------------------------------------ world: boxes that can be turned
	local cols = {}
	local function syncCol(c)
		local cf = c.m.CFrame
		c.c = (cf.Position - O) / S
		c.ax = { cf.RightVector, cf.UpVector, -cf.LookVector }
	end
	local function solid(x, y, z, w, h, d, o)
		o = o or {}
		local m = B.box(x, y, z, w, h, d, o.col or 0x8c8c96, o.props)
		m.CFrame = CFrame.new(B.pos(x, y, z)) * CFrame.fromEulerAnglesXYZ(o.rx or 0, o.ry or 0, o.rz or 0)
		if o.stud ~= false and not o.props then B.tex(m, "rag_stud", Enum.NormalId:GetEnumItems(), nil, { Color3 = m.Color }); for _, t in ipairs(m:GetChildren()) do if t:IsA("Texture") then t.StudsPerTileU = 2 * S; t.StudsPerTileV = 2 * S end end end
		local c = { m = m, br = math.sqrt(w * w + h * h + d * d) / 2, h = V(w / 2, h / 2, d / 2), type = o.type or "solid", dir = o.dir }
		syncCol(c); table.insert(cols, c)
		return c
	end
	local function sphereBox(p, r, c)
		if (p - c.c).Magnitude > c.br + r then return nil end
		local d = p - c.c
		local lx, ly, lz = d:Dot(c.ax[1]), d:Dot(c.ax[2]), d:Dot(c.ax[3])
		local h = c.h
		local cx, cy, cz = math.clamp(lx, -h.X, h.X), math.clamp(ly, -h.Y, h.Y), math.clamp(lz, -h.Z, h.Z)
		if cx == lx and cy == ly and cz == lz then
			local px, py, pz = h.X - math.abs(lx), h.Y - math.abs(ly), h.Z - math.abs(lz)
			local n
			if py <= px and py <= pz then n = c.ax[2] * (ly < 0 and -1 or 1) elseif px <= pz then n = c.ax[1] * (lx < 0 and -1 or 1) else n = c.ax[3] * (lz < 0 and -1 or 1) end
			return p + n * (math.min(px, py, pz) + r), n
		end
		local cp = c.c + c.ax[1] * cx + c.ax[2] * cy + c.ax[3] * cz
		local l = p - cp; local dist = l.Magnitude
		if dist >= r or dist < 1e-6 then return nil end
		local n = l / dist
		return p + n * (r - dist), n
	end
	-- island
	local ground = solid(0, -1, 0, 120, 2, 120, { props = { Color = Color3.new(1, 1, 1) } }); B.tex(ground.m, "rag_grass", { Enum.NormalId.Top }, { 30, 30 })
	for _, q in ipairs({ { 0, 60.5, 121, 1 }, { 0, -60.5, 121, 1 }, { 60.5, 0, 1, 121 }, { -60.5, 0, 1, 121 } }) do B.box(q[1], -8.8, q[2], q[3], 14, q[4], 0x8a6a48) end
	solid(0, .1, 0, 14, .2, 14, { col = 0xd8d0c0 })
	local TX, TZ, TH = -28, -22, 12
	for i = 0, 15 do solid(TX, i * .75 + .375, TZ + .55 + (15 - i) * 1.1, 4, .75, 1.12, { col = 0xf5c518 }) end
	solid(TX, TH - .25, TZ - 4.5, 10, .5, 8, { col = 0x2f6fd6 })
	for _, q in ipairs({ { TX - 4.5, TZ - 1 }, { TX + 4.5, TZ - 1 }, { TX - 4.5, TZ - 8 }, { TX + 4.5, TZ - 8 } }) do solid(q[1], TH / 2 - .25, q[2], 1, TH - .5, 1, { col = 0xdddddd }) end
	solid(TX - 5, TH + .4, TZ - 4.5, .4, .8, 8, { col = 0x2f6fd6 }); solid(TX, TH + .4, TZ - 8.6, 10, .8, .4, { col = 0x2f6fd6 })
	do
		local len = 30; local ang = math.atan2(TH, len); local L = math.sqrt(len * len + TH * TH)
		local cx, cy, cz = TX + 5 + len / 2, TH / 2 - .45, TZ - 4.5
		solid(cx, cy, cz, L, .4, 4, { col = 0xff3b8a, rz = -ang, type = "slide", dir = V(math.cos(ang), -math.sin(ang), 0) })
		for _, s in ipairs({ -1, 1 }) do solid(cx, cy + .55, cz + s * 2.1, L, .9, .2, { col = 0xc81f6a, rz = -ang }) end
	end
	solid(22, 1.55, -6, 7, .4, 12, { col = 0x35c9f0, rx = .27 })
	for _, q in ipairs({ { 14, 14 }, { 19, 18 }, { 12, 22 }, { 24, 22 } }) do
		solid(q[1], .35, q[2], 3.4, .7, 3.4, { col = 0x222222 })
		solid(q[1], .75, q[2], 3, .12, 3, { type = "tramp", props = { Color = Color3.fromRGB(70, 240, 150) } })
	end
	for _, q in ipairs({ { -16, 14, 1, .2 }, { -22, 10, .6, -1 }, { 8, -22, -1, .3 } }) do
		local l = math.sqrt(q[3] ^ 2 + q[4] ^ 2)
		local dir = V(q[3] / l, 0, q[4] / l)
		solid(q[1], .2, q[2], 2.6, .4, 2.6, { type = "launch", dir = dir, props = { Color = Color3.fromRGB(255, 150, 60) } })
		local ar = W.tri(F, .5 * S, .15 * S, Color3.new(1, 1, 1))
		local up = V(dir.X, .35, dir.Z).Unit
		local side = up:Cross(V(0, 1, 0)); side = side.Magnitude > 0 and side.Unit or V(1, 0, 0)
		ar:PivotTo(CFrame.fromMatrix(B.pos(q[1], .7, q[2]), side, up))
	end
	local AR = { x = 0, z = 30 }
	solid(AR.x, .25, AR.z, 18, .5, 18, { col = 0xb04fe0 })
	local sweep = solid(AR.x, 1.3, AR.z, 17, .5, .5, { type = "sweep", props = { Color = Color3.fromRGB(255, 75, 40) } }); sweep.ang = 0; sweep.spd = 1.7
	B.cyl(AR.x, 1.0, AR.z, .6, 1.6, 0x333333)
	local WB = { px = 34, py = 17, pz = 26, L = 13, a = 0, pos = V(34, 4, 26), vel = V(), R = 1.8 }
	local ballM = B.ball(WB.px, 4, WB.pz, WB.R, 0x2a2a30, { Reflectance = .1 })
	local chain = B.box(WB.px, 10, WB.pz, .16, 1, .16, 0x777777)
	solid(WB.px, WB.py, WB.pz, 28, .8, .8, { col = 0xf5c518 })
	for _, s in ipairs({ -1, 1 }) do solid(WB.px + s * 13.6, WB.py / 2, WB.pz, .8, WB.py, .8, { col = 0xf5c518 }) end
	for i = 0, 7 do solid(-10 + (i % 4) * 1.6, .8 + math.floor(i / 4) * 1.6, -14, 1.6, 1.6, 1.6, { col = 0xa8743c }) end
	solid(-30, 3, 22, 10, 6, 1.2, { col = 0x8c8c96 }); solid(-30, 5.8, 18, 10, .4, 7, { col = 0x8c8c96 })
	for i = 0, 7 do solid(-30 + 6.5, i * .7 + .35, 14 + 7 - i * .9, 3, .7, .9, { col = 0xdddddd }) end
	for _ = 1, 22 do
		local a, r = rng:NextNumber() * 6.28, 40 + rng:NextNumber() * 16
		local x, z = math.cos(a) * r, math.sin(a) * r
		B.cyl(x, 1.5, z, .4, 3, 0x7a5230)
		local lf = B.box(x, 4, z, 3, 3, 3, 0x2f9d55); lf.CFrame = lf.CFrame * CFrame.Angles(0, a, 0)
	end
	for _ = 1, 26 do
		local a, r = rng:NextNumber() * 6.28, 80 + rng:NextNumber() * 60
		local cx, cy, cz = math.cos(a) * r, 20 + rng:NextNumber() * 30, math.sin(a) * r
		for k = 0, 2 do B.ball(cx + k * 4, cy + rng:NextNumber(), cz + rng:NextNumber() * 2, 3 + rng:NextNumber() * 2, Color3.new(1, 1, 1)) end
	end
	local sign = B.box(0, 4.2, -9.2, 8, 2, .02, 0xffffff, { Transparency = 1 })
	B.decal(sign, "rag_sign", Enum.NormalId.Back); B.decal(sign, "rag_sign", Enum.NormalId.Front)
	solid(-3.6, 1.6, -9.3, .3, 3.2, .3, { col = 0x555555 }); solid(3.6, 1.6, -9.3, .3, 3.2, .3, { col = 0x555555 })

	------------------------------------------------------------------ Johns
	local johns = {}
	local me
	local pushes, mode, online = 0, "menu", false
	local botsOn, botPush, autoUp = LS.get("bj_rag_bots", true), LS.get("bj_rag_botpush", true), LS.get("bj_rag_auto", true)
	local toast
	local function newJohn(look, name, opts)
		opts = opts or {}
		local J = { name = name, bot = opts.bot, remote = opts.remote, id = opts.id }
		J.d = bonePuppet(F, look, opts.showTag and name or nil, S)
		J.P, J.O = {}, {}
		for i = 1, 12 do J.P[i] = REST[i]; J.O[i] = REST[i] end
		J.pos = V(); J.vel = V(); J.yaw = 0; J.ground = false; J.rag = false; J.ragT = 0; J.still = 0; J.phase = 0; J.pushT = 0; J.pushAnim = 0; J.walk = V(); J.jump = false; J.airT = 0
		table.insert(johns, J)
		return J
	end
	local function removeJohn(J) J.d.destroy(); for i, x in ipairs(johns) do if x == J then table.remove(johns, i) break end end end
	local function pose(J)
		local s = math.sin(J.phase) * .85 * math.min(1, V(J.vel.X, 0, J.vel.Z).Magnitude / 8)
		local air = not J.ground and J.airT > .12
		local aL, aR, lL, lR = s, -s, -s * .9, s * .9
		if air then aL, aR, lL, lR = -2.7, -2.7, .3, -.2 end
		if J.pushAnim > 0 then aL, aR = -1.5, -1.5 end
		local loc = table.clone(REST)
		local function arm(sh, a) return V(sh.X, sh.Y - ARM * math.cos(a), -ARM * math.sin(a)) end
		loc[6] = arm(REST[4], aL); loc[7] = arm(REST[5], aR)
		loc[10] = V(REST[8].X, REST[8].Y - LEG * math.cos(lL), -LEG * math.sin(lL)); loc[11] = V(REST[9].X, REST[9].Y - LEG * math.cos(lR), -LEG * math.sin(lR))
		local c, sn = math.cos(J.yaw), math.sin(J.yaw)
		for i = 1, 12 do local l = loc[i]; J.P[i] = V(J.pos.X + l.X * c + l.Z * sn, J.pos.Y + l.Y, J.pos.Z - l.X * sn + l.Z * c) end
	end
	local ragUI
	local lastBoom, lastFlop = 0, 0
	local function boom() local t = os.clock(); if t - lastBoom < .3 then return end lastBoom = t; W.rumble(.7, .3); noise(.4, .45, 600); tone(90, 40, .4, "sine", .15) end
	local function flop() local t = os.clock(); if t - lastFlop < .25 then return end lastFlop = t; W.rumble(.35, .15); noise(.12, .2, 700); tone(180, 70, .18, "triangle", .06) end
	local function ragdoll(J, v, spin, mild)
		spin = spin or 0
		if J.rag then if not mild then J.mild = false end for i = 1, 12 do J.O[i] -= v * STEP end return end
		pose(J); J.rag = true; J.ragT = 0; J.still = 0; J.mild = mild; J.recover = mild and math.random() < .4; J.gy = J.pos.Y; J.blend = nil
		for i = 1, 12 do
			J.O[i] = J.P[i] - v * STEP
			if spin ~= 0 then local h = (J.P[i].Y - J.pos.Y - 1.2) * spin * STEP; J.O[i] += V(h * math.cos(J.yaw), 0, -h * math.sin(J.yaw)) end
		end
		if J == me then flop(); if ragUI then ragUI() end end
	end
	local function getUp(J)
		local P = J.P
		J.blend = { t = 0, from = table.clone(P) }; J.rag = false
		J.pos = V(P[3].X, math.max(P[3].Y, P[10].Y, P[11].Y) + .3, P[3].Z)
		local f = P[12] - P[3]; local yaw = math.atan2(f.X, f.Z); if yaw == yaw then J.yaw = yaw end
		J.vel = V(); J.airT = 0
		if J == me and ragUI then ragUI() end
	end
	local function respawn(J) J.rag = false; J.pos = V((math.random() - .5) * 6, 1, (math.random() - .5) * 6); J.vel = V(); J.yaw = math.pi; if J == me then if ragUI then ragUI() end if toast then toast("Back to spawn") end end end
	local function sweepVel(p) local r = V(p.X - AR.x, 0, p.Z - AR.z) return V(r.Z, 0, -r.X) * sweep.spd end

	local function charStep(J, dt)
		local w = J.blend and V() or J.walk
		local acc = J.slide and 1.2 or J.ground and 16 or 5
		if J.slide then J.vel += J.slide * 26 * dt end
		J.slide = nil
		J.vel = V(J.vel.X + (w.X * 9 - J.vel.X) * math.min(1, acc * dt), J.vel.Y, J.vel.Z + (w.Z * 9 - J.vel.Z) * math.min(1, acc * dt))
		if V(w.X, 0, w.Z).Magnitude > .1 then
			local ty = math.atan2(w.X, w.Z); local d = ty - J.yaw
			while d > math.pi do d -= 6.283 end while d < -math.pi do d += 6.283 end
			J.yaw += d * math.min(1, dt * 14)
		end
		if J.jump and J.ground then J.vel = V(J.vel.X, 13, J.vel.Z); J.ground = false; if J == me then tone(300, 650, .1, "triangle", .05) end end
		local preVy = J.vel.Y
		J.vel -= V(0, G * dt, 0); J.pos += J.vel * dt; J.ground = false; J.airT += dt
		for _, c in ipairs(cols) do
			for _, off in ipairs({ FEET, 1.35, TOP - .1 }) do
				local np, n = sphereBox(J.pos + V(0, off, 0), CR, c)
				if n then
					if c.type == "sweep" then return ragdoll(J, sweepVel(np) * 1.4 + V(0, 9, 0), 4) end
					J.pos = np - V(0, off, 0)
					local vn = J.vel:Dot(n); if vn < 0 then J.vel -= n * vn end
					if n.Y > .6 and off == FEET then
						J.ground = true; J.airT = 0
						if preVy < -27 and J.vel.Y > -1 then return ragdoll(J, V(J.vel.X, 4, J.vel.Z), 2) end
						if c.type == "slide" then J.slide = c.dir end
						if c.type == "tramp" then J.vel = V(J.vel.X, 24, J.vel.Z); J.ground = false; if J == me then tone(200, 900, .25, "sine", .07) end end
						if c.type == "launch" then tone(150, 900, .4, "square", .06); return ragdoll(J, c.dir * 26 + V(0, 24, 0), 3) end
					elseif n.Y > .6 then J.ground = true end
				end
			end
		end
		local bp = J.pos + V(0, 1.2, 0)
		if (bp - WB.pos).Magnitude < WB.R + .9 and WB.vel.Magnitude > 2 then local d = (bp - WB.pos).Unit; boom(); return ragdoll(J, WB.vel * 1.6 + d * 10 + V(0, 10, 0), 5) end
		if J.pos.Y < -40 then respawn(J) end
	end

	local function muscles(J, dt)
		local P, t, dt2 = J.P, J.ragT, dt * dt
		local function pull(i, tx, ty, tz, k, a)
			local p = P[i]; local f = math.min(.4, k * dt2)
			local dx, dy, dz = (tx - p.X) * f, (ty - p.Y) * f, (tz - p.Z) * f
			P[i] = p + V(dx * .6, dy * .6, dz * .6)
			P[a] -= V(dx * .4, dy * .4, dz * .4)
		end
		local vel = (P[2] - J.O[2]) / dt
		local up = (P[2] - P[3]).Unit; local right = (P[5] - P[4]).Unit; local fwd = right:Cross(up).Unit
		local gy = J.gy or math.min(P[10].Y, P[11].Y)
		pull(1, P[2].X + up.X * .6 + fwd.X * .05, P[2].Y + up.Y * .6, P[2].Z + up.Z * .6 + fwd.Z * .05, 260, 2)
		local bal = J.mild and 1.15 or .3
		if t < bal then
			local f = 1 - t / bal
			for _, i in ipairs({ 1, 2, 12, 4, 5 }) do P[i] += V(0, G * .55 * f * dt2, 0) end
			local foot = math.floor(t / .2) % 2 == 1 and 10 or 11
			local side = foot == 10 and -1 or 1
			local hv = V(vel.X, 0, vel.Z); if hv.Magnitude > 3 then hv = hv.Unit * 3 end
			pull(foot, P[3].X + hv.X * .15 + right.X * .22 * side, math.max(gy + .08, P[foot].Y - .05), P[3].Z + hv.Z * .15 + right.Z * .22 * side, 260 * f, foot == 10 and 8 or 9)
		end
		local falling, low = vel.Y < -1.5, P[2].Y - gy < 1.7
		if falling and low and t < 3.5 then
			local h = V(vel.X, 0, vel.Z); if h.Magnitude ^ 2 < .5 then h = V(fwd.X, 0, fwd.Z) end
			h = h.Magnitude > 0 and h.Unit or V(0, 0, 1)
			for _, hs in ipairs({ { 6, 4 }, { 7, 5 } }) do pull(hs[1], P[hs[2]].X + h.X * .55, gy + .15, P[hs[2]].Z + h.Z * .55, 900, hs[2]) end
			pull(1, P[1].X - h.X * .3, P[1].Y + .2, P[1].Z - h.Z * .3, 120, 2)
		elseif not J.touch and t < 2.5 then
			for _, hs in ipairs({ { 6, 4, 0 }, { 7, 5, math.pi } }) do
				local a = t * 13 + hs[3]; local sh = P[hs[2]]
				local tgt = sh + fwd * math.sin(a) * .95 + up * math.cos(a) * .95
				pull(hs[1], tgt.X, tgt.Y, tgt.Z, 420, hs[2])
			end
			for _, fs in ipairs({ { 10, 8, 0 }, { 11, 9, math.pi } }) do
				local a = t * 10 + fs[3]; local hp = P[fs[2]]
				local tgt = hp - up * .8 + fwd * math.sin(a) * .45
				pull(fs[1], tgt.X, tgt.Y, tgt.Z, 220, fs[2])
			end
		end
		if J.touch and J.still > .35 and t > 1.2 then
			J.wT = (J.wT or 0) - dt
			if J.wT <= 0 then
				J.wT = .45 + math.random() * .8
				J.wI = ({ 6, 7, 10, 11, 6, 7 })[math.random(1, 6)]
				J.wTar = P[J.wI] + V((math.random() - .5) * .7, .25 + math.random() * .35, (math.random() - .5) * .7)
			end
			if J.wT > .2 then pull(J.wI, J.wTar.X, J.wTar.Y, J.wTar.Z, 160, 3) end
			if t > 2.2 and math.sin(t * 2.1) > .6 then
				for _, hs in ipairs({ { 6, 4 }, { 7, 5 } }) do pull(hs[1], P[hs[2]].X, gy + .1, P[hs[2]].Z, 220, hs[2]) end
				P[2] += V(0, G * .5 * dt2, 0); P[1] += V(0, G * .5 * dt2, 0)
			end
		end
	end
	local function ragStep(J, dt)
		local P, Oo = J.P, J.O
		J.ragT += dt
		local VMAX = 60 * dt
		for i = 1, 12 do
			local v = (P[i] - Oo[i]) * .998
			if v.Magnitude > VMAX then v = v.Unit * VMAX end
			Oo[i] = P[i]
			P[i] = P[i] + v - V(0, G * dt * dt, 0)
		end
		muscles(J, dt)
		for _ = 1, 6 do
			for _, s in ipairs(STICKS) do
				local a, b, k, L = s[1], s[2], s[3], s[4]
				local dv = P[b] - P[a]; local d = dv.Magnitude; if d < 1e-6 then d = 1e-6 end
				if k < 0 then
					if d < L * (1 + k) then local diff = (d - L * (1 + k)) / d * .5; P[a] += dv * diff; P[b] -= dv * diff end
				else local diff = (d - L) / d * .5; P[a] += dv * diff; P[b] -= dv * diff end
			end
		end
		local touching = false
		for i = 1, 12 do
			local r = RAD[i]
			for _, c in ipairs(cols) do
				local np, n = sphereBox(P[i], r, c)
				if n then
					P[i] = np; touching = true
					if n.Y > .6 then J.gy = np.Y - r end
					local vel = P[i] - Oo[i]; local vn = vel:Dot(n)
					if c.type == "sweep" then Oo[i] = P[i] - sweepVel(P[i]) * STEP * 1.2 - V(0, 5 * STEP, 0)
					elseif c.type == "tramp" and n.Y > .6 then Oo[i] = V(P[i].X - vel.X, P[i].Y - 22 * STEP, P[i].Z - vel.Z)
					elseif c.type == "launch" and n.Y > .6 and J.ragT > .5 then local lv = (c.dir * 26 + V(0, 24, 0)) * STEP; for q = 1, 12 do Oo[q] = P[q] - lv end J.ragT = 0
					else if vn < 0 then vel -= n * vn * 1.25 end vel *= .8; Oo[i] = P[i] - vel end
				end
			end
			if (P[i] - WB.pos).Magnitude < WB.R + r then
				local d = (P[i] - WB.pos).Unit; P[i] = WB.pos + d * (WB.R + r)
				if WB.vel.Magnitude > 2 then Oo[i] = P[i] - WB.vel * STEP * 1.3 end
			end
		end
		J.touch = touching
		local sp = (P[3] - Oo[3]).Magnitude / dt
		if sp < 1.2 and touching then J.still += dt else J.still = 0 end
		if P[3].Y < -40 then respawn(J) end
	end
	local function bumpJohns()
		for a = 1, #johns do for b = a + 1, #johns do
			local p, q = johns[a], johns[b]
			if not (p.remote or q.remote) then
				if not p.rag and not q.rag then
					local dx, dz = q.pos.X - p.pos.X, q.pos.Z - p.pos.Z; local d = math.sqrt(dx * dx + dz * dz)
					if d < .9 and d > 1e-4 and math.abs(q.pos.Y - p.pos.Y) < 2 then local k = (.9 - d) / d * .5; p.pos -= V(dx * k, 0, dz * k); q.pos += V(dx * k, 0, dz * k) end
				elseif p.rag ~= q.rag then
					local r, s = p.rag and p or q, p.rag and q or p
					local v = (r.P[3] - r.O[3]) / STEP
					if v.Magnitude > 9 then
						local d = math.sqrt((r.P[3].X - s.pos.X) ^ 2 + (r.P[3].Z - s.pos.Z) ^ 2)
						if d < 1.1 and r.P[3].Y > s.pos.Y - .5 and r.P[3].Y < s.pos.Y + 2.6 then ragdoll(s, v * .7 + V(0, 4, 0), 2, true) end
					end
				end
			end
		end end
	end
	local net
	local function push(J)
		if J.rag or J.pushT > 0 then return end
		J.pushT = .7; J.pushAnim = .3
		local best, bd = nil, 2.3
		local f = V(math.sin(J.yaw), 0, math.cos(J.yaw))
		for _, o in ipairs(johns) do
			if o ~= J then
				local op = o.rag and o.P[3] or o.pos
				local dv = V(op.X - J.pos.X, 0, op.Z - J.pos.Z); local dist = dv.Magnitude
				if dist <= bd and math.abs(op.Y - J.pos.Y - (o.rag and 1 or 0)) <= 2.2 and dist > 0 and dv.Unit:Dot(f) >= .35 then best = o; bd = dist end
			end
		end
		if J == me then tone(220, 110, .12, "square", .05) end
		if not best then return end
		local v = f * 13 + V(0, 5, 0); noise(.15, .3, 1200)
		if best.remote then net.push(best, v) else ragdoll(best, v, 1.5, true) end
		if J == me then pushes += 1 end
		if best == me and toast then toast(J.name .. " pushed you") end
	end

	------------------------------------------------------------------ you and the bots
	local myName = Players.LocalPlayer.DisplayName
	me = newJohn(W.myLook(), myName)
	me.pos = V(0, .5, 3); me.yaw = math.pi
	local real = W.body(j); real.setHidden(true)
	local bots = {}
	local BOT_LOOKS = { { "bj", "Big John" }, { "party", "Jumbo Janice" }, { "chef", "Johnny Johnson" }, { "cowboy", "Jeff" } }
	local function setBots(on)
		for _, b in ipairs(bots) do removeJohn(b) end
		bots = {}
		if not on then return end
		for _, bl in ipairs(BOT_LOOKS) do
			local b = newJohn(W.CREW[bl[1]], bl[2], { bot = true, showTag = true })
			b.pos = V((math.random() - .5) * 20, 1, (math.random() - .5) * 20 - 4); b.goal = V(); b.think = 0
			table.insert(bots, b)
		end
	end
	local SPOTS = { { 0, 0 }, { 22, -2 }, { 16, 18 }, { -16, 14 }, { 0, 30 }, { 34, 26 }, { -10, -12 }, { -20, -6 }, { 8, -22 } }
	local function botBrain(b, dt)
		b.think -= dt; b.pushT = math.max(0, b.pushT - dt)
		if b.rag then if b.ragT > 2.2 and (b.still > .8 or b.ragT > 7) then getUp(b) end return end
		if b.think <= 0 then
			b.think = 3 + math.random() * 5
			if botPush and math.random() < .35 then
				local cands = {}; for _, x in ipairs(johns) do if x ~= b and not x.rag then table.insert(cands, x) end end
				b.chase = cands[math.random(1, math.max(1, #johns))]
			else b.chase = nil; local s = SPOTS[math.random(1, #SPOTS)]; b.goal = V(s[1] + (math.random() - .5) * 6, 0, s[2] + (math.random() - .5) * 6) end
		end
		local tgt = (b.chase and not b.chase.rag) and b.chase.pos or b.goal
		local dx, dz = tgt.X - b.pos.X, tgt.Z - b.pos.Z; local d = math.sqrt(dx * dx + dz * dz)
		if d > 1.3 then b.walk = V(dx / d, 0, dz / d) * (b.chase and 1 or .6) else b.walk = V() end
		b.jump = b.ground and (math.random() < .004 or (V(b.vel.X, 0, b.vel.Z).Magnitude < 1 and d > 2 and math.random() < .05))
		if b.chase and d < 1.8 and botPush then push(b); b.chase = nil; b.think = 1.5 end
	end

	------------------------------------------------------------------ online (a Roblox relay in place of MQTT)
	local Remote = BJ:WaitForChild("Remotes"):WaitForChild("Rag")
	net = { on = false, last = 0, peers = {} }
	function net.start() net.on = true; Remote:FireServer({ t = "join" }) end
	function net.stop()
		if net.on then Remote:FireServer({ t = "leave" }) end
		net.on = false
		for _, p in pairs(net.peers) do removeJohn(p) end
		net.peers = {}
	end
	function net.send()
		if not net.on or os.clock() - net.last < .1 then return end
		net.last = os.clock()
		local look = W.myLook()
		local m = { t = "s", a = { look.c, look.h, look.s }, r = me.rag and 1 or 0 }
		if me.rag then local p = {} for i = 1, 12 do table.insert(p, math.floor(me.P[i].X * 100) / 100); table.insert(p, math.floor(me.P[i].Y * 100) / 100); table.insert(p, math.floor(me.P[i].Z * 100) / 100) end m.p = p
		else m.s = { me.pos.X, me.pos.Y, me.pos.Z, me.yaw, me.vel.X, me.vel.Z, me.ground and 1 or 0, me.pushAnim > 0 and 1 or 0 } end
		Remote:FireServer(m)
	end
	function net.recv(from, name, m)
		if m.t == "push" then if not me.rag then ragdoll(me, V(m.v[1], m.v[2], m.v[3]), 1.5, true); toast((name or "Someone") .. " pushed you") end return end
		if m.t == "leave" then local p = net.peers[from] if p then removeJohn(p); net.peers[from] = nil; toast(p.name .. " left") end return end
		if m.t ~= "s" then return end
		local p = net.peers[from]
		if not p then
			local a = type(m.a) == "table" and m.a or {}
			p = newJohn(Look.sanitize({ c = a[1], h = a[2], s = a[3] }), tostring(name or "Player"):sub(1, 24), { remote = true, id = from, showTag = true })
			p.tP = table.clone(REST); p.tPos = V(); net.peers[from] = p; toast(p.name .. " joined")
		end
		p.seen = os.clock()
		if m.r == 1 and type(m.p) == "table" and #m.p == 36 then
			if not p.rag then p.rag = true; for i = 1, 12 do p.P[i] = V(m.p[i * 3 - 2], m.p[i * 3 - 1], m.p[i * 3]) end end
			for i = 1, 12 do p.tP[i] = V(m.p[i * 3 - 2], m.p[i * 3 - 1], m.p[i * 3]) end
		elseif type(m.s) == "table" then
			if p.rag then p.rag = false; p.pos = V(m.s[1], m.s[2], m.s[3]) end
			p.tPos = V(m.s[1], m.s[2], m.s[3]); p.tYaw = m.s[4]; p.vel = V(m.s[5], 0, m.s[6]); p.ground = m.s[7] == 1; p.airT = p.ground and 0 or 1
			if m.s[8] == 1 then p.pushAnim = .3 end
		end
	end
	function net.tick(dt)
		local n = 0
		for id, p in pairs(net.peers) do
			if os.clock() - (p.seen or 0) > 5 then removeJohn(p); net.peers[id] = nil; toast(p.name .. " left")
			else
				n += 1
				if p.rag then for i = 1, 12 do p.P[i] = p.P[i]:Lerp(p.tP[i], math.min(1, dt * 12)) end
				else
					p.pos = p.pos:Lerp(p.tPos, math.min(1, dt * 10))
					local d = (p.tYaw or p.yaw) - p.yaw
					while d > math.pi do d -= 6.283 end while d < -math.pi do d += 6.283 end
					p.yaw += d * math.min(1, dt * 10); p.phase += V(p.vel.X, 0, p.vel.Z).Magnitude * dt * 1.3; p.pushAnim = math.max(0, p.pushAnim - dt); pose(p)
				end
			end
		end
		return n
	end
	function net.push(p, v) Remote:FireServer({ t = "push", to = p.id, v = { v.X, v.Y, v.Z } }) end
	j:add(Remote.OnClientEvent:Connect(function(from, name, m) if net.on and type(m) == "table" then net.recv(from, name, m) end end))
	j:add(function() net.stop() end)

	------------------------------------------------------------------ HUD, menu, input
	local hud = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 29 }, gui); j:add(hud)
	local pushL = W.hudText(hud, 22, { Position = UDim2.new(0, 16, 0, 66), TextXAlignment = Enum.TextXAlignment.Left })
	local netL = UI.label(hud, "", 15, { Position = UDim2.new(0, 16, 0, 96), Size = UDim2.fromOffset(300, 22), TextXAlignment = Enum.TextXAlignment.Left, FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = .3, ZIndex = 30 })
	local keysL = UI.label(hud, "WASD move · ←/→ turn camera · Space jump\nE: push · R: ragdoll\nDrag to look · scroll to zoom", 13, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 66), Size = UDim2.fromOffset(320, 60), TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top, FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = .3, ZIndex = 30 })
	local toastL = UI.label(gui, "", 16, { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 120), Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .35, TextColor3 = Color3.new(1, 1, 1), FontFace = UI.H, Visible = false, ZIndex = 35, TextWrapped = false })
	UI.corner(toastL, 18); UI.pad(toastL, 0, 16); j:add(toastL)
	local toastN = 0
	function toast(t) toastN += 1; local my = toastN; toastL.Text = t; toastL.Visible = true; task.delay(1.8, function() if my == toastN then toastL.Visible = false end end) end
	local ragBtn
	function ragUI()
		keysL.Text = "WASD move · ←/→ turn camera · Space jump\nE: push · " .. (me.rag and "R: get up" or "R: ragdoll") .. "\nDrag to look · scroll to zoom"
		if ragBtn then ragBtn.Text = me.rag and "Get up" or "Ragdoll" end
	end
	local function toggleRag() if me.rag then if me.ragT > .6 then getUp(me) end else ragdoll(me, me.vel + V(0, 3, 0), 1.5, true) end end
	local card
	local function start(on)
		online = on; mode = "play"; pushes = 0; respawn(me); setBots(botsOn)
		if on then net.start() else net.stop() end
		if card then card:Destroy(); card = nil end
		hud.Visible = true; ragUI()
	end
	local showMenu
	local menuBtn = UI.new("TextButton", { Text = "Menu", FontFace = UI.H, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .5, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 130), Size = UDim2.fromOffset(70, 32), ZIndex = 31 }, hud)
	UI.corner(menuBtn, 12); UI.stroke(menuBtn, Color3.new(1, 1, 1), 2).Transparency = .5
	menuBtn.Activated:Connect(function() showMenu() end)
	function showMenu()
		mode = "menu"; net.stop(); hud.Visible = false
		if card then card:Destroy() end
		local c, parts = W.card(gui, ctx, { title = "JOHN RAGDOLL\nENGINE", text = "Walk around, push people over, launch off pads, get hit by the wrecking ball. Every John goes floppy.",
			buttons = { { "Play online", function() start(true) end, go = true }, { "Play offline", function() start(false) end, go = true }, { "Big John home", function() ctx.back() end, newRow = true } },
			small = "Playing as " .. myName .. "\nOnline puts you on one shared map with everyone else in this server. There's no chat, just pushing." })
		card = c; j:add(card)
		parts.titleShadows.Size = UDim2.new(1, 0, 0, 74 * 2 + 14)
		for _, l in ipairs(parts.titleShadows:GetChildren()) do if l:IsA("TextLabel") then l.Size = UDim2.new(1, 0, 0, 74 * 2) end end
		local opts = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 50, ZIndex = 42 }, parts.text.Parent)
		UI.list(opts, Enum.FillDirection.Horizontal, 16)
		local function check(label, get, set)
			local b = UI.new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 42 }, opts)
			UI.list(b, Enum.FillDirection.Horizontal, 6)
			local box = UI.new("Frame", { Size = UDim2.fromOffset(20, 20), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 42 }, b); UI.corner(box, 5)
			local tick = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = UI.RED, ZIndex = 43 }, box); UI.corner(tick, 3)
			UI.label(b, label, 15, { Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), ZIndex = 42, TextWrapped = false })
			tick.Visible = get()
			b.Activated:Connect(function() set(not get()); tick.Visible = get() end)
		end
		check("Crew bots", function() return botsOn end, function(v) botsOn = v; LS.set("bj_rag_bots", v) end)
		check("Bots push you", function() return botPush end, function(v) botPush = v; LS.set("bj_rag_botpush", v) end)
		check("Get up by yourself", function() return autoUp end, function(v) autoUp = v; LS.set("bj_rag_auto", v) end)
	end

	local camYaw, camPitch, camDist = 0, .35, 10
	W.keys(j, function(k)
		if mode ~= "play" then return end
		if k == "r" then toggleRag() end
		if k == "e" or k == "f" then push(me) end
		if k == "escape" then showMenu() end
	end)
	W.touchPad(j, gui, { { "JUMP", " " }, { "PUSH", "_push", function(on) if on then push(me) end end }, { "Ragdoll", "_rag", function(on) if on then toggleRag() end end } })
	-- drag to look (both axes), scroll to zoom
	local UIS = game:GetService("UserInputService")
	local dragging, lastPos
	j:add(UIS.InputBegan:Connect(function(io, gp) if not gp and (io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.MouseButton2) then dragging = true; lastPos = io.Position end end))
	j:add(UIS.InputEnded:Connect(function(io) if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.MouseButton2 then dragging = false end end))
	j:add(UIS.InputChanged:Connect(function(io)
		if io.UserInputType == Enum.UserInputType.MouseMovement and dragging then
			camYaw -= io.Delta.X * .008; camPitch = math.clamp(camPitch + io.Delta.Y * .006, -.2, 1.25)
		elseif io.UserInputType == Enum.UserInputType.MouseWheel and mode == "play" then camDist = math.clamp(camDist - io.Position.Z * 1.2, 4, 22) end
	end))
	-- controller: X = push, Y = ragdoll (W.keys maps X to "e" and Y to "r")

	local acc, mA = 0, 0
	local camT = V(0, 2, 0)
	setBots(true)
	local t0 = os.clock()
	W.loop(j, function(dt)
		dt = math.min(.05, dt)
		if mode == "play" then
			local f = (W.held("w") or W.held("arrowup")) and 1 or (W.held("s") or W.held("arrowdown")) and -1 or 0
			local r = (W.held("d") and 1 or 0) - (W.held("a") and 1 or 0)
			local sf, sr = W.stick(); if sf ~= 0 or sr ~= 0 then f, r = sf, sr end
			if W.held("arrowleft") then camYaw += .04 end
			if W.held("arrowright") then camYaw -= .04 end
			local rx, ry = W.rstick(); camYaw -= rx * .05; camPitch = math.clamp(camPitch - ry * .03, -.2, 1.25)
			local sx, cz = math.sin(camYaw), math.cos(camYaw)
			local wx, wz = -f * sx + r * cz, -f * cz - r * sx
			local l = math.sqrt(wx * wx + wz * wz); if l > 1 then wx /= l; wz /= l end
			me.walk = V(wx, 0, wz); me.jump = W.held(" ")
		else me.walk = V(); me.jump = false end
		for _, b in ipairs(bots) do botBrain(b, dt) end
		sweep.ang += sweep.spd * dt
		sweep.m.CFrame = CFrame.new(B.pos(AR.x, 1.3, AR.z)) * CFrame.Angles(0, sweep.ang, 0); syncCol(sweep)
		local ts = os.clock() - t0
		WB.a = math.sin(ts * 1.1) * 1.05
		local np = V(WB.px + math.sin(WB.a) * WB.L, WB.py - math.cos(WB.a) * WB.L, WB.pz)
		WB.vel = (np - WB.pos) / math.max(dt, 1e-3); WB.pos = np
		ballM.CFrame = CFrame.new(toWorld(np))
		chain.Size = V(.16 * S, WB.L * S, .16 * S)
		chain.CFrame = CFrame.new(toWorld(V((WB.px + np.X) / 2, (WB.py + np.Y) / 2, WB.pz))) * CFrame.Angles(0, 0, WB.a)
		acc += dt; local n = 0
		while acc >= STEP and n < 8 do
			acc -= STEP; n += 1
			for _, J in ipairs(johns) do if not J.remote then if J.rag then ragStep(J, STEP) else charStep(J, STEP) end end end
			bumpJohns()
		end
		if n == 8 then acc = 0 end
		for _, J in ipairs(johns) do
			if not J.remote then
				J.pushT = math.max(0, J.pushT - dt); J.pushAnim = math.max(0, J.pushAnim - dt)
				if J.rag and J.recover and J.ragT > .55 and J.ragT < 1.3 and J.P[1].Y - math.min(J.P[10].Y, J.P[11].Y) > 2 and J.P[2].Y - J.P[3].Y > .55 then getUp(J); J.blend.dur = .25; if J == me then toast("Caught yourself!") end end
				if not J.rag then
					J.phase += V(J.vel.X, 0, J.vel.Z).Magnitude * dt * 1.3; pose(J)
					if J.blend then
						local Bl = J.blend; Bl.t += dt
						local k = math.min(1, Bl.t / (Bl.dur or .6)); local e = k * k * (3 - 2 * k)
						for i = 1, 12 do J.P[i] = Bl.from[i]:Lerp(J.P[i], e) end
						if k >= 1 then J.blend = nil end
						J.vel = V(J.vel.X * .8, J.vel.Y, J.vel.Z * .8)
					end
				end
			end
		end
		if me.rag and me.ragT > 2.5 and me.still > 1.2 and mode == "play" and autoUp then getUp(me) end
		local here = 0
		if net.on then net.send(); here = net.tick(dt) end
		for _, J in ipairs(johns) do J.d.draw(J.P, toWorld) end
		-- your real character waits out of sight under the island
		real.set(O + V(0, -300, 0), 0)
		if mode == "menu" then
			mA += dt * .1
			C.look(toWorld(V(math.sin(mA) * 26, 12, math.cos(mA) * 26)), toWorld(V(0, 2, 0)))
		else
			local tgt = me.rag and me.P[3] or me.pos + V(0, 1.6, 0)
			camT = camT:Lerp(tgt, math.min(1, dt * 10))
			local cp = math.cos(camPitch)
			C.look(toWorld(camT + V(math.sin(camYaw) * camDist * cp, math.sin(camPitch) * camDist + 1, math.cos(camYaw) * camDist * cp)), toWorld(camT + V(0, .6, 0)))
			pushL.Text = pushes .. " pushes"
			netL.Text = net.on and ("Online · " .. (here + 1) .. " here") or ""
		end
	end, .05)
	showMenu()
	return { stop = function() j:clean() end, debug = { me = me, johns = johns, start = start, push = push, toggleRag = toggleRag, state = function() return { mode = mode, rag = me.rag, pos = me.pos } end } }
end
