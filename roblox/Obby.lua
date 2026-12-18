-- John's Obby: a line-by-line port of the website's obby/obby.js. The course, the player physics (box collisions,
-- gravity 30, jump 11.5, 120 Hz steps), the camera and the lights are the website's. Everyone builds the same course
-- in the same place on their own computer, so you still see the other players running it.
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local Z = require(BJ:WaitForChild("Zone"))
local W = require(BJ:WaitForChild("Web3D"))
local Snd = require(BJ:WaitForChild("Snd"))
local tone, noise = Snd.tone, Snd.noise

return function(gui, ctx)
	local UI, LS = ctx.UI, ctx.LS
	local j = Z.janitor()
	ctx.lock(true)
	local S = W.K / .6 -- the website draws your John at 0.6 scale
	local O = Vector3.new(0, 900, -3000) -- shared spot, so players on the obby see each other
	local F = Instance.new("Folder"); F.Name = "ObbyCourse"; F.Parent = workspace; j:add(F)
	local B = W.builder(F, O, S)
	W.lights(j, { sky = "obby", fog = { 0xbfe3ff, 60, 160 }, S = S, hemi = { 0xffffff, 0x88aa88, 1.2 }, sun = { 0xffffff, 1.4, Vector3.new(30, 60, 20) } })
	local C = W.camera(j, 65)
	local rng = Random.new(20261217) -- same random course and clouds for everyone
	local function now() return workspace:GetServerTimeNow() end

	local COLS = { 0x2f6fd6, 0x3ddc84, 0xf5c518, 0xff8a2a, 0xb04fe0, 0x35c9f0, 0xe0569b }
	local solids, killers, spinners, pads, checks = {}, {}, {}, {}, {}
	local ci = 0
	local function box(x, y, z, w, h, d, opt)
		opt = opt or {}
		local col = opt.col
		if not col then col = COLS[ci % #COLS + 1]; ci += 1 end
		local m
		if opt.lava then m = B.box(x, y, z, w, h, d, 0xff3b1f, { Material = Enum.Material.Neon })
		else
			m = B.box(x, y, z, w, h, d, col); B.tex(m, "obby_stud", Enum.NormalId:GetEnumItems(), nil, { Color3 = m.Color })
			-- three.js repeats the stud texture once every 2 units
			for _, t in ipairs(m:GetChildren()) do if t:IsA("Texture") then t.StudsPerTileU = 2 * S; t.StudsPerTileV = 2 * S end end
		end
		local b = { m = m, x = x, y = y, z = z, w = w, h = h, d = d, ox = x, oy = y, oz = z, dx = 0, dy = 0, move = opt.move, fade = opt.fade, lava = opt.lava }
		if opt.lava then table.insert(killers, b) else table.insert(solids, b) end
		return b
	end
	local function spinner(x, y, z, len, speed)
		local bar = B.box(x, y, z, len, .5, .5, Color3.fromRGB(255, 75, 40))
		B.cyl(x, y - .4, z, .35, 1.2, 0x444444)
		table.insert(spinners, { bar = bar, x = x, y = y, z = z, len = len, speed = speed, a = 0 })
	end
	local function pad(x, y, z)
		local m = B.cyl(x, y + .12, z, .9, .25, Color3.fromRGB(255, 240, 110))
		table.insert(pads, { x = x, y = y, z = z, m = m })
	end
	local function checkpoint(x, y, z, n)
		local b = box(x, y, z, 5, 1, 5, { col = 0x2bb24c })
		local fx, fy, fz = x + 1.8, y + .5, z - 1.8
		B.cyl(fx, fy + 1.5, fz, .08, 3, 0xdddddd)
		local flag = B.box(fx + .6, fy + 2.6, fz, 1.2, .8, .02, 0xff3b5c)
		table.insert(checks, { x = x, y = y + .5, z = z, n = n, b = b, flag = flag })
	end
	-- build the course along -z (same numbers as the website)
	local Zc, Y = 0, 0
	checkpoint(0, 0, 0, 0); Zc = -5
	local function stage(n, build) build(); checkpoint(0, Y, Zc - 3, n); Zc -= 6 end
	stage(1, function() for _ = 0, 3 do Zc -= 4; box(0, Y, Zc, 3, 1, 3) end Zc -= 2 end)
	stage(2, function() for _, g in ipairs({ 4.5, 5, 5.5, 6 }) do Zc -= g; box((rng:NextNumber() - .5) * 2, Y, Zc, 2.6, 1, 2.6) end Zc -= 2 end)
	stage(3, function() Zc -= 3; box(0, Y - .4, Zc - 9, 8, .4, 20, { lava = true }); for i = 0, 5 do Zc -= 3; box(((i % 2) * 2 - 1) * 1.6, Y, Zc, 2, 1, 2) end Zc -= 4 end)
	stage(4, function() for i = 0, 2 do Zc -= 5.5; box(0, Y, Zc, 3, 1, 3, { move = { ax = "x", amp = 3, sp = .9 + i * .25, ph = i } }) end Zc -= 3 end)
	stage(5, function() Zc -= 4; box(0, Y, Zc - 6, 6, 1, 14); spinner(0, Y + 1.1, Zc - 3, 6, 1.6); spinner(0, Y + 1.1, Zc - 9, 6, -2); Zc -= 13 end)
	stage(6, function() Zc -= 4; box(0, Y, Zc, 4, 1, 4); pad(0, Y + .5, Zc); Y += 5; Zc -= 5; box(0, Y, Zc, 4, 1, 4); pad(0, Y + .5, Zc); Y += 5; Zc -= 5; box(0, Y, Zc, 4, 1, 4); Zc -= 2 end)
	stage(7, function() Zc -= 3; box(0, Y, Zc - 5, .8, 1, 10); Zc -= 10.4; box(2, Y, Zc, 4.8, 1, .8); box(4, Y, Zc - 5, .8, 1, 10); Zc -= 10.4; box(2, Y, Zc, 4.8, 1, .8); box(0, Y, Zc - 4, .8, 1, 8); Zc -= 9 end)
	stage(8, function() for i = 0, 5 do Zc -= 3.6; box(((i % 3) - 1) * 1.8, Y, Zc, 2.4, 1, 2.4, { fade = true, col = 0xf0f0f0 }) end Zc -= 2 end)
	stage(9, function() for i = 0, 6 do Zc -= 3; Y += 1.4; box(i % 2 == 1 and 2 or -2, Y, Zc, 2.4, 1, 2.4) end Zc -= 2 end)
	stage(10, function() Zc -= 4; box(0, Y, Zc - 8, 7, 1, 18); spinner(0, Y + 1.1, Zc - 3, 7, 2); spinner(0, Y + 1.1, Zc - 8, 7, -2.4); spinner(0, Y + 1.1, Zc - 13, 7, 2.8); Zc -= 17 end)
	stage(11, function() for i = 0, 3 do Zc -= 4.6; box(0, Y + .6, Zc, 3.4, 1, 3.4, { move = { ax = "y", amp = 1.2, sp = 1, ph = -i * .9 } }) end Zc -= 3 end)
	stage(12, function() Zc -= 3; box(0, Y - .4, Zc - 10, 9, .4, 22, { lava = true }); for i = 0, 2 do Zc -= 6.5; box(0, Y, Zc, 2.8, 1, 2.8, { move = { ax = "x", amp = 2.8, sp = 1.3, ph = i * 2 } }) end Zc -= 5 end)
	stage(13, function() Zc -= 4; box(0, Y, Zc, 3, 1, 3); pad(0, Y + .5, Zc); Y += 5; Zc -= 4.5; box(0, Y, Zc, 2.4, 1, 2.4, { fade = true, col = 0xf0f0f0 }); Zc -= 4; box(-2, Y + 1, Zc, 2.4, 1, 2.4); Y += 1; pad(-2, Y + .5, Zc); Y += 5; Zc -= 4.5; box(0, Y, Zc, 3, 1, 3); Zc -= 2 end)
	stage(14, function() for _, g in ipairs({ 5.2, 6, 6.6 }) do Zc -= g; box(0, Y, Zc, 2.4, 1, 2.4) end Zc -= 2 end)
	Zc -= 4; box(0, Y, Zc, 2.2, 1, 2.2, { fade = true, col = 0xf0f0f0 }); Zc -= 4; box(0, Y, Zc - 4, 7, 1, 10); spinner(0, Y + 1.1, Zc - 4, 7, 3); Zc -= 12
	local endPlat = box(0, Y, Zc, 8, 1, 8, { col = 0xf5c518 })
	local trophyY, trophyZ = Y + .5, Zc
	local cup = B.cyl(0, trophyY + 1.6, trophyZ, .55, 1.1, Color3.fromRGB(255, 230, 110))
	B.box(0, trophyY + .9, trophyZ, .8, .8, .8, 0x8a5a34)
	local TOTAL = 14
	for _ = 1, 40 do -- clouds
		local cx, cy, cz = (rng:NextNumber() < .5 and -1 or 1) * (18 + rng:NextNumber() * 60), -10 + rng:NextNumber() * 40, 20 - rng:NextNumber() * (math.abs(Zc) + 60)
		for k = 0, 2 do local r = 2 + rng:NextNumber() * 2; B.ball(cx + k * 3, cy + rng:NextNumber(), cz + rng:NextNumber(), r, Color3.new(1, 1, 1)) end
	end

	-- player
	local me = W.body(j)
	local P = { x = 0, y = .5, z = 0, vx = 0, vy = 0, vz = 0, ground = nil, face = math.pi, rot = math.pi }
	local HW, HH = .32, 1.45
	local spawnP = { x = 0, y = .5, z = 0 }
	local stageN, deaths, timeT, mode, won, camYaw = 0, 0, 0, "menu", false, 0
	local best, saved = LS.get("bj_obby_best", nil), LS.get("bj_obby_save", nil)
	local input = { f = 0, r = 0, jump = false }
	local camPos = B.pos(0, 8, 14)

	-- HUD
	local hud = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 29 }, gui); j:add(hud)
	local stageL = W.hudText(hud, 26, { Position = UDim2.new(0, 16, 0, 66), TextXAlignment = Enum.TextXAlignment.Left })
	local timerL = W.hudText(hud, 26, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 66), TextXAlignment = Enum.TextXAlignment.Right })
	local deathL = W.hudText(hud, 16, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 98), TextXAlignment = Enum.TextXAlignment.Right })
	local msg = W.hudText(gui, 40, { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .3), Size = UDim2.new(1, 0, 0, 50), Visible = false, ZIndex = 35 }); j:add(msg)
	local function hbtn(text, x, fn)
		local b = UI.new("TextButton", { Text = text, FontFace = UI.H, TextSize = 15, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .5, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, x, 0, 126), Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 31 }, hud)
		UI.corner(b, 12); UI.pad(b, 0, 14); UI.stroke(b, Color3.new(1, 1, 1), 2).Transparency = .5
		b.Activated:Connect(fn)
	end
	local flashN = 0
	local function flash(t) flashN += 1; local my = flashN; msg.Text = t; msg.Visible = true; task.delay(1.3, function() if flashN == my then msg.Visible = false end end) end
	local function fmt(t) local m = math.floor(t / 60) return string.format("%d:%04.1f", m, t - m * 60) end

	local function respawn() P.x, P.y, P.z = spawnP.x, spawnP.y, spawnP.z; P.vx, P.vy, P.vz = 0, 0, 0; P.ground = nil; camYaw = 0 end
	local function die(why) deaths += 1; W.rumble(.6, .25); noise(.25, .25, 900); tone(400, 120, .35, "sawtooth", .08); flash(why); respawn() end
	local function ov(a1, a2, b1, b2) return a1 < b2 and a2 > b1 end
	local function hits(b, px, py, pz)
		if b.fade and b.gone then return false end
		return ov(px - HW, px + HW, b.x - b.w / 2, b.x + b.w / 2) and ov(py, py + HH, b.y - b.h / 2, b.y + b.h / 2) and ov(pz - HW, pz + HW, b.z - b.d / 2, b.z + b.d / 2)
	end
	local function setAlpha(b, a) b.m.Transparency = a; for _, t in ipairs(b.m:GetChildren()) do if t:IsA("Texture") then t.Transparency = a end end end
	local card, win, showMenu
	local function step(dt)
		local tt = now()
		for _, b in ipairs(solids) do
			if b.move then
				local v = math.sin(tt * b.move.sp + b.move.ph) * b.move.amp
				local nx = b.move.ax == "x" and b.ox + v or b.ox
				local ny = b.move.ax == "y" and b.oy + v or b.oy
				b.dx = nx - b.x; b.dy = ny - b.y; b.x = nx; b.y = ny
			end
			if b.fade then
				if b.touchT and not b.gone then b.touchT += dt; setAlpha(b, 1 - math.max(.2, 1 - b.touchT / .7)); if b.touchT > .7 then b.gone = true; setAlpha(b, 1); b.backT = 2.5 end end
				if b.gone then b.backT -= dt; if b.backT <= 0 then b.gone = false; setAlpha(b, 0); b.touchT = nil end end
			end
		end
		if P.ground and P.ground.move then P.x += P.ground.dx; P.y += P.ground.dy end
		local sp, fwd, rt = 7.2, input.f, input.r
		local len = math.sqrt(fwd * fwd + rt * rt); local mag = math.min(1, len); if len == 0 then len = 1 end
		local sx, cz = math.sin(camYaw), math.cos(camYaw)
		local wx = (-fwd * sx + rt * cz) / len * mag
		local wz = (-fwd * cz - rt * sx) / len * mag
		local acc = P.ground and 14 or 6
		P.vx += (wx * sp - P.vx) * math.min(1, acc * dt); P.vz += (wz * sp - P.vz) * math.min(1, acc * dt)
		if math.sqrt(wx * wx + wz * wz) > .1 then P.face = math.atan2(wx, wz) end
		if input.jump and P.ground then P.vy = 11.5; P.ground = nil; tone(300, 600, .1, "triangle", .05) end
		local wasGround = P.ground
		P.vy -= 30 * dt; if P.vy < -30 then P.vy = -30 end
		P.x += P.vx * dt
		for _, b in ipairs(solids) do if hits(b, P.x, P.y + .35, P.z) then P.x = P.vx > 0 and b.x - b.w / 2 - HW - .001 or b.x + b.w / 2 + HW + .001; P.vx = 0 end end
		P.z += P.vz * dt
		for _, b in ipairs(solids) do if hits(b, P.x, P.y + .35, P.z) then P.z = P.vz > 0 and b.z - b.d / 2 - HW - .001 or b.z + b.d / 2 + HW + .001; P.vz = 0 end end
		wasGround = wasGround or P.ground; P.y += P.vy * dt; P.ground = nil
		for _, b in ipairs(solids) do
			if hits(b, P.x, P.y, P.z) then
				if P.vy <= 0 then P.y = b.y + b.h / 2; P.vy = 0; P.ground = b; if b.fade and b.touchT == nil then b.touchT = 0 end
				else P.y = b.y - b.h / 2 - HH - .001; P.vy = 0 end
			end
		end
		for _, k in ipairs(killers) do
			if ov(P.x - HW, P.x + HW, k.x - k.w / 2, k.x + k.w / 2) and ov(P.z - HW, P.z + HW, k.z - k.d / 2, k.z + k.d / 2) and P.y < k.y + k.h / 2 + .05 then return die("Lava!") end
		end
		for _, s in ipairs(spinners) do
			local lx = (P.x - s.x) * math.cos(s.a) - (P.z - s.z) * math.sin(s.a)
			local lz = (P.x - s.x) * math.sin(s.a) + (P.z - s.z) * math.cos(s.a)
			if math.abs(lx) < s.len / 2 + HW and math.abs(lz) < .25 + HW and ov(P.y, P.y + HH, s.y - .25, s.y + .25) then
				local push = (s.speed > 0 and 1 or -1) * 9; P.vx = -math.sin(s.a) * push; P.vz = -math.cos(s.a) * push; P.vy = 7; tone(200, 100, .2, "square", .06)
			end
		end
		for _, p in ipairs(pads) do
			if P.ground and math.sqrt((P.x - p.x) ^ 2 + (P.z - p.z) ^ 2) < .95 and math.abs(P.y - p.y) < .3 then P.vy = 20; P.ground = nil; tone(300, 1200, .25, "square", .06) end
		end
		for _, c in ipairs(checks) do
			if c.n > stageN and P.ground == c.b then
				stageN = c.n; spawnP = { x = c.x, y = c.y, z = c.z }; c.flag.Color = W.hex(0x2bdc5c); tone(523, 523, .1, "triangle", .07); tone(784, 784, .15, "triangle", .07, .1); flash("Stage " .. stageN .. " done!")
				LS.set("bj_obby_save", { stageN = stageN, spawn = spawnP, deaths = deaths, timeT = timeT })
			end
		end
		if P.y < spawnP.y - 16 then return die("You fell!") end
		if not won and P.ground == endPlat then win() end
	end

	function win()
		won = true; mode = "won"; for i, f in ipairs({ 523, 659, 784, 1047, 1319 }) do tone(f, f, .3, "triangle", .08, (i - 1) * .12) end
		if best == nil or timeT < best then best = timeT; LS.set("bj_obby_best", best); Z.best("Obby", best, true) end
		LS.set("bj_obby_save", nil)
		hud.Visible = false
		if card then card:Destroy() end
		card = W.card(gui, ctx, { title = "You did it!", h2 = true, text = "Time <b>" .. fmt(timeT) .. "</b> · " .. deaths .. " falls\nBest " .. fmt(best),
			buttons = { { "Play again", function() showMenu() end, go = true }, { "Big John home", function() ctx.back() end } } })
		j:add(card)
	end
	local function start(fromSave)
		won = false
		if fromSave and saved then
			stageN = saved.stageN; spawnP = saved.spawn; deaths = saved.deaths; timeT = saved.timeT
			for _, c in ipairs(checks) do if c.n <= stageN then c.flag.Color = W.hex(0x2bdc5c) end end
		else
			stageN = 0; spawnP = { x = 0, y = .5, z = 0 }; deaths = 0; timeT = 0
			for _, c in ipairs(checks) do c.flag.Color = W.hex(0xff3b5c) end
		end
		respawn(); mode = "play"
		if card then card:Destroy(); card = nil end
		hud.Visible = true
	end
	function showMenu()
		mode = "menu"; saved = LS.get("bj_obby_save", nil); hud.Visible = false
		if card then card:Destroy() end
		local buttons = { { "Play", function() LS.set("bj_obby_save", nil); saved = nil; start(false) end, go = true } }
		if saved then table.insert(buttons, { "Continue from stage " .. saved.stageN, function() start(true) end, go = true }) end
		table.insert(buttons, { "Big John home", function() ctx.back() end, newRow = true })
		card = W.card(gui, ctx, { title = "JOHN'S OBBY", text = "Get your John to the golden trophy. 14 stages: jumps, lava, spinning bars, jump pads, moving and vanishing blocks. Green pads are checkpoints.",
			buttons = buttons, small = best and ("Best time " .. fmt(best)) or nil })
		j:add(card)
	end
	hbtn("Menu", -16, function() showMenu() end)
	hbtn("Respawn", -100, function() if mode == "play" then die("Back to the checkpoint") end end)

	W.keys(j, function(k) if k == "escape" and mode == "play" then showMenu() elseif k == "r" and mode == "play" then die("Back to the checkpoint") end end)
	W.touchPad(j, gui, { { "JUMP", " " } })
	local drag = W.drag(j)
	local t0 = os.clock()
	W.loop(j, function(dt)
		local ts = (os.clock() - t0) * 1000
		if mode == "play" then
			local sf, sr = W.stick()
			input.f = (W.held("w") or W.held("arrowup")) and 1 or (W.held("s") or W.held("arrowdown")) and -1 or 0
			input.r = (W.held("d") and 1 or 0) - (W.held("a") and 1 or 0)
			if sf ~= 0 or sr ~= 0 then input.f, input.r = sf, sr end
			if W.held("arrowleft") then camYaw += .04 end
			if W.held("arrowright") then camYaw -= .04 end
			local rx = W.rstick(); camYaw -= rx * .05
			camYaw -= drag() * .008
			input.jump = W.held(" ")
			local n = math.ceil(dt / (1 / 120))
			for _ = 1, n do step(dt / n) end
			timeT += dt
			stageL.Text = ("Stage %d/%d"):format(stageN, TOTAL); timerL.Text = fmt(timeT); deathL.Text = deaths .. " falls"
		else
			drag()
			local tt = now()
			for _, b in ipairs(solids) do if b.move then local v = math.sin(tt * b.move.sp + b.move.ph) * b.move.amp; b.x = b.move.ax == "x" and b.ox + v or b.ox; b.y = b.move.ax == "y" and b.oy + v or b.oy end end
		end
		for _, b in ipairs(solids) do if b.move then b.m.CFrame = CFrame.new(B.pos(b.x, b.y, b.z)) end end
		local tt = now()
		for _, s in ipairs(spinners) do s.a = tt * s.speed; s.bar.CFrame = CFrame.new(B.pos(s.x, s.y, s.z)) * CFrame.Angles(0, s.a, 0) end
		cup.CFrame = CFrame.new(B.pos(0, trophyY + 1.6, trophyZ)) * CFrame.Angles(0, tt, 0) * CFrame.Angles(0, 0, math.pi / 2)
		local d = P.face - P.rot
		while d > math.pi do d -= 2 * math.pi end
		while d < -math.pi do d += 2 * math.pi end
		P.rot += d * math.min(1, dt * 12)
		local moving = math.sqrt(P.vx ^ 2 + P.vz ^ 2) > 1 and P.ground
		local sw = moving and math.sin(ts / 90) or 0
		me.set(B.pos(P.x, P.y, P.z), P.rot, Vector3.new(P.vx, P.vy, P.vz) * S)
		if P.ground then me.arms(sw * .8, -sw * .8) else me.arms(-2.6, -2.6) end
		if mode == "menu" then
			local a = os.clock() * .15
			C.look(B.pos(math.sin(a) * 14, 8, math.cos(a) * 14), B.pos(0, 1, -4))
		else
			local tx, tz, ty = P.x + math.sin(camYaw) * 8.5, P.z + math.cos(camYaw) * 8.5, P.y + 4.6
			camPos = camPos:Lerp(B.pos(tx, ty, tz), math.min(1, dt * 8))
			C.look(camPos, B.pos(P.x, P.y + 1.4, P.z))
		end
	end, .033)
	showMenu()
	-- like the website's window.__obby, for testing
	return { stop = function() j:clean() end, debug = { P = P, input = input, start = start, state = function() return { mode = mode, stageN = stageN, deaths = deaths } end } }
end
