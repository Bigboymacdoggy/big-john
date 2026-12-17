-- The website's shared John rig (ragrig.js): a John split into 6 bones that follow 12 points. Standing, the points come
-- from a walk / run / jump pose; knocked over they become the Euphoria-style active ragdoll that catches itself, braces,
-- windmills, squirms and gets up. Used by John Theft Auto. Points (1-based): 1 head, 2 chest, 3 pelvis, 4/5 shoulders,
-- 6/7 hands, 8/9 hips, 10/11 feet, 12 chest front.
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local W = require(BJ:WaitForChild("Web3D"))
local Look = require(BJ:WaitForChild("JohnLook"))
local V = Vector3.new
local REST0 = { V(0, 2.38, 0), V(0, 1.78, 0), V(0, 1.05, 0), V(-.55, 1.78, 0), V(.55, 1.78, 0), V(-.55, .72, 0), V(.55, .72, 0), V(-.22, 1.03, 0), V(.22, 1.03, 0), V(-.22, .06, 0), V(.22, .06, 0), V(0, 1.4, .26) }
local RAD0 = { .38, .3, .3, .18, .18, .14, .14, .18, .18, .15, .15, .2 }
local STICK0 = {}
do
	local torso = { 2, 3, 4, 5, 8, 9, 12 }
	for i = 1, #torso do for k = i + 1, #torso do table.insert(STICK0, { torso[i], torso[k], 1 }) end end
	for _, t in ipairs({ 2, 4, 5, 12 }) do table.insert(STICK0, { 1, t, 1 }) end
	for _, s in ipairs({ { 4, 6, 1 }, { 5, 7, 1 }, { 8, 10, 1 }, { 9, 11, 1 }, { 6, 12, -.45 }, { 7, 12, -.45 }, { 10, 3, -.55 }, { 11, 3, -.55 }, { 10, 11, -.25 }, { 6, 8, -.3 }, { 7, 9, -.3 } }) do table.insert(STICK0, s) end
end
local BONES = {
	Torso = { V(0, 1.05, 0) }, Head = { V(0, 2.02, 0) },
	["Right Arm"] = { V(-.55, 1.78, 0) }, ["Left Arm"] = { V(.55, 1.78, 0) },
	["Right Leg"] = { V(-.22, 1.03, 0) }, ["Left Leg"] = { V(.22, 1.03, 0) },
}
local R = {}
R.__index = R

-- toWorld(websitePosition) -> studs. scale = the website's rig scale
function R.new(parent, look, s, toWorld, worldScale)
	local self = setmetatable({}, R)
	s = s or 1
	self.s = s; self.toWorld = toWorld
	local m = BJ:FindFirstChild("JohnRig"):Clone(); m.Name = "RigJohn"
	if type(look) == "string" then look = W.CREW[look] end
	Look.apply(m, look or W.myLook())
	self.colour = Look.sanitize(look or W.myLook()).c
	local ps = s * (worldScale or W.K) / W.K
	if ps ~= 1 then m:ScaleTo(ps) end
	local hrp = m:FindFirstChild("HumanoidRootPart")
	local parts, rest = {}, {}
	for n in pairs(BONES) do parts[n] = m:FindFirstChild(n) end
	for n, p in pairs(parts) do rest[n] = CFrame.new(0, W.HIP * ps, 0) * hrp.CFrame:ToObjectSpace(p.CFrame) end
	for _, x in ipairs(m:GetDescendants()) do
		if x:IsA("Script") or x:IsA("LocalScript") or x:IsA("Humanoid") or x:IsA("Motor6D") then x:Destroy()
		elseif x:IsA("BasePart") then x.CanCollide = false; x.CanQuery = false; x.CanTouch = false; x.Anchored = false; x.Massless = true; x.CastShadow = false end
	end
	hrp:Destroy()
	for _, p in pairs(parts) do p.Anchored = true end
	local turn = CFrame.Angles(0, math.pi, 0)
	self.off = {}
	for n, b in pairs(BONES) do self.off[n] = CFrame.new(-b[1] * W.K * ps) * turn * rest[n] end
	self.parts = parts; self.model = m
	m.Parent = parent
	self.REST = {}; self.RAD = {}
	for i, v in ipairs(REST0) do self.REST[i] = v * s; self.RAD[i] = RAD0[i] * s end
	self.STICKS = {}
	for _, st in ipairs(STICK0) do table.insert(self.STICKS, { st[1], st[2], st[3], (self.REST[st[1]] - self.REST[st[2]]).Magnitude }) end
	self.ARM = 1.06 * s; self.LEG = .97 * s
	self.P = table.clone(self.REST); self.O = table.clone(self.REST)
	self.rag = false; self.ragT = 0; self.still = 0; self.touch = false; self.blend = nil; self.pos = V(); self.yaw = 0; self.shown = true
	return self
end
function R:face(mood) Look.face(self.parts.Head, mood, self.colour) end
function R:setVisible(v)
	if v == self.shown then return end
	self.shown = v
	for _, x in ipairs(self.model:GetDescendants()) do if x:IsA("BasePart") or x:IsA("Decal") then x.LocalTransparencyModifier = v and 0 or 1 end end
end
function R:remove() self.model:Destroy() end
-- o: { pos, yaw, phase, speed (m/s), run (0..1), air, push, look, wave, crouch }
function R:pose(o)
	local s, Rst = self.s, self.REST
	self.pos = o.pos; self.yaw = o.yaw
	local amt = math.min(1, (o.speed or 0) / (4 * s)); local run = o.run or 0; local ph = o.phase or 0
	local sw = math.sin(ph) * (.75 + run * .35) * amt
	local aL, aR, lL, lR = sw, -sw, -sw * .95, sw * .95
	if o.air then aL, aR, lL, lR = -2.6, -2.4, .5, -.15 end
	if o.push then aL, aR = -1.55, -1.55 end
	if o.wave then aR = -2.9 + math.sin(ph * 3) * .35 end
	local loc = table.clone(Rst)
	local function arm(sh, a, out) return V(sh.X + out * (sh.X > 0 and 1 or -1) * s, sh.Y - self.ARM * math.cos(a), -self.ARM * math.sin(a)) end
	loc[6] = arm(Rst[4], aL, o.air and .15 or .03); loc[7] = arm(Rst[5], aR, o.air and .15 or .03)
	local function leg(hp, a) return V(hp.X, hp.Y - self.LEG * math.cos(a), -self.LEG * math.sin(a)) end
	loc[10] = leg(Rst[8], lL); loc[11] = leg(Rst[9], lR)
	local bob = math.abs(math.cos(ph)) * .07 * s * amt - (o.crouch or 0) * .25 * s
	local breathe = amt < .1 and math.sin(os.clock() * 1000 / 700) * .015 * s or 0
	local lean = (.12 + run * .25) * amt + (o.push and .25 or 0)
	local hipY = Rst[3].Y
	for _, i in ipairs({ 1, 2, 4, 5, 6, 7, 12 }) do
		local up = loc[i].Y - hipY
		loc[i] = loc[i] + V(0, breathe * ((i == 1 or i == 2) and 1 or .5), up * lean)
	end
	for i = 1, 12 do if i ~= 10 and i ~= 11 then loc[i] += V(0, bob, 0) end end
	loc[10] += V(0, math.max(0, math.sin(ph)) * .18 * s * amt, 0); loc[11] += V(0, math.max(0, -math.sin(ph)) * .18 * s * amt, 0)
	if o.look and o.look ~= 0 then loc[1] += V(math.sin(o.look) * .35 * s, 0, (math.cos(o.look) - 1) * .2 * s) end
	local c, sn = math.cos(o.yaw), math.sin(o.yaw)
	for i = 1, 12 do local l = loc[i]; self.P[i] = V(o.pos.X + l.X * c + l.Z * sn, o.pos.Y + l.Y, o.pos.Z - l.X * sn + l.Z * c) end
	if self.blend then
		local B = self.blend; local k = math.min(1, B.t / B.dur); local e = k * k * (3 - 2 * k)
		for i = 1, 12 do self.P[i] = B.from[i]:Lerp(self.P[i], e) end
	end
end
function R:tickBlend(dt) if self.blend then self.blend.t += dt; if self.blend.t >= self.blend.dur then self.blend = nil end end end
function R:draw()
	if not self.shown then return end
	local P = self.P
	local right = P[5] - P[4]; right = right.Magnitude > 1e-6 and right.Unit or V(1, 0, 0)
	local function place(n, o, up)
		up = up.Magnitude > 1e-6 and up.Unit or V(0, 1, 0)
		local nn = right - up * right:Dot(up)
		nn = nn.Magnitude > 1e-3 and nn.Unit or V(1, 0, 0)
		self.parts[n].CFrame = CFrame.fromMatrix(self.toWorld(o), nn, up) * self.off[n]
	end
	place("Torso", P[3], P[2] - P[3])
	local nk = P[1] - P[2]
	place("Head", P[2] + (nk.Magnitude > 0 and nk.Unit or V(0, 1, 0)) * .24 * self.s, nk)
	place("Right Arm", P[4], P[4] - P[6]); place("Left Arm", P[5], P[5] - P[7])
	place("Right Leg", P[8], P[8] - P[10]); place("Left Leg", P[9], P[9] - P[11])
end
-- knock it over: v is the velocity to give it (website units / s)
function R:ragdoll(v, spin, mild, dt)
	spin = spin or 0; dt = dt or 1 / 90
	if self.rag then if not mild then self.mild = false end for i = 1, 12 do self.O[i] -= v * dt end return end
	self.rag = true; self.ragT = 0; self.still = 0; self.mild = mild; self.recover = mild and math.random() < .35; self.gy = self.pos.Y; self.blend = nil
	for i = 1, 12 do
		self.O[i] = self.P[i] - v * dt
		if spin ~= 0 then local h = (self.P[i].Y - self.pos.Y - 1.2 * self.s) * spin * dt; self.O[i] += V(h * math.cos(self.yaw), 0, -h * math.sin(self.yaw)) end
	end
end
function R:getUp(dur)
	local P = self.P
	self.blend = { t = 0, dur = dur or .6, from = table.clone(P) }; self.rag = false
	local f = P[12] - P[3]; local yaw = math.atan2(f.X, f.Z)
	return V(P[3].X, math.min(P[10].Y, P[11].Y, P[3].Y), P[3].Z), (yaw == yaw) and yaw or self.yaw
end
-- one physics step. collide(P, O, i, r) may change P[i] / O[i] and returns a contact normal, true, or nil
function R:step(dt, G, collide)
	local P, O = self.P, self.O
	self.ragT += dt
	local VMAX = 60 * dt
	for i = 1, 12 do
		local v = (P[i] - O[i]) * .998
		if v.Magnitude > VMAX then v = v.Unit * VMAX end
		O[i] = P[i]; P[i] = P[i] + v - V(0, G * dt * dt, 0)
	end
	self:muscles(dt, G)
	for _ = 1, 6 do
		for _, st in ipairs(self.STICKS) do
			local a, b, k, L = st[1], st[2], st[3], st[4]
			local d = P[b] - P[a]; local m = d.Magnitude; if m < 1e-6 then m = 1e-6 end
			if k < 0 then if m < L * (1 + k) then local diff = (m - L * (1 + k)) / m * .5; P[a] += d * diff; P[b] -= d * diff end
			else local diff = (m - L) / m * .5; P[a] += d * diff; P[b] -= d * diff end
		end
	end
	local touching = false
	for i = 1, 12 do
		local r = self.RAD[i]
		local n = collide(P, O, i, r)
		if n then
			touching = true
			if n ~= true then
				if n.Y > .6 then self.gy = P[i].Y - r end
				local vel = P[i] - O[i]; local vn = vel:Dot(n)
				if vn < 0 then vel -= n * vn * 1.25 end
				vel *= .8; O[i] = P[i] - vel
			end
		end
	end
	self.touch = touching
	local sp = (P[3] - O[3]).Magnitude / dt
	if sp < 1.2 * self.s and touching then self.still += dt else self.still = 0 end
end
function R:muscles(dt, G)
	local P, t, dt2, s = self.P, self.ragT, dt * dt, self.s
	local function pull(i, tx, ty, tz, k, a)
		local p = P[i]; local f = math.min(.4, k * dt2)
		local dx, dy, dz = (tx - p.X) * f, (ty - p.Y) * f, (tz - p.Z) * f
		P[i] = p + V(dx * .6, dy * .6, dz * .6); P[a] -= V(dx * .4, dy * .4, dz * .4)
	end
	local vel = (P[2] - self.O[2]) / dt
	local up = (P[2] - P[3]).Unit; local right = (P[5] - P[4]).Unit; local fwd = right:Cross(up).Unit
	local gy = self.gy or math.min(P[10].Y, P[11].Y)
	pull(1, P[2].X + up.X * .6 * s + fwd.X * .05 * s, P[2].Y + up.Y * .6 * s, P[2].Z + up.Z * .6 * s + fwd.Z * .05 * s, 260, 2)
	local bal = self.mild and 1.15 or .3
	if t < bal then
		local f = 1 - t / bal
		for _, i in ipairs({ 1, 2, 12, 4, 5 }) do P[i] += V(0, G * .55 * f * dt2, 0) end
		local foot = math.floor(t / .2) % 2 == 1 and 10 or 11
		local side = foot == 10 and -1 or 1
		local hv = V(vel.X, 0, vel.Z); if hv.Magnitude > 3 * s then hv = hv.Unit * 3 * s end
		pull(foot, P[3].X + hv.X * .15 + right.X * .22 * s * side, math.max(gy + .08 * s, P[foot].Y - .05 * s), P[3].Z + hv.Z * .15 + right.Z * .22 * s * side, 260 * f, foot == 10 and 8 or 9)
	end
	local falling, low = vel.Y < -1.5 * s, P[2].Y - gy < 1.7 * s
	if falling and low and t < 3.5 then
		local h = V(vel.X, 0, vel.Z); if h.Magnitude ^ 2 < .5 * s * s then h = V(fwd.X, 0, fwd.Z) end
		h = h.Magnitude > 0 and h.Unit or V(0, 0, 1)
		for _, hs in ipairs({ { 6, 4 }, { 7, 5 } }) do pull(hs[1], P[hs[2]].X + h.X * .55 * s, gy + .15 * s, P[hs[2]].Z + h.Z * .55 * s, 900, hs[2]) end
		pull(1, P[1].X - h.X * .3 * s, P[1].Y + .2 * s, P[1].Z - h.Z * .3 * s, 120, 2)
	elseif not self.touch and t < 2.5 then
		for _, hs in ipairs({ { 6, 4, 0 }, { 7, 5, math.pi } }) do local a = t * 13 + hs[3]; local tg = P[hs[2]] + fwd * math.sin(a) * .95 * s + up * math.cos(a) * .95 * s; pull(hs[1], tg.X, tg.Y, tg.Z, 420, hs[2]) end
		for _, fs in ipairs({ { 10, 8, 0 }, { 11, 9, math.pi } }) do local a = t * 10 + fs[3]; local tg = P[fs[2]] - up * .8 * s + fwd * math.sin(a) * .45 * s; pull(fs[1], tg.X, tg.Y, tg.Z, 220, fs[2]) end
	end
	if self.touch and self.still > .35 and t > 1.2 then
		self.wT = (self.wT or 0) - dt
		if self.wT <= 0 then self.wT = .45 + math.random() * .8; self.wI = ({ 6, 7, 10, 11, 6, 7 })[math.random(1, 6)]; self.wTar = P[self.wI] + V((math.random() - .5) * .7 * s, (.25 + math.random() * .35) * s, (math.random() - .5) * .7 * s) end
		if self.wT > .2 then pull(self.wI, self.wTar.X, self.wTar.Y, self.wTar.Z, 160, 3) end
		if t > 2.2 and math.sin(t * 2.1) > .6 then
			for _, hs in ipairs({ { 6, 4 }, { 7, 5 } }) do pull(hs[1], P[hs[2]].X, gy + .1 * s, P[hs[2]].Z, 220, hs[2]) end
			P[2] += V(0, G * .5 * dt2, 0); P[1] += V(0, G * .5 * dt2, 0)
		end
	end
end
-- did it catch its balance during a stumble?
function R:caught()
	local P, s = self.P, self.s
	return self.rag and self.recover and self.ragT > .55 and self.ragT < 1.3 and P[1].Y - math.min(P[10].Y, P[11].Y) > 2 * s and P[2].Y - P[3].Y > .55 * s
end
return R
