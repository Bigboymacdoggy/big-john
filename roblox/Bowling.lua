-- Big John Bowling: a port of the website's bowling/bowl.js. Same alley, wood texture, pins wearing Big John's head,
-- same ball and pin physics (6 sub-steps), scoring, Big John's aim at three levels, his lines, and the swipe/keys controls.
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local UIS = game:GetService("UserInputService")
local Z = require(BJ:WaitForChild("Zone"))
local W = require(BJ:WaitForChild("Web3D"))
local Snd = require(BJ:WaitForChild("Snd"))
local tone, noise = Snd.tone, Snd.noise
local Art = require(BJ:WaitForChild("Art"))

return function(gui, ctx)
	local UI, LS = ctx.UI, ctx.LS
	local j = Z.janitor()
	local lastClack, rollNode = 0, nil
	local function clack(v) local t = os.clock(); if t - lastClack < .03 then return end lastClack = t; noise(.08, math.min(.35, .08 + v * .04), 3000); tone(900 + math.random() * 500, 300, .06, "triangle", .05) end
	local function rollSnd(on)
		if on and not rollNode and Snd.on then local s = Snd.buffer(2, nil, true); local f = Snd.filter("lowpass", 180); local g = Snd.gain(.25); Snd.connect(s, f, g); s:start(); rollNode = s end
		if not on and rollNode then rollNode:stop(); rollNode = nil end
	end
	j:add(function() rollSnd(false) end)
	ctx.lock(true)
	local S = 6.78 / 1.75 -- the website fits your John to 1.75 m tall; our John is 6.78 studs, so 1 m = 3.87 studs
	local O = Z.origin("Bowling")
	local F = Instance.new("Folder"); F.Name = "Bowling"; F.Parent = workspace; j:add(F)
	local B = W.builder(F, O, S)
	W.lights(j, { fog = { 0x14081c, 22, 45 }, S = S, hemi = { 0xfff2e0, 0x302040, 1.1 } })
	local C = W.camera(j, 55)
	local function plight(x, y, z, col, bright, range)
		local a = B.box(x, y, z, .05, .05, .05, 0, { Transparency = 1 })
		local l = Instance.new("PointLight"); l.Color = W.hex(col); l.Brightness = bright; l.Range = range * S; l.Shadows = false; l.Parent = a
	end
	plight(0, 3, -18, 0xffffff, 3, 12); plight(0, 3, -3, 0xffe0c0, 2, 14)

	-- the alley
	local LW, LEN = 1.05, 18.29
	local HALF, PIN_Z = LW / 2, -18.29
	local lane = B.box(0, -.025, -LEN / 2 - .3, LW, .05, LEN + 1.2, 0xffffff, { Reflectance = .05 }); B.tex(lane, "bowl_lane", { Enum.NormalId.Top })
	for _, s in ipairs({ -1, 1 }) do
		B.box(s * (HALF + .13), -.09, -LEN / 2 - .3, .26, .04, LEN + 1.2, 0x22222a)
		B.box(s * (HALF + .13), -.02, -LEN / 2 - .3, .26, .02, LEN + 1.2, 0x2a2a33, { Transparency = .2 })
		B.box(s * (HALF + .45), .2, -LEN / 2 - 1.3, .3, .5, LEN + 4, 0x3a1f4a)
		local nl = B.box(s * 1.9, -.025, -LEN / 2 - .3, LW, .05, LEN + 1.2, 0xbbbbbb); B.tex(nl, "bowl_lane", { Enum.NormalId.Top }, nil, { Color3 = W.hex(0xbbbbbb) })
	end
	local floor = B.box(0, -.035, 4.3, 30, .05, 10, 0x2a1238); B.tex(floor, "bowl_floor", { Enum.NormalId.Top }, { 30, 10 })
	B.box(0, 1.5, PIN_Z - 1.42, 12, 4, .05, 0x0c0610)
	B.box(0, 1.6, PIN_Z - .6, 6, 1.2, 1.2, 0x1d0d28)
	local sign = B.box(0, 1.6, PIN_Z + .02, 4.2, .9, .02, 0xffffff, { Transparency = 1 }); B.decal(sign, "bowl_sign", Enum.NormalId.Back)

	-- pins: white pins wearing Big John's head (stacked rings following the website's lathe profile)
	local PROF = { { 0, .04, .033 }, { .04, .12, .052 }, { .12, .2, .061 }, { .2, .25, .046 }, { .25, .31, .027 }, { .31, .33, .02 } }
	local function makePin()
		local m = Instance.new("Model"); m.Name = "Pin"
		local root = B.box(0, 0, 0, .02, .02, .02, 0, { Transparency = 1, Parent = m }); m.PrimaryPart = root
		for _, r in ipairs(PROF) do B.cyl(0, (r[1] + r[2]) / 2, 0, r[3], r[2] - r[1], 0xffffff, { Parent = m, Reflectance = .1 }) end
		B.cyl(0, .27, 0, .033, .02, 0xc8102e, { Parent = m })
		local h = B.box(0, .372, 0, .09, .09, .09, 0xc8102e, { Parent = m })
		B.decal(h, "rbxassetid://" .. Art.HEAD["#c8102e"], Enum.NormalId.Back)
		m.Parent = F
		return m
	end
	local PIN_SPOTS = {}
	do local sp = .3048 for r = 0, 3 do for i = 0, r do table.insert(PIN_SPOTS, { (i - r / 2) * sp, PIN_Z - r * sp * .866 }) end end end
	local pins = {}
	for _, s in ipairs(PIN_SPOTS) do table.insert(pins, { g = makePin(), hx = s[1], hz = s[2], x = s[1], z = s[2], vx = 0, vz = 0, down = false, tilt = 0, tdir = 0, gone = false, out = false }) end
	local RB, RP = .108, .062
	-- ball with three finger holes
	local ball = Instance.new("Model"); ball.Name = "Ball"; ball.Parent = F
	local bcore = B.ball(0, 0, 0, RB, 0xc8102e, { Parent = ball, Reflectance = .15 }); ball.PrimaryPart = bcore
	for _, ab in ipairs({ { .3, .5 }, { .45, .3 }, { .15, .3 } }) do
		local a, b = ab[1], ab[2]
		local n = Vector3.new(math.sin(a) * math.cos(b), math.cos(a), math.sin(a) * math.sin(b)).Unit
		local hole = Instance.new("Part"); hole.Shape = Enum.PartType.Cylinder; hole.Anchored = true; hole.CanCollide = false; hole.CanQuery = false
		hole.Size = Vector3.new(.005 * S, .028 * S, .028 * S); hole.Color = W.hex(0x111111)
		hole.CFrame = CFrame.lookAt(n * RB * S, n * 2 * S) * CFrame.Angles(0, math.pi / 2, 0); hole.Parent = ball
	end
	local ballRot = CFrame.new()
	local BL = { x = 0, z = -.3, vx = 0, vz = 0, spin = 0, rolling = false, gutter = false, done = false }
	local function placeBall() ball:PivotTo(CFrame.new(B.pos(BL.x, BL.gutter and .02 or RB, BL.z)) * ballRot) end

	-- bowlers
	local me = W.body(j)
	local bj = W.puppet(F, "bj", 1.9 / 1.75)
	local myCol = W.myLook().c

	-- state
	local players, cur, mode, phase, settleT, diff = {}, 1, "menu", "aim", 0, LS.get("bj_bowl_diff", 1)
	local aim = { x = 0, ang = 0, power = .7 }
	local function best() return LS.get("bj_bowl_best", 0) end
	local function newPlayer(name, bot) return { name = name, bot = bot, rolls = {} } end
	local function slice(t, i) local r = {} for k = i, #t do table.insert(r, t[k]) end return r end
	local function frameState(p)
		local f, i, r = 0, 1, p.rolls
		while f < 9 and i <= #r do
			if r[i] == 10 then i += 1; f += 1 elseif i + 1 <= #r then i += 2; f += 1 else return { frame = f, roll = 1, standing = 10 - r[i] } end
		end
		if f < 9 then return { frame = f, roll = 0, standing = 10 } end
		local t = slice(r, i)
		if #t == 0 then return { frame = 9, roll = 0, standing = 10 } end
		if #t == 1 then return { frame = 9, roll = 1, standing = t[1] == 10 and 10 or 10 - t[1] } end
		if #t == 2 then
			if t[1] == 10 then return { frame = 9, roll = 2, standing = t[2] == 10 and 10 or 10 - t[2] } end
			if t[1] + t[2] == 10 then return { frame = 9, roll = 2, standing = 10 } end
			return { frame = 10 }
		end
		return { frame = 10 }
	end
	local function score(p)
		local r, out, i, tot = p.rolls, {}, 1, 0
		for f = 1, 10 do
			if i > #r then out[f] = false
			elseif r[i] == 10 then if r[i + 2] == nil then out[f] = false; i += 1 else tot += 10 + r[i + 1] + r[i + 2]; out[f] = tot; i += 1 end
			elseif r[i + 1] == nil then out[f] = false; i += 1
			elseif r[i] + r[i + 1] == 10 then if r[i + 2] == nil then out[f] = false; i += 2 else tot += 10 + r[i + 2]; out[f] = tot; i += 2 end
			else tot += r[i] + r[i + 1]; out[f] = tot; i += 2 end
		end
		return out
	end
	local function marks(p)
		local r, m, i = p.rolls, {}, 1
		for f = 1, 9 do
			if i > #r then m[f] = { "", "" }
			elseif r[i] == 10 then m[f] = { "", "X" }; i += 1
			else
				local a, b = r[i], r[i + 1]
				m[f] = { a == 0 and "-" or tostring(a), b == nil and "" or a + b == 10 and "/" or b == 0 and "-" or tostring(b) }; i += 2
			end
		end
		local t, s = slice(r, i), {}
		for k = 1, #t do
			local v, prev = t[k], t[k - 1]
			local afterSpare = k == 3 and t[1] + t[2] == 10 and t[1] ~= 10
			if v == 10 and (k == 1 or prev == 10 or afterSpare) then table.insert(s, "X")
			elseif k > 1 and prev ~= 10 and not afterSpare and prev + v == 10 then table.insert(s, "/")
			else table.insert(s, v == 0 and "-" or tostring(v)) end
		end
		while #s < 3 do table.insert(s, "") end
		m[10] = s
		return m
	end

	-- HUD: score board, call, say bubble, hint, power bar, turn
	local hud = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 29 }, gui); j:add(hud)
	local board = UI.new("Frame", { Position = UDim2.new(.015, 0, 0, 64), Size = UDim2.new(.97, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 30 }, hud)
	UI.list(board, Enum.FillDirection.Vertical, 3, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local function drawBoard()
		for _, c in ipairs(board:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		for pi, p in ipairs(players) do
			local sc, mk, fs = score(p), marks(p), frameState(p)
			local last = 0; for f = 1, 10 do if sc[f] then last = sc[f] end end
			local row = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = Color3.fromRGB(10, 4, 16), BackgroundTransparency = .28, LayoutOrder = pi, ZIndex = 30 }, board)
			UI.corner(row, 8); local st = UI.stroke(row, UI.HI, 2); st.Transparency = (pi == cur and mode == "play") and 0 or 1
			-- grid: name 1.4fr, 9 x 1fr, 1.4fr, 1.2fr  (total 13 fr)
			local unit = 1 / 13
			UI.label(row, p.name, 14, { Size = UDim2.new(unit * 1.4, -8, 1, 0), Position = UDim2.fromOffset(6, 0), TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false, ZIndex = 31 })
			local x = 1.4
			for f = 1, 10 do
				local w = f == 10 and 1.4 or 1
				local fr = UI.new("Frame", { Position = UDim2.fromScale(x * unit, 0), Size = UDim2.fromScale(w * unit, 1), BackgroundColor3 = UI.HI, BackgroundTransparency = (fs.frame == f - 1 and pi == cur) and .82 or 1, ZIndex = 31 }, row)
				UI.new("Frame", { Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = .8, BorderSizePixel = 0, ZIndex = 32 }, fr)
				local n = #mk[f]
				for k, v in ipairs(mk[f]) do
					local cell = UI.label(fr, v, 13, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -(n - k) * 18, 0, 0), Size = UDim2.fromOffset(18, 20), TextColor3 = Color3.new(1, 1, 1), ZIndex = 32 })
					UI.new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = .85, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, cell)
				end
				UI.label(fr, sc[f] and tostring(sc[f]) or "", 13, { Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 20), TextColor3 = Color3.new(1, 1, 1), ZIndex = 32 })
				x += w
			end
			UI.label(row, tostring(last), 20, { Position = UDim2.fromScale(x * unit, 0), Size = UDim2.fromScale(1.2 * unit, 1), FontFace = UI.H, TextColor3 = UI.HI, ZIndex = 31 })
		end
	end
	local callL = W.hudText(hud, 64, { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .4), Size = UDim2.new(1, 0, 0, 70), TextTransparency = 1 })
	callL:FindFirstChildOfClass("UIStroke").Color = Color3.fromRGB(26, 10, 32)
	local sayL = UI.label(hud, "", 16, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(.97, 0, .86, 0), Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, TextTransparency = 1, TextColor3 = UI.RED, FontFace = UI.H, ZIndex = 31, TextWrapped = false })
	UI.corner(sayL, 14); UI.pad(sayL, 0, 12)
	local hint = UI.label(hud, "Drag sideways to line up, then swipe up to bowl", 13, { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, .91, 0), Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .5, TextColor3 = Color3.new(1, 1, 1), ZIndex = 31, TextWrapped = false })
	UI.corner(hint, 13); UI.pad(hint, 0, 10)
	local pwBox = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, .85, 0), Size = UDim2.fromOffset(300, 14), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .5, Visible = false, ClipsDescendants = true, ZIndex = 31 }, hud)
	UI.corner(pwBox, 8); UI.stroke(pwBox, Color3.new(1, 1, 1), 2)
	local pw = UI.new("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 32 }, pwBox)
	UI.new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, W.hex(0x3ddc84)), ColorSequenceKeypoint.new(.5, W.hex(0xffe14a)), ColorSequenceKeypoint.new(1, W.hex(0xff3b1f)) }) }, pw)
	local turnL = UI.label(hud, "", 16, { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, .97, 0), Size = UDim2.fromOffset(500, 24), FontFace = UI.H, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = .3, ZIndex = 31 })
	local callN = 0
	local function popCall(t)
		callN += 1; local my = callN
		callL.Text = t; callL.TextTransparency = 0; callL:FindFirstChildOfClass("UIStroke").Transparency = 0
		local sc = callL:FindFirstChildOfClass("UIScale") or UI.new("UIScale", {}, callL); sc.Scale = .6
		UI.tween(sc, .25, { Scale = 1.05 })
		task.delay(1, function() if my == callN then UI.tween(callL, .4, { TextTransparency = 1 }); UI.tween(callL:FindFirstChildOfClass("UIStroke"), .4, { Transparency = 1 }) end end)
	end
	local sayN = 0
	local function say(t) sayN += 1; local my = sayN; sayL.Text = t; UI.tween(sayL, .25, { TextTransparency = 0, BackgroundTransparency = 0 }); task.delay(2.2, function() if my == sayN then UI.tween(sayL, .25, { TextTransparency = 1, BackgroundTransparency = 1 }) end end) end

	local function resetPins(all)
		for _, p in ipairs(pins) do
			if all then p.gone = false; p.out = false; p.down = false end
			if p.down or p.out then p.gone = true end
			p.x = p.hx; p.z = p.hz; p.vx = 0; p.vz = 0; p.tilt = 0
			if all then p.down = false end
			p.g.Parent = (not p.gone) and F or nil
			p.g:PivotTo(CFrame.new(B.pos(p.x, 0, p.z)))
		end
	end
	local function resetBall()
		BL.x = aim.x; BL.z = -.3; BL.vx = 0; BL.vz = 0; BL.spin = 0; BL.rolling = false; BL.gutter = false; BL.done = false
		ballRot = CFrame.new(); placeBall(); ball.Parent = F
	end
	local startTurn, nextPlayer, gameOver
	local throwAt = 0
	local function throwBall(x, ang, power)
		if phase ~= "aim" then return end
		phase = "roll"; BL.x = x
		local sp = 5 + power * 5.5
		BL.vx = math.sin(ang) * sp; BL.vz = -math.cos(ang) * sp; BL.rolling = true
		hint.Visible = false; BL.spin = (math.random() - .5) * .3; throwAt = os.clock(); noise(.25, .15, 400); rollSnd(true)
	end
	local function botThrow()
		local wob = ({ .11, .06, .028 })[diff + 1]
		local pAim = .06 + (math.random() - .5) * .04
		local sx = (math.random() - .5) * .3
		local ang = math.atan2(pAim - sx, LEN) + (math.random() - .5) * wob * 2 * .055
		throwBall(sx, ang, .55 + math.random() * .35); aim.x = sx
	end
	function startTurn()
		local p = players[cur]; local fs = frameState(p)
		phase = "aim"; aim.x = 0; aim.ang = 0; resetBall()
		bcore.Color = p.bot and W.hex(0x111111) or Color3.fromHex(myCol)
		me.setHidden(p.bot); bj.show(p.bot)
		drawBoard()
		turnL.Text = p.name .. ": frame " .. (fs.frame + 1) .. ", ball " .. (fs.roll + 1); hint.Visible = not p.bot
		if p.bot then task.delay(1.1, function() if mode == "play" and players[cur] == p then botThrow() end end) end
	end
	local function knock(p, nx, nz) if p.down then return end p.down = true; p.tdir = math.atan2(nx, -nz) end
	local function showCall(n, fs)
		local p = players[cur]; local t
		if n == fs.standing and fs.standing == 10 then t = "STRIKE!" elseif n == fs.standing then t = "SPARE!" elseif n == 0 then t = BL.gutter and "Gutter ball" or "Missed" else t = n .. (n == 1 and " pin" or " pins") end
		popCall(t)
		if t == "STRIKE!" then W.rumble(.6, .4); for i, f in ipairs({ 523, 659, 784, 1047 }) do tone(f, f, .25, "square", .07, (i - 1) * .09) end elseif t == "SPARE!" then for i, f in ipairs({ 523, 784 }) do tone(f, f, .2, "triangle", .07, (i - 1) * .1) end end
		if t == "STRIKE!" then if p.bot then say(({ "Too easy.", "Big John strikes.", "Watch and learn." })[math.random(1, 3)]) end
		elseif n == 0 and p.bot then say("That did not happen.")
		elseif n == 0 and not p.bot and #players > 1 then say(math.random() < .5 and "Gutter." or "Bold choice.") end
	end
	local function physics(dt)
		if BL.rolling then
			BL.vx += BL.spin * dt; BL.x += BL.vx * dt; BL.z += BL.vz * dt
			if not BL.gutter and math.abs(BL.x) > HALF - .02 and BL.z > PIN_Z + .2 then BL.gutter = true; BL.vx = 0; tone(150, 60, .4, "sawtooth", .04) end
			if BL.gutter then BL.x = (BL.x > 0 and 1 or -1) * (HALF + .12) end
			ballRot = CFrame.Angles(-BL.vz * dt / RB, 0, 0) * ballRot
			if BL.z < PIN_Z - 1.3 or math.abs(BL.x) > HALF + .4 then BL.rolling = false; ball.Parent = nil; rollSnd(false); settleT = 0; phase = "settle" end
		end
		for _, p in ipairs(pins) do
			if not (p.gone or p.out) and BL.rolling and not BL.gutter then
				local dx, dz = p.x - BL.x, p.z - BL.z; local d = math.sqrt(dx * dx + dz * dz)
				if d < RB + RP then
					local nx, nz = dx / d, dz / d
					local rel = (BL.vx - p.vx) * nx + (BL.vz - p.vz) * nz
					if rel > 0 then local jj = rel * 1.6; p.vx += nx * jj + (math.random() - .5) * .6; p.vz += nz * jj; BL.vx -= nx * jj * .18; BL.vz -= nz * jj * .18; knock(p, nx, nz); clack(rel) end
					p.x = BL.x + nx * (RB + RP); p.z = BL.z + nz * (RB + RP)
				end
			end
		end
		for a = 1, #pins do for b = a + 1, #pins do
			local p, q = pins[a], pins[b]
			if not (p.gone or q.gone or p.out or q.out) then
				local reach = (p.down or q.down) and RP * 2.6 or RP * 2
				local dx, dz = q.x - p.x, q.z - p.z; local d = math.sqrt(dx * dx + dz * dz); if d == 0 then d = .001 end
				if d < reach then
					local nx, nz = dx / d, dz / d
					local rel = (p.vx - q.vx) * nx + (p.vz - q.vz) * nz
					if rel > .15 then
						local jj = rel * .85; p.vx -= nx * jj; p.vz -= nz * jj; q.vx += nx * jj; q.vz += nz * jj
						if not q.down then knock(q, nx, nz) end
						if not p.down then knock(p, -nx, -nz) end
						clack(rel)
					end
				end
			end
		end end
		for _, p in ipairs(pins) do
			if not (p.gone or p.out) then
				p.x += p.vx * dt; p.z += p.vz * dt
				local fr = p.down and 2.2 or 6
				p.vx *= math.max(0, 1 - fr * dt); p.vz *= math.max(0, 1 - fr * dt)
				if p.down then p.tilt = math.min(math.pi / 2, p.tilt + dt * 9) end
				if math.abs(p.x) > HALF + .05 or p.z < PIN_Z - 1.2 or p.z > PIN_Z + 1.2 then p.out = true; p.down = true; p.g.Parent = nil end
			end
		end
	end
	local function drawPins()
		for _, p in ipairs(pins) do
			if p.g.Parent then
				local cf = CFrame.new(B.pos(p.x, p.down and math.sin(p.tilt) * .055 or 0, p.z))
				if p.down then cf = cf * CFrame.fromAxisAngle(Vector3.new(math.cos(p.tdir), 0, -math.sin(p.tdir)), -p.tilt) end
				p.g:PivotTo(cf)
			end
		end
	end
	local function settleCheck(dt)
		settleT += dt
		local moving = false
		for _, p in ipairs(pins) do if not p.gone and not p.out and math.sqrt(p.vx ^ 2 + p.vz ^ 2) > .05 then moving = true end end
		if settleT > 1.2 and (not moving or settleT > 4) then
			local p = players[cur]; local fs = frameState(p)
			local downNow = 0; for _, q in ipairs(pins) do if not q.gone and q.down then downNow += 1 end end
			table.insert(p.rolls, downNow); showCall(downNow, fs)
			local after = frameState(p)
			local sameFrame = after.frame == fs.frame and after.frame < 10
			phase = "wait"
			if sameFrame and after.standing < 10 then resetPins(false); task.delay(1.3, function() if mode == "play" then startTurn() end end)
			else resetPins(true); task.delay(1.5, function() if mode == "play" then nextPlayer() end end) end
			drawBoard()
		end
	end
	local card, showMenu
	function nextPlayer()
		local allDone = true
		for _, p in ipairs(players) do if frameState(p).frame < 10 then allDone = false end end
		if allDone then return gameOver() end
		local n = cur
		for _ = 1, #players do n = n % #players + 1; if frameState(players[n]).frame < 10 then break end end
		cur = n; startTurn()
	end
	local function start(vs)
		players = { newPlayer(game:GetService("Players").LocalPlayer.DisplayName, false) }
		if vs then table.insert(players, newPlayer("Big John", true)) end
		cur = 1; mode = "play"; resetPins(true)
		if card then card:Destroy(); card = nil end
		hud.Visible = true; startTurn()
	end
	function gameOver()
		mode = "over"; drawBoard()
		local sc = {}; for i, p in ipairs(players) do sc[i] = score(p)[10] or 0 end
		local mine = sc[1]
		if mine > best() then LS.set("bj_bowl_best", mine); Z.best("Bowling", mine) end
		local t, h = "You scored <b>" .. mine .. "</b>.", "Game over"
		if #players > 1 then
			h = mine > sc[2] and "You beat Big John!" or mine == sc[2] and "A draw" or "Big John wins"
			t = "You " .. mine .. " · Big John " .. sc[2]
			if mine < sc[2] then say("Same time tomorrow?") end
		end
		hint.Visible = false
		card = W.card(gui, ctx, { title = h, h2 = true, text = t .. "\nBest " .. best(), buttons = { { "Bowl again", function() start(#players > 1) end, go = true }, { "Big John home", function() ctx.back() end } } })
		j:add(card)
	end
	function showMenu()
		mode = "menu"; hud.Visible = false
		if card then card:Destroy() end
		local c, parts = W.card(gui, ctx, { title = "BIG JOHN BOWLING", text = "Ten frames. The pins are wearing Big John's face, so hit them hard.",
			buttons = { { "Bowl solo", function() start(false) end, go = true }, { "Vs Big John", function() start(true) end, go = true }, { "Big John home", function() ctx.back() end, newRow = true } },
			small = best() > 0 and ("Best score " .. best()) or nil })
		card = c; j:add(card)
		-- the Easy / Medium / Hard row
		local col = parts.text.Parent
		local row = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = 50, ZIndex = 42 }, col)
		UI.list(row, Enum.FillDirection.Horizontal, 6)
		UI.label(row, "Big John:", 14, { Size = UDim2.fromOffset(80, 36), TextColor3 = Color3.new(1, 1, 1), ZIndex = 42 })
		local btns = {}
		for i, name in ipairs({ "Easy", "Medium", "Hard" }) do
			local b = UI.new("TextButton", { Text = name, FontFace = UI.H, TextSize = 15, Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 42, LayoutOrder = i }, row)
			UI.corner(b, 12); UI.pad(b, 0, 16); local st = UI.stroke(b, Color3.new(1, 1, 1), 2)
			btns[i] = { b, st }
			b.Activated:Connect(function() diff = i - 1; LS.set("bj_bowl_diff", diff); for k, x in ipairs(btns) do local sel = k == i; x[1].BackgroundColor3 = sel and UI.HI or Color3.new(0, 0, 0); x[1].BackgroundTransparency = sel and 0 or .5; x[1].TextColor3 = sel and UI.DARK or Color3.new(1, 1, 1); x[2].Color = sel and UI.HI or Color3.new(1, 1, 1) end end)
		end
		for k, x in ipairs(btns) do local sel = k == diff + 1; x[1].BackgroundColor3 = sel and UI.HI or Color3.new(0, 0, 0); x[1].BackgroundTransparency = sel and 0 or .5; x[1].TextColor3 = sel and UI.DARK or Color3.new(1, 1, 1); x[2].Color = sel and UI.HI or Color3.new(1, 1, 1) end
	end
	local menuB = UI.new("TextButton", { Text = "Menu", FontFace = UI.H, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .5, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(.03, 0, .97, 0), Size = UDim2.fromOffset(70, 32), ZIndex = 31 }, hud)
	UI.corner(menuB, 12); UI.stroke(menuB, Color3.new(1, 1, 1), 2).Transparency = .5
	menuB.Activated:Connect(function() showMenu() end)

	-- controls: drag sideways to line up, swipe up to throw; keys: left/right move, A/D angle, hold Space for power
	local function clampX(x) return math.max(-HALF + RB, math.min(HALF - RB, x)) end
	local function canAim() return mode == "play" and phase == "aim" and players[cur] and not players[cur].bot end
	local sw
	j:add(UIS.InputBegan:Connect(function(io, gp)
		if gp or not canAim() then return end
		if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			sw = { x0 = io.Position.X, y0 = io.Position.Y, pts = { { io.Position.X, io.Position.Y, os.clock() } }, ax = aim.x, io = io }
		end
	end))
	j:add(UIS.InputChanged:Connect(function(io)
		if not sw then return end
		if io.UserInputType ~= Enum.UserInputType.MouseMovement and io ~= sw.io then return end
		table.insert(sw.pts, { io.Position.X, io.Position.Y, os.clock() }); if #sw.pts > 12 then table.remove(sw.pts, 1) end
		local Wd = workspace.CurrentCamera.ViewportSize.X
		if sw.y0 - io.Position.Y < 30 then aim.x = clampX(sw.ax + (io.Position.X - sw.x0) / Wd * 1.4); resetBall() end
	end))
	j:add(UIS.InputEnded:Connect(function(io)
		if not sw then return end
		if io.UserInputType ~= Enum.UserInputType.MouseButton1 and io.UserInputType ~= Enum.UserInputType.Touch then return end
		local s = sw; sw = nil
		local dy = s.y0 - io.Position.Y
		if dy < 50 then return end
		local p0, p1 = s.pts[1], s.pts[#s.pts]
		local dtm = math.max(16, (p1[3] - p0[3]) * 1000)
		local vy, vx = (p0[2] - p1[2]) / dtm, (p1[1] - p0[1]) / dtm
		local H = workspace.CurrentCamera.ViewportSize.Y
		local power = math.max(.15, math.min(1, vy * 600 / H / 2.2))
		local ang = math.max(-.07, math.min(.07, math.atan2(vx, math.max(.1, vy)) * .12))
		throwBall(aim.x, ang, power)
	end))
	local charge
	local function powerAt(t) return .15 + .85 * (1 - math.abs(((t * .9) % 2) - 1)) end
	W.keys(j, function(k) if k == " " and canAim() then charge = os.clock() end end,
		function(k) if k == " " and charge then local t = os.clock() - charge; charge = nil; if canAim() then throwBall(aim.x, aim.ang, powerAt(t)) end end end)
	-- aiming line
	local aimLine = B.box(0, .005, 0, .025, .01, 5, 0xffe14a, { Transparency = .45, Material = Enum.Material.Neon })

	local mA = 0
	local camPos, camLook = B.pos(0, 1.4, 1.9), B.pos(0, .2, -10)
	local curPos = camPos
	W.loop(j, function(dt)
		if mode == "play" then
			if canAim() then
				local sf, sr = W.stick()
				if W.held("arrowleft") or sr < -.5 then aim.x = clampX(aim.x - dt * .6); resetBall() end
				if W.held("arrowright") or sr > .5 then aim.x = clampX(aim.x + dt * .6); resetBall() end
				if W.held("a") then aim.ang = math.max(-.06, aim.ang - dt * .05) end
				if W.held("d") then aim.ang = math.min(.06, aim.ang + dt * .05) end
				local rx = W.rstick(); if rx ~= 0 then aim.ang = math.clamp(aim.ang + rx * dt * .05, -.06, .06) end
			end
			for _ = 1, 6 do physics(dt / 6) end
			if phase == "settle" then settleCheck(dt) end
		end
		if BL.rolling or phase == "aim" then placeBall() end
		drawPins()
		local bowlerBot = players[cur] and players[cur].bot
		local swing = phase == "roll" and math.max(0, 1 - (os.clock() - throwAt) / .5) or 0
		local a0 = phase == "roll" and (-1.4 * swing - .2) or .2
		if mode == "menu" then
			me.setHidden(false); bj.show(true)
			me.set(B.pos(-.4, 0, .3), math.pi * .85); bj.at(B.pos(.5, 0, .3), math.pi * 1.15)
			me.arms(.2, 0); bj.arms(.2, 0)
			mA += dt * .2
			C.look(B.pos(math.sin(mA) * 1.2, 1.4, 3.6), B.pos(0, .8, -2))
		else
			if bowlerBot then bj.at(B.pos(aim.x - .7, 0, .1), math.pi); bj.arms(a0, 0); me.set(B.pos(aim.x - .7, -20, .1), math.pi)
			else me.set(B.pos(aim.x - .7, 0, .1), math.pi); me.arms(a0, 0) end
			local tp, tl
			if phase == "roll" or phase == "settle" then
				local bz = math.max(PIN_Z + 3.2, math.min(-1, BL.z + 2.4))
				tp = B.pos(BL.gutter and 0 or BL.x * .5, .75, bz); tl = B.pos(0, .15, math.min(BL.z - 4, PIN_Z + .2))
				if phase == "settle" or BL.z < PIN_Z + 4 then tp = B.pos(0, .9, PIN_Z + 3.4); tl = B.pos(0, .1, PIN_Z - .3) end
			else tp = B.pos(aim.x * .6, 1.4, 1.9); tl = camLook end
			curPos = curPos:Lerp(tp, math.min(1, dt * 4))
			C.look(curPos, tl)
		end
		aimLine.Transparency = canAim() and .45 or 1
		if canAim() then local a = aim.ang; aimLine.CFrame = CFrame.new(B.pos(aim.x + math.sin(a) * 2.7, .005, -.3 - math.cos(a) * 2.7)) * CFrame.Angles(0, -a, 0) end
		if charge then pwBox.Visible = true; pw.Size = UDim2.fromScale(powerAt(os.clock() - charge), 1) else pwBox.Visible = false end
	end, .033)
	resetPins(true); resetBall(); showMenu()
	return { stop = function() j:clean() end, debug = { throwBall = throwBall, start = start, state = function() return { mode = mode, phase = phase, players = players } end } }
end
