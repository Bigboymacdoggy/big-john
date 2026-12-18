-- John Run: endless 3-lane runner through Big John's Pizzeria. A line-by-line port of the website's john-run/run.js:
-- same corridor, textures, obstacles, speeds, gravity and collision rules. Your John is moved by this code, not by Roblox physics.
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local Z = require(BJ:WaitForChild("Zone"))
local W = require(BJ:WaitForChild("Web3D"))
local Snd = require(BJ:WaitForChild("Snd"))
local tone, noise = Snd.tone, Snd.noise
local Art = require(BJ:WaitForChild("Art"))

return function(gui, ctx)
	local UI, LS = ctx.UI, ctx.LS
	local j = Z.janitor()
	ctx.lock(true)
	local S = W.K / .8 -- your John is drawn at 0.8 scale on the website, so one website metre is 3.125 studs here
	local O = Z.origin("JohnRun")
	local F = Instance.new("Folder"); F.Name = "JohnRun"; F.Parent = workspace; j:add(F)
	local B = W.builder(F, O, S)
	W.lights(j, { fog = { 0x1a0c14, 30, 95 }, S = S, hemi = { 0xffe8e0, 0x302028, 1.15 }, sun = { 0xffffff, 1.2, Vector3.new(4, 10, 6) } })
	local C = W.camera(j, 65)

	local LANES, SEG, NSEG = { -2.3, 0, 2.3 }, 20, 6
	-- the endless corridor
	local segs = {}
	for i = 0, NSEG - 1 do
		local g = Instance.new("Model"); g.Name = "Seg"; g.Parent = F
		local root = B.box(0, 0, 0, .1, .1, .1, 0, { Transparency = 1, Parent = g }); g.PrimaryPart = root
		local fl = B.box(0, -.05, 0, 9, .1, SEG, 0xffffff, { Parent = g }); B.tex(fl, "run_floor", { Enum.NormalId.Top }, { 4, 8 })
		for _, s in ipairs({ -1, 1 }) do
			local w = B.box(s * 4.55, 2.5, 0, .1, 5, SEG, 0xffffff, { Parent = g })
			local inner = s < 0 and Enum.NormalId.Right or Enum.NormalId.Left
			B.tex(w, "run_wall", { inner }, { 2, 1 })
			local p = B.box(s * 4.44, 2.6, -3 + s * 4, .02, 1.9, 1.4, 0xffffff, { Parent = g, Transparency = 1 })
			B.decal(p, "run_p" .. ((i * 2 + (s > 0 and 1 or 0)) % 6 + 1), inner)
		end
		B.box(0, 5.05, 0, 9, .1, SEG, 0x140c10, { Parent = g })
		B.box(0, 4.9, 0, 2.4, .1, .5, 0xfff2d0, { Parent = g, Material = Enum.Material.Neon })
		local seg = { g = g, z = -i * SEG }
		table.insert(segs, seg)
	end
	local function placeSeg(s) s.g:PivotTo(CFrame.new(B.pos(0, 0, s.z))) end
	for _, s in ipairs(segs) do placeSeg(s) end

	-- the player and Big John
	local me = W.body(j)
	local chaser = W.puppet(F, "bj", 1.25 * S / W.K); chaser.face("creepy")
	local chaserX, chaserZ = 0, 12

	-- obstacles, pooled like the website
	local function makeBarrier()
		local g = Instance.new("Model")
		local b = B.box(0, .7, 0, 2, .5, .3, 0xffffff, { Parent = g }); B.tex(b, "run_barrier", Enum.NormalId:GetEnumItems())
		for _, s in ipairs({ -1, 1 }) do B.box(s * .85, .35, 0, .12, .7, .12, 0x555555, { Parent = g }) end
		return g
	end
	local function makeBar()
		local g = Instance.new("Model")
		local b = B.box(0, 1.75, 0, 2.1, .35, .35, 0xffffff, { Parent = g }); B.tex(b, "run_barrier", Enum.NormalId:GetEnumItems())
		for _, s in ipairs({ -1, 1 }) do B.box(s * 1, .97, 0, .14, 1.95, .14, 0x555555, { Parent = g }) end
		return g
	end
	local function makeTable()
		local g = Instance.new("Model")
		B.box(0, .8, 0, 2, 1.6, 1.4, 0x8a1b2b, { Parent = g })
		B.box(0, 1.66, 0, 2.1, .12, 1.5, 0xeeeeee, { Parent = g })
		B.cyl(0, 1.76, 0, .45, .08, 0xd23a1f, { Parent = g })
		return g
	end
	local crewKinds = { "party", "chef", "cowboy", "bj" }
	local pools = { barrier = {}, bar = {}, table = {}, crew = {}, coin = {} }
	local function get(kind)
		for _, o in ipairs(pools[kind]) do if not o.active then o.active = true; o.show(true) return o end end
		local o = { type = kind, active = true }
		if kind == "crew" then
			local p = W.puppet(F, crewKinds[#pools.crew % 4 + 1], .85 * S / W.K); p.face("creepy")
			o.place = function(x, y, z, t) p.at(B.pos(x, y, z), math.pi) local sw = math.sin(t * 9 + z); p.arms(sw - .6, -sw - .6) end
			o.show = function(on) p.model.Parent = on and F or nil end
		else
			local m
			if kind == "barrier" then m = makeBarrier() elseif kind == "bar" then m = makeBar() elseif kind == "table" then m = makeTable()
			else m = W.tri(F, .32 * S, .12 * S, Color3.fromRGB(255, 205, 120)) end
			local base = m:GetPivot().Position
			if kind ~= "coin" then local c = Instance.new("Part"); c.Anchored = true; c.Transparency = 1; c.CanCollide = false; c.CanQuery = false; c.Size = Vector3.one * .1; c.CFrame = CFrame.new(B.pos(0, 0, 0)); c.Parent = m; m.PrimaryPart = c end
			m.Parent = F
			o.spin = 0
			o.place = function(x, y, z) if kind == "coin" then m:PivotTo(CFrame.new(B.pos(x, y, z)) * CFrame.Angles(0, 0, o.spin)) else m:PivotTo(CFrame.new(B.pos(x, y, z))) end end
			o.show = function(on) m.Parent = on and F or nil end
		end
		table.insert(pools[kind], o)
		return o
	end

	-- state, as on the website
	local mode, speed, dist, coins, lane, x, y, vy, slide, nextRow, deadT, t = "menu", 14, 0, 0, 2, 0, 0, 0, 0, -40, 0, 0
	local best, totalCoins = LS.get("bj_run_best", 0), LS.get("bj_run_coins", 0)
	local objs = {}
	local function spawnRow(z)
		local free = math.random(1, 3)
		local types = {}
		for l = 1, 3 do
			if l == free then types[l] = math.random() < .5 and "coin" or false
			else
				local q = math.random()
				types[l] = q < .25 and "barrier" or q < .45 and "bar" or q < .65 and (dist > 300 and "crew" or "table") or q < .78 and "table" or q < .9 and "coin" or false
			end
		end
		for l = 1, 3 do
			local ty = types[l]
			if ty == "coin" then for k = 0, 3 do local o = get("coin"); o.lane = l; o.z = z - k * 1.6; o.y = 1; table.insert(objs, o) end
			elseif ty then local o = get(ty); o.lane = l; o.z = z; o.y = 0; table.insert(objs, o) end
		end
	end
	local function clearObjs() for _, o in ipairs(objs) do o.active = false; o.show(false) end objs = {} end

	-- HUD (#score, #cbox, #spd)
	local hud = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 29 }, gui); j:add(hud)
	local scoreL = W.hudText(hud, 52, { Position = UDim2.new(.03, 0, 0, 70), TextXAlignment = Enum.TextXAlignment.Left })
	local cbox = UI.new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(.97, 0, 0, 70), Size = UDim2.fromOffset(160, 36), BackgroundTransparency = 1, ZIndex = 30 }, hud)
	UI.new("ImageLabel", { Image = "rbxassetid://" .. Art.PAC.slice, BackgroundTransparency = 1, Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -110, 0, 2), ZIndex = 30 }, cbox)
	local coinL = W.hudText(cbox, 30, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(74, 36), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Color3.fromRGB(255, 211, 107) })
	local spdL = UI.label(hud, "", 16, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(.97, 0, .97, 0), Size = UDim2.fromOffset(200, 24), TextXAlignment = Enum.TextXAlignment.Right, FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), ZIndex = 30, TextStrokeTransparency = .3 })

	local card
	local start
	local function showMenu()
		if card then card:Destroy() end
		card = W.card(gui, ctx, { title = "JOHN RUN", text = "Big John is chasing you through the pizzeria. Swipe or use the arrow keys: left and right to change lane, up to jump, down to slide.",
			buttons = { { "Run!", function() start() end, go = true }, { "Big John home", function() ctx.back() end, newRow = true } },
			small = best > 0 and ("Best " .. best .. " · " .. totalCoins .. " pizza slices collected") or nil })
		j:add(card)
	end
	local function reset()
		clearObjs(); speed = 14; dist = 0; coins = 0; lane = 2; x = 0; y = 0; vy = 0; slide = 0; deadT = 0; chaserZ = 12
		for z = -30, -99, -14 do spawnRow(z) end
		nextRow = -100
	end
	function start()
		reset(); mode = "play"; tone(523, 523, .1); tone(784, 784, .15, "square", .08, .1)
		if card then card:Destroy(); card = nil end
		hud.Visible = true
	end
	local function crash(what)
		if mode ~= "play" then return end
		mode = "dead"; deadT = 0; W.rumble(.9, .4); noise(.4, .35, 800); tone(300, 60, .6, "sawtooth", .12)
		local score = math.floor(dist) + coins * 10
		totalCoins += coins; LS.set("bj_run_coins", totalCoins)
		local nb = score > best
		if nb then best = score; LS.set("bj_run_best", best); Z.best("JohnRun", best) end
		task.delay(.9, function()
			if mode ~= "dead" then return end
			hud.Visible = false
			if card then card:Destroy() end
			card = W.card(gui, ctx, { title = nb and "New best!" or "Caught!", h2 = true,
				text = what .. "\nScore <b>" .. score .. "</b> · " .. math.floor(dist) .. " m · " .. coins .. " pizza slices\nBest " .. best,
				buttons = { { "Run again", function() start() end, go = true }, { "Big John home", function() ctx.back() end } } })
			j:add(card)
		end)
	end
	local function act(a)
		if mode ~= "play" then
			if (a == "tap" or a == "up") and mode == "dead" and deadT > 1.2 then start() end
			return
		end
		if a == "left" and lane > 1 then lane -= 1; tone(400, 500, .06, "triangle", .05)
		elseif a == "right" and lane < 3 then lane += 1; tone(400, 500, .06, "triangle", .05)
		elseif a == "up" and y < .05 then vy = 11; slide = 0; tone(300, 700, .15, "triangle", .07)
		elseif a == "down" then slide = .8; if y > 0 then vy = -18 end tone(500, 200, .12, "sine", .07) end
	end
	W.swipes(j, act)
	local KM = { arrowleft = "left", a = "left", arrowright = "right", d = "right", arrowup = "up", w = "up", [" "] = "up", arrowdown = "down", s = "down" }
	W.keys(j, function(k) if KM[k] then act(KM[k]) end end)
	local flick = 0

	W.loop(j, function(dt)
		t += dt
		-- controller stick flicks count as swipes
		local sf, sr = W.stick()
		local dir = math.abs(sr) > .6 and (sr > 0 and "right" or "left") or math.abs(sf) > .6 and (sf > 0 and "up" or "down") or nil
		if dir and flick == 0 then act(dir); flick = 1 elseif not dir then flick = 0 end

		local run = mode == "play" and speed or mode == "menu" and 8 or 0
		if mode == "play" then speed = math.min(34, speed + dt * .35); dist += speed * dt end
		-- scroll the world toward the camera
		for _, s in ipairs(segs) do s.z += run * dt; if s.z > SEG then s.z -= NSEG * SEG end placeSeg(s) end
		if mode == "play" then
			nextRow += run * dt
			local gap = 11 + math.random() * 6 + speed * .12
			while nextRow - gap > -112 do nextRow -= gap; spawnRow(nextRow); gap = 11 + math.random() * 6 + speed * .12 end
		end
		local keep = {}
		for _, o in ipairs(objs) do
			o.z += run * dt
			if o.type == "coin" then o.spin += dt * 4; o.place(LANES[o.lane], o.y + math.sin(t * 4 + o.z) * .1, o.z)
			else o.place(LANES[o.lane], 0, o.z, t) end
			if o.z > 12 then o.active = false; o.show(false) else table.insert(keep, o) end
		end
		objs = keep
		-- player movement
		x += (LANES[lane] - x) * math.min(1, dt * 14); vy -= 30 * dt; y = math.max(0, y + vy * dt); if y == 0 then vy = math.max(0, vy) end
		slide = math.max(0, slide - dt)
		local sw = mode == "dead" and 0 or math.sin(t * speed * .7)
		local bob = (y == 0 and mode == "play" and slide == 0) and math.abs(sw) * .12 or 0
		me.set(B.pos(x, y + bob, 0), math.pi, Vector3.new(0, 0, -run * S))
		me.arms(sw * .9 - .2, -sw * .9 - .2)
		if mode == "dead" then deadT += dt; me.lean(-math.min(1.3, deadT * 3)) else me.lean(slide > 0 and .9 or 0) end
		-- collisions
		if mode == "play" then
			for _, o in ipairs(objs) do
				if math.abs(o.z) <= .7 then
					local myLane = math.floor((x + 2.3) / 2.3 + .5) + 1
					if o.lane == myLane and o.active then
						if o.type == "coin" then if math.abs(o.y - (y + 1)) < 1.4 then coins += 1; o.active = false; o.show(false); tone(880, 1320, .08, "triangle", .06) end
						elseif o.type == "barrier" then if y < .75 then crash("You tripped over a barrier.") end
						elseif o.type == "bar" then if slide <= 0 then crash("You hit a bar. Slide under those.") end
						else crash(o.type == "crew" and "You ran straight into the crew." or "You ran into a pizza table.") end
					end
				end
			end
		end
		-- Big John chases you
		chaserX += (x - chaserX) * dt * 2
		chaserZ += ((mode == "dead" and 1.6 or 11) - chaserZ) * dt * (mode == "dead" and 3 or 1.5)
		local csw = math.sin(t * 9)
		chaser.at(B.pos(chaserX, math.abs(csw) * .15, chaserZ), math.pi); chaser.arms(csw - .6, -csw - .6)
		-- camera
		local cx = x * .55
		C.look(B.pos(cx, 3.6 + y * .3, 6.5), B.pos(cx * .6, 1.4, -6))
		if mode == "play" then scoreL.Text = tostring(math.floor(dist) + coins * 10); coinL.Text = tostring(coins); spdL.Text = math.floor(speed * 3.6 + .5) .. " km/h" end
	end)
	showMenu()
	-- like the website's window.__run, for testing
	return { stop = function() j:clean() end, debug = { start = function() start() end, act = act, state = function() return { mode = mode, dist = dist, coins = coins, lane = lane, objs = #objs, y = y } end } }
end
