local Snd = require(game:GetService("ReplicatedStorage"):WaitForChild("BJ"):WaitForChild("Snd"))
-- John Jump, ported from the website: notebook-paper tower, normal/moving/breaking/vanishing platforms, springs,
-- rockets, the crew to stomp or shoot, same gravity and jump numbers. Tilt isn't available in Roblox, so phones use
-- the left and right halves of the screen (like the website's touch controls).
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local W, H = 360, 600
local G, JUMP, SPRING, MOVE = 1500, -760, -1250, 330
local CREW = { { "#e0569b", "bow" }, { "#e8b31a", "chef" }, { "#2f9d55", "cap" }, { "#2f6fd6", "party" } }
local INK = Color3.fromRGB(29, 20, 22)
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function hex(h) local n = tonumber(h:sub(2), 16) return Color3.fromRGB(math.floor(n / 65536), math.floor(n / 256) % 256, n % 256) end

return function(root, ctx)
	local UI, LS, Art = ctx.UI, ctx.LS, ctx.UI.Art
	LS.ready()
	root.BackgroundColor3 = rgb(243, 234, 216)
	local conns = {}
	local look = ctx.look()
	local best, muted = LS.get("bj_jump_best", 0), LS.get("bj_jump_mute", false)
	local function tone(f1, f2, d, type, v) if muted then return end Snd.tone(f1, f2, d, type or "sine", v or .12) end
	local sfx = { jump = function() tone(330, 660, .12, "triangle", .1) end, spring = function() tone(300, 1400, .3, "square", .07) end, rocket = function() tone(120, 900, 1.2, "sawtooth", .06) end, brk = function() tone(200, 60, .2, "sawtooth", .08) end,
		shoot = function() tone(900, 400, .08, "square", .05) end, hit = function() tone(500, 90, .25, "square", .09) end, fall = function() tone(600, 60, 1.1, "sine", .12) end, stomp = function() tone(200, 500, .15, "triangle", .12) end }
	local state, p, plats, mons, bullets, parts, camY, score, hiY, left, right, deadT, rocketT, shake, line = "title", nil, {}, {}, {}, {}, 0, 0, 0, false, false, 0, 0, 0, ""
	local sb; sb = ctx.headerButton(muted and "Sound off" or "Sound on", function() muted = not muted; LS.set("bj_jump_mute", muted); sb.Text = muted and "Sound off" or "Sound on" end)
	if sb then sb.Size = UDim2.fromOffset(86, 34); sb.TextSize = 13 end

	local stage = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -44) }, root)
	local cv = UI.new("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, 0), Size = UDim2.fromOffset(W, H), BackgroundColor3 = rgb(255, 253, 244), ClipsDescendants = true, Selectable = false }, stage)
	UI.corner(cv, 16)
	local sc = UI.new("UIScale", {}, cv)
	local function fit() sc.Scale = math.max(.3, math.min(stage.AbsoluteSize.X / W, math.min(stage.AbsoluteSize.Y, 820) / H)) end
	table.insert(conns, stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)); fit()
	UI.label(root, "Keys: ← → or A D, Space to shoot. Controller: stick or D-pad, Ⓐ to shoot. Phone: hold the left or right side of the screen, tap to shoot.", 13, { FontFace = UI.T, TextColor3 = UI.MUT, AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -8), Size = UDim2.new(1, -20, 0, 20) })
	local world = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(W, H) }, cv)
	local lines = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(W, H + 20) }, world)
	for i = 0, H / 20 + 1 do UI.new("Frame", { BackgroundColor3 = rgb(80, 130, 200), BackgroundTransparency = .82, BorderSizePixel = 0, Position = UDim2.fromOffset(0, i * 20), Size = UDim2.fromOffset(W, 1) }, lines) end
	UI.new("Frame", { BackgroundColor3 = rgb(220, 60, 80), BackgroundTransparency = .75, BorderSizePixel = 0, Position = UDim2.fromOffset(34, 0), Size = UDim2.fromOffset(1, H) }, world)
	local layer = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(W, H) }, world)
	-- the player
	local pf = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(120, 120), ZIndex = 4 }, world)
	local PD = 44 / .64
	local boosters = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 4 }, pf)
	UI.new("Frame", { BackgroundColor3 = UI.RED, BorderSizePixel = 0, Position = UDim2.fromOffset(60 - 26, 60 - 6), Size = UDim2.fromOffset(10, 30), ZIndex = 4 }, boosters)
	UI.new("Frame", { BackgroundColor3 = UI.RED, BorderSizePixel = 0, Position = UDim2.fromOffset(60 + 16, 60 - 6), Size = UDim2.fromOffset(10, 30), ZIndex = 4 }, boosters)
	local ph = Art.head(pf, look, PD, { Position = UDim2.fromOffset(60 - PD / 2, 60 - PD * .636), ZIndex = 5 })
	local function flip(on) for _, im in ipairs(ph:GetChildren()) do if im:IsA("ImageLabel") then im.ImageRectOffset = on and Vector2.new(256, 0) or Vector2.zero; im.ImageRectSize = on and Vector2.new(-256, 256) or Vector2.zero end end end
	-- HUD and panels
	local hud = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = .15, BorderSizePixel = 0, Size = UDim2.fromOffset(W, 36), ZIndex = 8 }, cv)
	local scoreL = UI.label(hud, "0", 22, { FontFace = UI.H, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 3), Size = UDim2.fromOffset(200, 30), ZIndex = 9, TextWrapped = false })
	local bestL = UI.label(hud, "Best 0", 13, { FontFace = UI.TB, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(W - 212, 8), Size = UDim2.fromOffset(200, 20), ZIndex = 9 })
	local panel = UI.new("Frame", { BackgroundColor3 = INK, BackgroundTransparency = .18, Position = UDim2.fromOffset(30, 170), Size = UDim2.fromOffset(W - 60, 240), ZIndex = 10 }, cv)
	UI.corner(panel, 18)
	local pT = UI.label(panel, "John Jump", 34, { FontFace = UI.H, TextColor3 = UI.WHITE, Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 40), ZIndex = 11 })
	local pL = {}
	for i = 1, 3 do pL[i] = UI.label(panel, "", 15, { FontFace = UI.TB, TextColor3 = UI.WHITE, Position = UDim2.fromOffset(0, 76 + (i - 1) * 24), Size = UDim2.new(1, 0, 0, 20), ZIndex = 11 }) end
	local pB = UI.button(panel, "Tap to start", { Position = UDim2.fromOffset((W - 60) / 2 - 90, 180), Size = UDim2.fromOffset(180, 42), TextSize = 17, ZIndex = 11 })

	------------------------------------------------------------ the game
	local function gapAt(s) return 40 + math.min(70, s / 120) + math.random() * 30 end
	local function addPlat(y)
		local s, r = score, math.random()
		local t = "n"
		if s > 600 and r < .16 then t = "m" elseif s > 300 and r < .26 then t = "b" elseif s > 2500 and r < .32 then t = "v" end
		local pl = { x = math.random() * (W - 70), y = y, w = 70, t = t, dir = math.random() < .5 and -1 or 1 }
		if t ~= "b" and math.random() < .08 then pl.item = "spring" elseif t == "n" and s > 1000 and math.random() < .012 then pl.item = "rocket" end
		table.insert(plats, pl)
		if s > 800 and math.random() < math.min(.09, .02 + s / 60000) and t ~= "b" then table.insert(mons, { x = math.random() * (W - 50) + 25, y = y - 60, k = CREW[math.random(4)], ph = math.random() * 6, alive = true }) end
		if t == "b" then table.insert(plats, { x = math.random() * (W - 70), y = y - 18, w = 70, t = "n" }) end
	end
	local function clearFrames() for _, q in ipairs(plats) do if q.f then q.f:Destroy() end end for _, m in ipairs(mons) do if m.f then m.f:Destroy() end end for _, b in ipairs(bullets) do if b.f then b.f:Destroy() end end for _, q in ipairs(parts) do if q.f then q.f:Destroy() end end end
	local function reset()
		clearFrames()
		p = { x = W / 2, y = H - 80, vx = 0, vy = JUMP, face = 1, squish = 0 }
		plats, mons, bullets, parts = {}, {}, {}, {}; camY = 0; score = 0; hiY = p.y; rocketT = 0; deadT = 0
		table.insert(plats, { x = W / 2 - 35, y = H - 40, w = 70, t = "n" })
		local y = H - 40
		while y > -H * 2 do y -= gapAt(0); addPlat(y) end
	end
	local function start() reset(); state = "play"; line = "" end
	local function die(why) if state ~= "play" then return end state = "dead"; deadT = 0; sfx.fall(); if score > best then best = score; LS.set("bj_jump_best", best) end line = why end
	local function burst(x, y, col) for i = 1, 14 do table.insert(parts, { x = x, y = y, vx = (math.random() - .5) * 300, vy = -math.random() * 300, l = .8, c = hex(col) }) end end
	local function shoot() if state ~= "play" then return end table.insert(bullets, { x = p.x, y = p.y - 20 }); sfx.shoot() end
	local function update(dt)
		for i = #parts, 1, -1 do local q = parts[i]; q.x += q.vx * dt; q.y += q.vy * dt; q.vy += 900 * dt; q.l -= dt; if q.l <= 0 then if q.f then q.f:Destroy() end table.remove(parts, i) end end
		shake = math.max(0, shake - dt * 30)
		if state == "title" then return end
		if state == "dead" then deadT += dt; p.vy += G * dt; p.y += p.vy * dt; camY += (p.y - H * .4 - camY) * math.min(1, dt * 3) return end
		local ax = (right and 1 or 0) - (left and 1 or 0)
		local stick = UIS:GetGamepadState(Enum.UserInputType.Gamepad1)
		for _, s in ipairs(stick) do if s.KeyCode == Enum.KeyCode.Thumbstick1 and math.abs(s.Position.X) > .2 then ax = math.clamp(s.Position.X * 1.3, -1, 1) end if s.KeyCode == Enum.KeyCode.DPadLeft and s.UserInputState == Enum.UserInputState.Begin then ax = -1 end if s.KeyCode == Enum.KeyCode.DPadRight and s.UserInputState == Enum.UserInputState.Begin then ax = 1 end end
		p.vx = ax * MOVE; if ax ~= 0 then p.face = ax > 0 and 1 or -1 end
		p.x += p.vx * dt; if p.x < -20 then p.x = W + 20 end if p.x > W + 20 then p.x = -20 end
		if rocketT > 0 then
			rocketT -= dt; p.vy = -950
			if math.random() < .8 then table.insert(parts, { x = p.x + (math.random() - .5) * 16, y = p.y + 26, vx = (math.random() - .5) * 60, vy = 200 + math.random() * 200, l = .4, c = math.random() < .5 and rgb(255, 176, 32) or rgb(255, 77, 46) }) end
		else p.vy += G * dt end
		local py0 = p.y; p.y += p.vy * dt; p.squish = math.max(0, p.squish - dt * 4)
		if p.vy > 0 then for _, pl in ipairs(plats) do
			if not pl.gone and py0 + 20 <= pl.y and p.y + 20 >= pl.y and p.x + 14 > pl.x and p.x - 14 < pl.x + pl.w then
				if pl.t == "b" then pl.gone = true; pl.fall = 0; sfx.brk()
				else
					if pl.item == "spring" and math.abs(p.x - (pl.x + pl.w / 2)) < 22 then p.vy = SPRING; pl.sprung = .3; sfx.spring()
					elseif pl.item == "rocket" and math.abs(p.x - (pl.x + pl.w / 2)) < 22 then pl.item = nil; rocketT = 2.2; sfx.rocket()
					else p.vy = JUMP; sfx.jump() end
					p.y = pl.y - 20; p.squish = 1; if pl.t == "v" then pl.gone = true; pl.fall = 0 end
					break
				end
			end
		end end
		for _, pl in ipairs(plats) do
			if pl.t == "m" then pl.x += pl.dir * 70 * dt * (1 + score / 8000); if pl.x < 0 or pl.x + pl.w > W then pl.dir *= -1 end end
			if pl.gone then pl.fall = (pl.fall or 0) + dt end
			if pl.sprung then pl.sprung = math.max(0, pl.sprung - dt) end
		end
		for _, m in ipairs(mons) do
			if m.alive then
				m.ph += dt; local mx, my = m.x + math.sin(m.ph * 1.5) * 30, m.y + math.sin(m.ph * 3) * 4
				if math.abs(p.x - mx) < 30 and math.abs(p.y - my) < 34 then
					if p.vy > 0 and p.y < my - 8 then m.alive = false; p.vy = JUMP * 1.1; sfx.stomp(); burst(mx, my, m.k[1])
					elseif rocketT <= 0 then p.vy = 200; die(m.k[2] == "bow" and "Jumbo Janice got you." or m.k[2] == "chef" and "Johnny Johnson got you." or m.k[2] == "cap" and "Jeff got you." or "Party John got you.") end
				end
			end
		end
		for _, b in ipairs(bullets) do
			b.y -= 900 * dt
			for _, m in ipairs(mons) do if m.alive then local mx = m.x + math.sin(m.ph * 1.5) * 30; if math.abs(b.x - mx) < 26 and math.abs(b.y - m.y) < 26 then m.alive = false; b.y = -1e9; sfx.hit(); burst(mx, m.y, m.k[1]) end end end
		end
		for i = #bullets, 1, -1 do if bullets[i].y <= camY - 50 then if bullets[i].f then bullets[i].f:Destroy() end table.remove(bullets, i) end end
		if p.y < camY + H * .42 then camY = p.y - H * .42 end
		if p.y < hiY then hiY = p.y; score = math.floor((H - 80 - hiY) / 3) end
		local top = math.huge for _, q in ipairs(plats) do top = math.min(top, q.y) end
		while top > camY - H do top -= gapAt(score); addPlat(top) end
		for i = #plats, 1, -1 do local q = plats[i] if not (q.y < camY + H + 60 and not (q.gone and q.fall > 1.2)) then if q.f then q.f:Destroy() end table.remove(plats, i) end end
		for i = #mons, 1, -1 do local m = mons[i] if not (m.y < camY + H + 60) then if m.f then m.f:Destroy() end table.remove(mons, i) end end
		if p.y > camY + H + 40 then die("You fell.") end
	end
	------------------------------------------------------------ drawing
	local function platFrame(pl)
		local col = pl.t == "m" and rgb(59, 143, 224) or pl.t == "b" and rgb(160, 112, 58) or pl.t == "v" and rgb(240, 240, 240) or rgb(76, 191, 74)
		local f = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(pl.w, 14) }, layer)
		local b = UI.new("Frame", { BackgroundColor3 = col, Size = UDim2.fromScale(1, 1) }, f); UI.corner(b, 7); UI.stroke(b, INK, 2.5)
		UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = .6, BorderSizePixel = 0, Position = UDim2.fromOffset(6, 3), Size = UDim2.new(1, -12, 0, 3) }, b)
		if pl.t == "b" then
			local c1 = UI.new("Frame", { BackgroundColor3 = INK, BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(pl.w * .5, 3.5), Size = UDim2.fromOffset(2.5, 9), Rotation = -55 }, b)
			local c2 = UI.new("Frame", { BackgroundColor3 = INK, BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(pl.w * .485, 10.5), Size = UDim2.fromOffset(2.5, 9), Rotation = 60 }, b)
		end
		pl.springF = nil
		if pl.item == "spring" then
			local s = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(pl.w, 30), Position = UDim2.fromOffset(0, -30) }, f)
			for i = 0, 3 do UI.new("Frame", { Name = "Coil", BackgroundColor3 = rgb(102, 102, 102), BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(19, 3), Rotation = -12 }, s) end
			UI.new("Frame", { Name = "Top", BackgroundColor3 = rgb(204, 204, 204), BorderSizePixel = 0, Size = UDim2.fromOffset(22, 5) }, s)
			pl.springF = s
		elseif pl.item == "rocket" then
			local r = Art.JUMP and UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.id(Art.JUMP.rocket), Position = UDim2.fromOffset(pl.w / 2 - 11, -36), Size = UDim2.fromOffset(22, 38) }, f)
				or UI.new("Frame", { BackgroundColor3 = UI.RED, Position = UDim2.fromOffset(pl.w / 2 - 9, -30), Size = UDim2.fromOffset(18, 30) }, f)
			pl.rocketF = r
		end
		return f
	end
	local function draw()
		world.Position = UDim2.fromOffset(shake > 0 and (math.random() - .5) * shake or 0, 0)
		lines.Position = UDim2.fromOffset(0, ((-camY) % 20 + 20) % 20 - 20)
		for _, pl in ipairs(plats) do
			local y = pl.y - camY + (pl.gone and pl.fall * pl.fall * 400 or 0)
			if y < -60 or y > H + 30 then if pl.f then pl.f.Visible = false end
			else
				if not pl.f then pl.f = platFrame(pl) end
				pl.f.Visible = true; pl.f.Position = UDim2.fromOffset(pl.x, y); pl.f.Rotation = (pl.gone and pl.t == "b") and math.deg(pl.fall * 1.5) or 0
				if pl.rocketF and not pl.item then pl.rocketF:Destroy(); pl.rocketF = nil end
				if pl.springF then
					local h = pl.sprung and pl.sprung > 0 and 18 or 10
					local i = 0
					for _, c in ipairs(pl.springF:GetChildren()) do
						if c.Name == "Coil" then c.Position = UDim2.fromOffset(pl.w / 2, 30 - 2 - i * h / 4 - h / 16); i += 1 end
						if c.Name == "Top" then c.Position = UDim2.fromOffset(pl.w / 2 - 11, 30 - h - 6) end
					end
				end
			end
		end
		for _, m in ipairs(mons) do
			local mx, my = m.x + math.sin(m.ph * 1.5) * 30, m.y - camY + math.sin(m.ph * 3) * 4
			if not m.alive or my < -60 or my > H + 60 then if m.f then m.f.Visible = false end
			else
				if not m.f then m.f = Art.head(layer, { c = m.k[1], h = m.k[2] }, 80) end
				m.f.Visible = true; m.f.Position = UDim2.fromOffset(mx - 40, my - 52)
			end
		end
		for _, b in ipairs(bullets) do
			if not b.f then b.f = UI.new("Frame", { BackgroundColor3 = INK, AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(10, 10) }, layer); UI.corner(b.f, 5) end
			b.f.Position = UDim2.fromOffset(b.x, b.y - camY)
		end
		for _, q in ipairs(parts) do
			if not q.f then q.f = UI.new("Frame", { BackgroundColor3 = q.c, BorderSizePixel = 0, Size = UDim2.fromOffset(8, 8), ZIndex = 3 }, layer) end
			q.f.Position = UDim2.fromOffset(q.x - 4, q.y - camY - 4); q.f.BackgroundTransparency = 1 - math.max(0, math.min(1, q.l))
		end
		if p then
			pf.Position = UDim2.fromOffset(p.x, p.y - camY); pf.Rotation = state == "dead" and math.deg(deadT * 6) * p.face or 0
			flip(p.face < 0); boosters.Visible = rocketT > 0
			local sq = 1 + p.squish * .18
			ph.Size = UDim2.fromOffset(PD / sq, PD * sq); ph.Position = UDim2.fromOffset(60 - PD / sq / 2, 60 - PD * sq * .636)
		end
		scoreL.Text = tostring(score); bestL.Text = "Best " .. best
		if state == "title" then panel.Visible = true; pT.Text = "John Jump"; pL[1].Text = "Bounce as high as you can."; pL[2].Text = "Stomp the crew or shoot them."; pL[3].Text = "Springs and rockets help."; pB.Text = "Tap to start"
		elseif state == "dead" and deadT > .6 then panel.Visible = true; pT.Text = "Game over"; pL[1].Text = line; pL[2].Text = "Score " .. score; pL[3].Text = (score >= best and score > 0) and "New best!" or ("Best " .. best); pB.Text = "Tap to play again"
		else panel.Visible = false end
	end
	table.insert(conns, RunService.RenderStepped:Connect(function(dt) dt = math.min(.033, dt); update(dt); draw() end))

	------------------------------------------------------------ input
	local function startOrShoot() if state ~= "play" then if state == "title" or deadT > .6 then start() end else shoot() end end
	pB.Activated:Connect(function() if state == "title" or deadT > .6 then start() end end)
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		local k = io.KeyCode
		if k == Enum.KeyCode.Left or k == Enum.KeyCode.A then left = true end
		if k == Enum.KeyCode.Right or k == Enum.KeyCode.D then right = true end
		if k == Enum.KeyCode.Space or k == Enum.KeyCode.Up or k == Enum.KeyCode.W or k == Enum.KeyCode.ButtonA or k == Enum.KeyCode.ButtonR2 then startOrShoot() end
	end))
	table.insert(conns, UIS.InputEnded:Connect(function(io)
		local k = io.KeyCode
		if k == Enum.KeyCode.Left or k == Enum.KeyCode.A then left = false end
		if k == Enum.KeyCode.Right or k == Enum.KeyCode.D then right = false end
	end))
	local touches = {}
	local function sync() left, right = false, false; for _, v in pairs(touches) do if v.side == "l" then left = true else right = true end end end
	cv.InputBegan:Connect(function(io)
		if io.UserInputType == Enum.UserInputType.MouseButton1 then if state ~= "play" then if state == "title" or deadT > .6 then start() end else shoot() end return end
		if io.UserInputType ~= Enum.UserInputType.Touch then return end
		if state ~= "play" then if state == "title" or deadT > .6 then start() end return end
		touches[io] = { side = (io.Position.X - cv.AbsolutePosition.X) < cv.AbsoluteSize.X / 2 and "l" or "r", t = os.clock() }; sync()
	end)
	table.insert(conns, UIS.TouchEnded:Connect(function(io) local tt = touches[io]; if tt and os.clock() - tt.t < .16 then shoot() end touches[io] = nil; sync() end))
	reset(); state = "title"
	return function() for _, c in ipairs(conns) do c:Disconnect() end end
end
