local Snd = require(game:GetService("ReplicatedStorage"):WaitForChild("BJ"):WaitForChild("Snd"))
-- Flappy John, ported from the website: same 288x512 field, physics, pipe gaps, city, clouds, medals and game-over card.
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local W, H, GROUND = 288, 512, 448
local G, FLAP, SPEED, GAP, SPACING, R = 1500, -430, 135, 122, 172, 13
local DEATH = { "Gravity wins.", "Pipe 1, John 0.", "Ouch.", "That pipe came out of nowhere.", "Skill issue.", "Again.", "Not my fault.", "Who put that there?" }
local INK = Color3.fromRGB(29, 20, 22)
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

return function(root, ctx)
	local UI, LS, Art = ctx.UI, ctx.LS, ctx.UI.Art
	LS.ready()
	local conns = {}
	local best, plays, muted = LS.get("bj_flappy_best", 0), LS.get("bj_flappy_plays", 0), LS.get("bj_flappy_mute", false)
	local function tone(f1, f2, dur, type, vol) if muted then return end Snd.tone(f1, f2, dur, type or "sine", vol or .18) end
	local sfx = { flap = function() tone(520, 820, .09, "triangle", .12) end, point = function() tone(880, 880, .08, "square", .06); task.delay(.08, function() tone(1320, 1320, .12, "square", .06) end) end, hit = function() tone(220, 60, .3, "sawtooth", .2) end, fall = function() tone(500, 120, .5, "sine", .12) end }
	local state, t, bird, pipes, score, ground, city, clouds, flash, shake, deadT, line, newBest = "ready", 0, nil, {}, 0, 0, 0, {}, 0, 0, 0, "", false
	local look = ctx.look()

	-- the 288x512 canvas, scaled to fit (the website's fit())
	local stage = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -16) }, root)
	local cv = UI.new("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(W, H), BackgroundColor3 = rgb(126, 200, 240), ClipsDescendants = true, Selectable = false }, stage)
	UI.corner(cv, 16)
	local scale = UI.new("UIScale", {}, cv)
	local function fit() local s = math.max(.5, math.min(stage.AbsoluteSize.X / W, stage.AbsoluteSize.Y / H)); scale.Scale = s end
	table.insert(conns, stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)); fit()
	local world = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(W, H) }, cv) -- moved for screen shake
	local sky = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BorderSizePixel = 0, Position = UDim2.fromOffset(-20, -20), Size = UDim2.fromOffset(W + 40, GROUND + 20) }, world)
	UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(126, 200, 240), rgb(216, 241, 255)) }, sky)
	local function circle(parent, x, y, r, c, tr) local f = UI.new("Frame", { BackgroundColor3 = c, BackgroundTransparency = tr or 0, BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(r * 2, r * 2) }, parent) UI.corner(f, r) return f end
	circle(world, 230, 70, 22, rgb(255, 229, 138))
	local cloudL = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, world)
	for k = 1, 4 do
		local c = { x = math.random() * W, y = 30 + math.random() * 150, s = 12 + math.random() * 12 }
		c.f = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0) }, cloudL)
		circle(c.f, 0, 0, 14, UI.WHITE, .1); circle(c.f, 16, -6, 18, UI.WHITE, .1); circle(c.f, 34, 0, 13, UI.WHITE, .1)
		clouds[k] = c
	end
	local cityF = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(W, H) }, world)
	for k = -1, 2 do for _, b in ipairs({ { 0, 40 }, { 22, 70 }, { 44, 52 }, { 70, 90 }, { 96, 60 }, { 120, 78 }, { 140, 45 } }) do
		UI.new("Frame", { BackgroundColor3 = rgb(168, 213, 194), BorderSizePixel = 0, Position = UDim2.fromOffset(k * 160 + b[1], GROUND - b[2]), Size = UDim2.fromOffset(20, b[2]) }, cityF)
	end end
	local pipeL = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, world)
	local groundF = UI.new("Frame", { BackgroundColor3 = rgb(222, 216, 149), BorderSizePixel = 0, Position = UDim2.fromOffset(0, GROUND), Size = UDim2.fromOffset(W, H - GROUND), ClipsDescendants = true }, world)
	UI.new("Frame", { BackgroundColor3 = rgb(92, 191, 74), BorderSizePixel = 0, Size = UDim2.fromOffset(W, 12) }, groundF)
	local teeth = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.FLAPPY and Art.id(Art.FLAPPY.grass) or "", Size = UDim2.fromOffset(W + 24, 12) }, groundF)
	-- the bird: John's head (with his hat), rotating about his centre like on the website
	local birdF = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(120, 120) }, world)
	local S = 34
	local D = S * .92 / .64
	local headPic = Art.head(birdF, look, D, { Position = UDim2.fromOffset(60 - D / 2, 60 - D * .636) })
	local flashF = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 5 }, cv)
	-- text with the website's dark outline
	local function big(parent, txt, y, size)
		return UI.label(parent, txt, size, { FontFace = UI.H, TextColor3 = UI.WHITE, TextStrokeColor3 = INK, TextStrokeTransparency = 0, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(W / 2, y - size * .35), Size = UDim2.fromOffset(W, size + 10), ZIndex = 6, TextWrapped = false })
	end
	local hud = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6 }, cv)
	local scoreL = big(hud, "0", 64, 40)
	local readyF = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6 }, hud)
	big(readyF, "Flappy John", 120, 30)
	local tapBox = UI.new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .65, Position = UDim2.fromOffset(W / 2 - 92, 290), Size = UDim2.fromOffset(184, 64), ZIndex = 6 }, readyF); UI.corner(tapBox, 14)
	UI.label(tapBox, UIS.GamepadEnabled and "Tap, space or Ⓐ" or "Tap or press space", 17, { TextColor3 = UI.WHITE, Position = UDim2.fromOffset(0, 12), Size = UDim2.new(1, 0, 0, 22), ZIndex = 7 })
	local bestReady = UI.label(tapBox, "Best: " .. best, 13, { FontFace = UI.TB, TextColor3 = UI.WHITE, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 16), ZIndex = 7 })
	-- game over card
	local deadF = UI.new("CanvasGroup", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8, GroupTransparency = 1 }, cv)
	big(deadF, "Game over", 120, 30)
	local card = UI.new("Frame", { BackgroundColor3 = UI.CARD, Position = UDim2.fromOffset(34, 150), Size = UDim2.fromOffset(W - 68, 170), ZIndex = 8 }, deadF); UI.corner(card, 16); UI.stroke(card, INK, 3)
	local function small(p, txt, x, y, ax, col, size, font) return UI.label(p, txt, size or 12, { FontFace = font or UI.B, TextColor3 = col or UI.MUT, AnchorPoint = Vector2.new(ax, 1), Position = UDim2.fromOffset(x, y + 3), Size = UDim2.fromOffset(120, (size or 12) + 6), TextXAlignment = ax == 1 and Enum.TextXAlignment.Right or ax == 0 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center, ZIndex = 9, TextWrapped = false }) end
	small(card, "MEDAL", 20, 28, 0); small(card, "SCORE", W - 68 - 20, 28, 1); small(card, "BEST", W - 68 - 20, 86, 1)
	local scoreV = small(card, "0", W - 68 - 20, 62, 1, INK, 30, UI.H)
	local bestV = small(card, "0", W - 68 - 20, 120, 1, INK, 30, UI.H)
	local newBestL = small(card, "NEW BEST", W - 68 - 20, 136, 1, UI.RED, 11)
	local medalF = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(90 - 34 - 34, 78), Size = UDim2.fromOffset(0, 0), ZIndex = 9 }, card)
	local lineF = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 332), Size = UDim2.fromOffset(W, 36), ZIndex = 9 }, deadF)
	local againB = UI.button(cv, "Play again", { Position = UDim2.fromOffset(W / 2 - 70, 388), Size = UDim2.fromOffset(140, 44), ZIndex = 10, Visible = false })
	-- sound toggle in the header, like the website
	local muteB
	muteB = ctx.headerButton(muted and "Sound off" or "Sound on", function() muted = not muted; LS.set("bj_flappy_mute", muted); muteB.Text = muted and "Sound off" or "Sound on" end)
	if muteB then muteB.Size = UDim2.fromOffset(86, 36); muteB.TextSize = 14 end

	local function medal() if score >= 40 then return "Gold", rgb(245, 197, 24) elseif score >= 20 then return "Silver", rgb(192, 198, 204) elseif score >= 10 then return "Bronze", rgb(205, 127, 50) end end
	local function reset() bird = { x = 76, y = 230, v = 0, rot = 0, squish = 0 }; for _, p in ipairs(pipes) do p.f:Destroy() end pipes = {}; score = 0; newBest = false; state = "ready"; deadT = 0; deadF.GroupTransparency = 1; againB.Visible = false end
	local function pipePart(x, y, h, top)
		local w = 52
		local f = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) })
		if h <= 0 then return f end
		local body = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BorderSizePixel = 0, Position = UDim2.fromOffset(3, 0), Size = UDim2.new(1, -6, 1, 0), ClipsDescendants = true }, f)
		UI.new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(158, 11, 35)), ColorSequenceKeypoint.new(.35, rgb(224, 51, 77)), ColorSequenceKeypoint.new(1, rgb(138, 10, 31)) }) }, body)
		local off = top and (h % 18) or 0
		for yy = off, h, 18 do UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = .82, BorderSizePixel = 0, Position = UDim2.fromOffset(0, yy), Size = UDim2.new(1, 0, 0, 3) }, body) end
		local cap = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BorderSizePixel = 0, Position = UDim2.fromOffset(-2, top and h - 22 or 0), Size = UDim2.fromOffset(w + 4, 22) }, f)
		UI.corner(cap, 5); UI.stroke(cap, rgb(92, 6, 20), 2)
		UI.new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(165, 13, 39)), ColorSequenceKeypoint.new(.35, rgb(255, 77, 102)), ColorSequenceKeypoint.new(1, rgb(138, 10, 31)) }) }, cap)
		return f
	end
	local function addPipe(x)
		local top = 70 + math.random() * (GROUND - GAP - 140)
		local f = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(52, H) }, pipeL)
		pipePart(0, 0, top, true).Parent = f
		pipePart(0, top + GAP, GROUND - top - GAP, false).Parent = f
		table.insert(pipes, { x = x, top = top, passed = false, f = f })
	end
	local function flap()
		if state == "dead" then if deadT > .6 then reset() end return end
		if state == "ready" then state = "play"; addPipe(W + 60) end
		bird.v = FLAP; bird.squish = 1; sfx.flap()
	end
	local function die()
		if state ~= "play" then return end
		state = "dead"; flash = 1; shake = 12; sfx.hit(); task.delay(.18, sfx.fall); plays += 1; LS.set("bj_flappy_plays", plays)
		if score > best then best = score; newBest = true; LS.set("bj_flappy_best", best) end
		line = math.random() < .6 and DEATH[math.random(#DEATH)] or ""
		scoreV.Text = tostring(score); bestV.Text = tostring(best); newBestL.Visible = newBest; bestReady.Text = "Best: " .. best
		medalF:ClearAllChildren()
		local m, mc = medal()
		if m then
			local c = circle(medalF, 34, 0, 30, mc); c.ZIndex = 9; UI.stroke(c, Color3.new(0, 0, 0), 3).Transparency = .75
			Art.icon(c, look, 34, { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), ZIndex = 10 })
			small(medalF, m, 34, 52, .5, INK, 11)
		else
			local c = circle(medalF, 34, 0, 28, UI.WHITE, 1); UI.stroke(c, rgb(217, 203, 196), 3)
			small(medalF, "10 for bronze", 34, 50, .5, UI.MUT, 10, UI.TB)
		end
		lineF:ClearAllChildren()
		if line ~= "" then
			local l = UI.label(lineF, line, 14, { BackgroundTransparency = 0, BackgroundColor3 = UI.WHITE, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromOffset(W / 2, 0), Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 9, TextWrapped = false })
			UI.corner(l, 10); UI.stroke(l, INK, 2.5); UI.new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, l)
			task.defer(function() if not l.Parent then return end local hp = Art.icon(lineF, { c = "#c8102e" }, 30, { ZIndex = 9 }); hp.Position = UDim2.fromOffset(W / 2 - l.AbsoluteSize.X / scale.Scale / 2 - 30, -2) end)
		end
	end
	local function update(dt)
		t += dt; flash = math.max(0, flash - dt * 3); shake = math.max(0, shake - dt * 40); bird.squish = math.max(0, bird.squish - dt * 5)
		if state ~= "dead" then ground = (ground + SPEED * dt) % 24; city = (city + SPEED * .25 * dt) % 160 end
		for _, c in ipairs(clouds) do c.x -= c.s * dt; if c.x < -80 then c.x = W + 40 + math.random() * 60; c.y = 30 + math.random() * 150 end end
		if state == "ready" then bird.y = 230 + math.sin(t * 5) * 6; bird.rot = 0 return end
		if state == "dead" then
			deadT += dt
			if bird.y < GROUND - R then bird.v += G * dt; bird.y = math.min(GROUND - R, bird.y + bird.v * dt); bird.rot = math.min(math.pi / 2, bird.rot + dt * 8) end
			return
		end
		bird.v += G * dt; bird.y += bird.v * dt; bird.rot = math.clamp(bird.v / 600, -.45, math.pi / 2)
		for _, p in ipairs(pipes) do p.x -= SPEED * dt end
		if #pipes > 0 and pipes[#pipes].x < W - SPACING then addPipe(W + 10) end
		for i = #pipes, 1, -1 do if pipes[i].x <= -60 then pipes[i].f:Destroy(); table.remove(pipes, i) end end
		for _, p in ipairs(pipes) do
			if not p.passed and p.x + 26 < bird.x then p.passed = true; score += 1; sfx.point() end
			local function hit(x, y, w, h) local cx, cy = math.clamp(bird.x, x, x + w), math.clamp(bird.y, y, y + h) return (bird.x - cx) ^ 2 + (bird.y - cy) ^ 2 < R * R * .8 end
			if hit(p.x, -10, 52, p.top + 10) or hit(p.x, p.top + GAP, 52, GROUND - p.top - GAP) then die() break end
		end
		if bird.y > GROUND - R then bird.y = GROUND - R; die() end
		if bird.y < -20 then bird.y = -20; bird.v = 0 end
	end
	local function draw()
		world.Position = shake > 0 and UDim2.fromOffset((math.random() - .5) * shake, (math.random() - .5) * shake) or UDim2.new()
		for _, c in ipairs(clouds) do c.f.Position = UDim2.fromOffset(c.x, c.y) end
		cityF.Position = UDim2.fromOffset(-city, 0)
		for _, p in ipairs(pipes) do p.f.Position = UDim2.fromOffset(p.x, 0) end
		teeth.Position = UDim2.fromOffset(-ground, 0)
		birdF.Position = UDim2.fromOffset(bird.x, bird.y); birdF.Rotation = math.deg(bird.rot)
		local sq = 1 + bird.squish * .18
		headPic.Size = UDim2.fromOffset(D / sq, D * sq); headPic.Position = UDim2.fromOffset(60 - D / sq / 2, 60 - D * sq * .636)
		flashF.BackgroundTransparency = 1 - flash * .8
		scoreL.Visible = state == "play" or (state == "dead" and deadT < .5); scoreL.Text = tostring(score)
		readyF.Visible = state == "ready"
		if state == "dead" and deadT > .4 then deadF.GroupTransparency = 1 - math.min(1, (deadT - .4) * 4) else deadF.GroupTransparency = 1 end
		againB.Visible = state == "dead" and deadT > .6
	end
	table.insert(conns, RunService.RenderStepped:Connect(function(dt) update(math.min(.033, dt)); draw() end))
	cv.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then flap() end end)
	againB.Activated:Connect(flap)
	table.insert(conns, UIS.InputBegan:Connect(function(io)
		local k = io.KeyCode
		if k == Enum.KeyCode.Space or k == Enum.KeyCode.Up or k == Enum.KeyCode.W or k == Enum.KeyCode.ButtonA or k == Enum.KeyCode.ButtonR2 then flap() end
	end))
	reset()
	return function() for _, c in ipairs(conns) do c:Disconnect() end end
end
