local Snd = require(game:GetService("ReplicatedStorage"):WaitForChild("BJ"):WaitForChild("Snd"))
-- Pac-John, ported from the website: same maze, speeds, scatter/chase timing, each crew member's chase style,
-- whole pizzas, bonus cup, extra life at 10,000, levels.
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local MAZE = { "###################", "#........#........#", "#o##.###.#.###.##o#", "#.................#", "#.##.#.#####.#.##.#", "#....#...#...#....#", "####.###.#.###.####", "XXX#.#.......#.#XXX", "####.#.##-##.#.####", "    ...#GGG#...    ", "####.#.#####.#.####", "XXX#.#.......#.#XXX", "####.#.#####.#.####", "#........#........#", "#.##.###.#.###.##.#", "#o.#.....P.....#.o#", "##.#.#.#####.#.#.##", "#....#...#...#....#", "#.######.#.######.#", "#.................#", "###################" }
local C, R, T, TOP = 19, 21, 24, 48
local W, H = C * T, R * T + TOP + 40
local function ch(x, y) local row = MAZE[y + 1]; if not row then return nil end return row:sub(x + 1, x + 1) end
local function wall(x, y) if y < 0 or y >= R then return true end if x < 0 or x >= C then return ch(x < 0 and 0 or C - 1, y) ~= " " end local c = ch(x, y) return c == "#" or c == "X" end
local function isDoor(x, y) return ch(x, y) == "-" end
local CREW = { { name = "Jumbo Janice", look = { c = "#e0569b", h = "bow" }, corner = { C - 2, -2 }, home = { 9, 9 }, exitDelay = 0 }, { name = "Johnny Johnson", look = { c = "#e8b31a", h = "chef" }, corner = { 1, -2 }, home = { 8, 9 }, exitDelay = 3 }, { name = "Jeff", look = { c = "#2f9d55", h = "cap" }, corner = { C - 1, R }, home = { 10, 9 }, exitDelay = 7 }, { name = "Party John", look = { c = "#2f6fd6", h = "party" }, corner = { 0, R }, home = { 9, 9 }, exitDelay = 11 } }
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

return function(root, ctx)
	local UI, LS, Art = ctx.UI, ctx.LS, ctx.UI.Art
	LS.ready()
	root.BackgroundColor3 = rgb(7, 4, 10)
	local conns = {}
	local look = ctx.look()
	local best, muted = LS.get("bj_pac_best", 0), LS.get("bj_pac_mute", false)
	local function tone(f1, f2, d, type, v, t0) if muted then return end Snd.tone(f1, f2, d, type or "square", v or .05, t0) end
	local waka = 0
	local sfx = { eat = function() waka = 1 - waka; tone(waka == 1 and 330 or 480, waka == 1 and 480 or 330, .07, "triangle", .06) end, power = function() tone(200, 800, .4, "sawtooth", .05) end, ghost = function() tone(300, 1500, .3, "square", .06) end,
		die = function() for i = 0, 7 do tone(700 - i * 70, 600 - i * 70, .12, "square", .05, i * .12) end end, start = function() for i, f in ipairs({ 523, 659, 784, 659, 784, 1047 }) do tone(f, f, .15, "square", .05, (i - 1) * .15) end end,
		bonus = function() tone(600, 1200, .2, "triangle", .08) end, life = function() for i, f in ipairs({ 784, 988, 1175 }) do tone(f, f, .12, "triangle", .06, (i - 1) * .1) end end }
	local dots, pl, gh, score, lives, level, state, stateT, fright, eatChain, modeT, scatter, bonus, dotsEaten, extra, msg, msgT = nil, nil, nil, 0, 0, 1, "title", 0, 0, 0, 0, true, nil, 0, false, "", 0
	local sb; sb = ctx.headerButton(muted and "Sound off" or "Sound on", function() muted = not muted; LS.set("bj_pac_mute", muted); sb.Text = muted and "Sound off" or "Sound on" end)
	if sb then sb.Size = UDim2.fromOffset(86, 34); sb.TextSize = 13 end

	------------------------------------------------------------ the canvas
	local touch = UIS.TouchEnabled
	local stage = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, touch and -140 or -44) }, root)
	local cv = UI.new("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, 0), Size = UDim2.fromOffset(W, H), BackgroundColor3 = rgb(7, 4, 10), BorderSizePixel = 0, ClipsDescendants = true, Selectable = false }, stage)
	local sc = UI.new("UIScale", {}, cv)
	local function fit() local s = math.min(stage.AbsoluteSize.X / W, math.min(stage.AbsoluteSize.Y, 860) / H) sc.Scale = math.max(.3, s) end
	table.insert(conns, stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)); fit()
	local board = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, TOP), Size = UDim2.fromOffset(C * T, R * T) }, cv)
	UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.PAC and Art.id(Art.PAC.maze) or "", Size = UDim2.fromScale(1, 1) }, board)
	if not (Art.PAC and Art.PAC.maze) then -- until the picture is uploaded, draw plain wall blocks
		for y = 0, R - 1 do for x = 0, C - 1 do if ch(x, y) == "#" then local f = UI.new("Frame", { BackgroundColor3 = rgb(255, 61, 90), BackgroundTransparency = .7, BorderSizePixel = 0, Position = UDim2.fromOffset(x * T + 2, y * T + 2), Size = UDim2.fromOffset(T - 4, T - 4) }, board) end end end
		UI.new("Frame", { BackgroundColor3 = rgb(255, 208, 216), BorderSizePixel = 0, Position = UDim2.fromOffset(9 * T + 2, 8 * T + T / 2 - 2), Size = UDim2.fromOffset(T - 4, 4) }, board)
	end
	local dotF = {}
	for y = 0, R - 1 do dotF[y] = {} for x = 0, C - 1 do
		local c = ch(x, y)
		if c == "." then
			dotF[y][x] = Art.PAC and UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.id(Art.PAC.slice), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(x * T + T / 2, y * T + T / 2), Size = UDim2.fromOffset(10, 10) }, board)
				or UI.new("Frame", { BackgroundColor3 = rgb(245, 194, 107), BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(x * T + T / 2, y * T + T / 2), Size = UDim2.fromOffset(6, 6) }, board)
		elseif c == "o" then
			local f = Art.PAC and UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.id(Art.PAC.pizza), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(x * T + T / 2, y * T + T / 2), Size = UDim2.fromOffset(18, 18) }, board)
				or UI.new("Frame", { BackgroundColor3 = rgb(214, 64, 43), BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(x * T + T / 2, y * T + T / 2), Size = UDim2.fromOffset(16, 16) }, board)
			if f:IsA("Frame") then UI.corner(f, 8) end
			f:SetAttribute("big", true); dotF[y][x] = f
		end
	end end
	local bonusF = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.PAC and Art.id(Art.PAC.bonus) or "", BackgroundColor3 = rgb(200, 16, 46), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(9 * T + T / 2, 11 * T + T / 2 - 2), Size = UDim2.fromOffset(16, 24), Visible = false }, board)
	-- crew sprites (1.85 tiles, the head sits low like the website's)
	local S = T * 1.85
	local ghostF = {}
	for i, g in ipairs(CREW) do
		local f = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(S, S) }, board)
		local normal = Art.head(f, g.look, S)
		local scared = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.CREW and Art.id(Art.CREW.scared) or "", ImageColor3 = Art.CREW and UI.WHITE or rgb(59, 70, 214), Size = UDim2.fromScale(1, 1), Visible = false }, f)
		local flashI = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.CREW and Art.id(Art.CREW.scaredFlash) or "", Size = UDim2.fromScale(1, 1), Visible = false }, f)
		if not Art.CREW then scared.Image = Art.id(Art.HEAD["#8c8c96"]); flashI.Image = Art.id(Art.HEAD["#8c8c96"]); flashI.ImageColor3 = rgb(240, 240, 250) end
		local eyes = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(16, 10), Visible = false }, board)
		local pupils = {}
		for k, ex in ipairs({ -4, 4 }) do
			local e = UI.new("Frame", { BackgroundColor3 = UI.WHITE, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(8 + ex, 1), Size = UDim2.fromOffset(6.8, 8.4) }, eyes); UI.corner(e, 4)
			pupils[k] = UI.new("Frame", { BackgroundColor3 = rgb(17, 17, 17), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(8 + ex, 1), Size = UDim2.fromOffset(3.6, 3.6), ZIndex = 2 }, eyes); UI.corner(pupils[k], 2)
		end
		ghostF[i] = { f = f, normal = normal, scared = scared, flash = flashI, eyes = eyes, pupils = pupils }
	end
	-- Big John: your own head. Faces left by flipping the picture, like the website
	local plF = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(80, 80), ZIndex = 3 }, board)
	local PD = T * 1.1 / .64
	local plHead = Art.head(plF, look, PD, { Position = UDim2.fromOffset(40 - PD / 2, 40 - PD * .636), ZIndex = 3 })
	local function flip(on) for _, im in ipairs(plHead:GetChildren()) do if im:IsA("ImageLabel") then im.ImageRectOffset = on and Vector2.new(256, 0) or Vector2.zero; im.ImageRectSize = on and Vector2.new(-256, 256) or Vector2.zero end end end
	-- HUD
	local scoreL = UI.label(cv, "0", 20, { FontFace = UI.H, TextColor3 = UI.WHITE, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(10, 14), Size = UDim2.fromOffset(200, 24), TextWrapped = false })
	local bestL = UI.label(cv, "BEST 0", 12, { TextColor3 = rgb(255, 138, 154), Position = UDim2.fromOffset(0, 10), Size = UDim2.fromOffset(W, 14) })
	local levelL = UI.label(cv, "LEVEL 1", 12, { TextColor3 = UI.WHITE, Position = UDim2.fromOffset(0, 26), Size = UDim2.fromOffset(W, 14) })
	local livesF = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, cv)
	local msgL = UI.label(board, "", 18, { FontFace = UI.H, TextColor3 = rgb(127, 227, 255), AnchorPoint = Vector2.new(.5, 1), Size = UDim2.fromOffset(120, 22), ZIndex = 5, Visible = false })
	local midL = UI.label(cv, "", 20, { FontFace = UI.H, Position = UDim2.fromOffset(0, TOP + 11 * T + 2), Size = UDim2.fromOffset(W, 24), ZIndex = 5 })
	local panelF = UI.new("Frame", { BackgroundColor3 = rgb(7, 4, 10), BackgroundTransparency = .14, Position = UDim2.fromOffset(30, TOP + 6 * T), Size = UDim2.fromOffset(W - 60, T * 7), ZIndex = 6 }, cv)
	UI.stroke(panelF, rgb(255, 61, 90), 3)
	local pl1 = UI.label(panelF, "PAC-JOHN", 30, { FontFace = UI.H, TextColor3 = UI.HI, Position = UDim2.fromOffset(0, 1.8 * T - 28), Size = UDim2.new(1, 0, 0, 36), ZIndex = 7 })
	local pl2 = UI.label(panelF, "", 15, { FontFace = UI.TB, TextColor3 = UI.WHITE, Position = UDim2.fromOffset(0, 3.4 * T - 16), Size = UDim2.new(1, 0, 0, 20), ZIndex = 7 })
	local pl3 = UI.label(panelF, "", 15, { FontFace = UI.TB, TextColor3 = UI.WHITE, Position = UDim2.fromOffset(0, 4.4 * T - 16), Size = UDim2.new(1, 0, 0, 20), ZIndex = 7 })
	local pl4 = UI.label(panelF, "", 15, { TextColor3 = rgb(255, 138, 154), Position = UDim2.fromOffset(0, 6 * T - 16), Size = UDim2.new(1, 0, 0, 20), ZIndex = 7 })
	UI.label(cv, "Jumbo Janice · Johnny Johnson · Jeff · Party John", 11, { FontFace = UI.TB, TextColor3 = UI.WHITE, TextTransparency = .5, Position = UDim2.fromOffset(0, H - 24), Size = UDim2.fromOffset(W, 16) })
	-- phone pad, and the tip line
	local pad = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -10), Size = UDim2.fromOffset(204, 118), Visible = touch }, root)
	UI.label(root, "Arrow keys or WASD to move (D-pad or stick on a controller). Eat a whole pizza to scare the crew, then chase them.", 13, { FontFace = UI.T, TextColor3 = rgb(170, 153, 153), AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -8), Size = UDim2.new(1, -20, 0, 20), Visible = not touch })

	------------------------------------------------------------ the game (same rules and numbers as the website)
	local function resetDots()
		dots = {}
		for y = 0, R - 1 do dots[y] = {} for x = 0, C - 1 do local c = ch(x, y); dots[y][x] = c == "." and 1 or c == "o" and 2 or 0 end end
	end
	local function count() local n = 0 for y = 0, R - 1 do for x = 0, C - 1 do if dots[y][x] > 0 then n += 1 end end end return n end
	local function place()
		pl = { x = 9, y = 15, px = 9, py = 15, dx = 0, dy = 0, want = { -1, 0 }, mouth = 0, face = -1 }
		gh = {}
		for i, g in ipairs(CREW) do
			local first = i == 1
			gh[i] = { i = i - 1, corner = g.corner, home = g.home, exitDelay = g.exitDelay, x = first and 9 or g.home[1], y = first and 7 or 9, px = first and 9 or g.home[1], py = first and 7 or 9, dx = first and -1 or 0, dy = 0, state = first and "out" or "home", t = 0, eaten = false, immune = false }
		end
		fright = 0; modeT = 0; scatter = true
	end
	local function newGame() score = 0; lives = 3; level = 1; extra = false; resetDots(); dotsEaten = 0; place(); state = "ready"; stateT = 0; sfx.start() end
	local function SPEED() return 7.2 + math.min(2, level * .25) end
	local function speedOf(g)
		if g.state == "eyes" then return 15 end
		if fright > 0 and not g.eaten and not g.immune and g.state == "out" then return 4.2 end
		if g.state == "home" or g.state == "leaving" then return 4 end
		if g.y == 9 and (g.x < 4 or g.x > 14) then return 3.5 end
		if fright > 0 and not g.eaten then return 4.2 end
		return 6.0 + math.min(2.4, level * .35)
	end
	local function opposite(a, b) return a[1] == -b[1] and a[2] == -b[2] end
	local function canGo(x, y, d, ghost)
		local nx, ny = x + d[1], y + d[2]
		if ny == 9 and (nx < 0 or nx >= C) then return true end
		if isDoor(nx, ny) then return (ghost and ghost.state ~= "out") or (ghost and ghost.state == "eyes") or false end
		if ch(nx, ny) == "G" then return ghost and (ghost.state == "eyes" or ghost.state == "home") or false end
		return not wall(nx, ny)
	end
	local function stepEntity(e, spd, dt, choose)
		local dist = spd * dt
		local guard = 0
		while dist > 0 and guard < 20 do
			guard += 1
			local tx, ty = e.x + e.dx, e.y + e.dy
			local rem = math.abs(tx - e.px) + math.abs(ty - e.py)
			if e.dx == 0 and e.dy == 0 then choose(e); if e.dx == 0 and e.dy == 0 then return end continue end
			if dist < rem then e.px += e.dx * dist; e.py += e.dy * dist; return end
			dist -= rem; e.x = tx; e.y = ty; e.px = tx; e.py = ty
			if e.x < -1 then e.x = C; e.px = C elseif e.x > C then e.x = -1; e.px = -1 end
			choose(e)
		end
	end
	local function eatAt(x, y)
		if not dots[y] or not dots[y][x] or dots[y][x] == 0 then return end
		local v = dots[y][x]; dots[y][x] = 0; dotsEaten += 1
		if v == 1 then score += 10; sfx.eat() else
			score += 50; fright = math.max(3, 8 - level * .7); eatChain = 0; sfx.power()
			for _, g in ipairs(gh) do if g.state == "out" and not g.eaten then g.dx = -g.dx; g.dy = -g.dy end end
		end
		if dotsEaten == 70 or dotsEaten == 150 then bonus = { x = 9, y = 11, t = 9 } end
		if not extra and score >= 10000 then extra = true; lives += 1; sfx.life() end
		if count() == 0 then state = "clear"; stateT = 0 end
	end
	local function chooseP(e)
		if e.y == 9 and (e.x < 0 or e.x >= C) then return end
		if canGo(e.x, e.y, e.want) then e.dx = e.want[1]; e.dy = e.want[2] elseif not canGo(e.x, e.y, { e.dx, e.dy }) then e.dx = 0; e.dy = 0 end
		eatAt(e.x, e.y)
	end
	local function target(g)
		local p = pl
		if g.state == "eyes" then return { 9, 9 } end
		if scatter then return g.corner end
		if g.i == 0 then return { p.x, p.y } end
		if g.i == 1 then return { p.x + pl.dx * 4, p.y + pl.dy * 4 } end
		if g.i == 2 then local d = math.sqrt((g.x - p.x) ^ 2 + (g.y - p.y) ^ 2) return d > 7 and { p.x, p.y } or g.corner end
		local a = gh[1]
		return { p.x + pl.dx * 2 * 2 - a.x + p.x, p.y + pl.dy * 2 * 2 - a.y + p.y }
	end
	local function chooseG(g)
		if g.y == 9 and (g.x < 0 or g.x >= C) then return end
		if g.state == "eyes" and g.x == 9 and g.y == 9 then g.state = "leaving"; g.eaten = false; g.immune = fright > 0 end
		if g.state == "leaving" or (g.state == "home" and g.t > g.exitDelay) then
			g.state = "leaving"
			if g.x ~= 9 then g.dx = math.sign(9 - g.x); g.dy = 0 return end
			if g.y > 7 then g.dx = 0; g.dy = -1 return end
			g.state = "out"; g.dx = -1; g.dy = 0
		end
		if g.state == "home" then g.dx = 0; g.dy = g.y == 9 and 0 or 1 return end
		local dirs = {}
		for _, d in ipairs({ { 0, -1 }, { -1, 0 }, { 0, 1 }, { 1, 0 } }) do if not opposite(d, { g.dx, g.dy }) and canGo(g.x, g.y, d, g) then table.insert(dirs, d) end end
		if #dirs == 0 then g.dx = -g.dx; g.dy = -g.dy return end
		if fright > 0 and not g.eaten and not g.immune and g.state == "out" then local d = dirs[math.random(#dirs)]; g.dx = d[1]; g.dy = d[2] return end
		local t = target(g); local bestD, bd = nil, 1e9
		for _, d in ipairs(dirs) do local dd = (g.x + d[1] - t[1]) ^ 2 + (g.y + d[2] - t[2]) ^ 2 if dd < bd then bd = dd; bestD = d end end
		g.dx = bestD[1]; g.dy = bestD[2]
	end
	local function update(dt)
		stateT += dt
		if state == "title" or state == "over" then return end
		if state == "ready" then if stateT > 2 then state = "play" end return end
		if state == "dying" then
			if stateT > 2 then lives -= 1; if lives <= 0 then state = "over"; stateT = 0; if score > best then best = score; LS.set("bj_pac_best", best) end else place(); state = "ready"; stateT = 0 end end
			return
		end
		if state == "clear" then if stateT > 2 then level += 1; resetDots(); dotsEaten = 0; place(); state = "ready"; stateT = 0 end return end
		if fright > 0 then fright -= dt; if fright <= 0 then eatChain = 0; for _, g in ipairs(gh) do g.immune = false end end
		else
			modeT += dt
			local sc2 = (modeT % 27) < 7
			if sc2 ~= scatter then scatter = sc2; for _, g in ipairs(gh) do if g.state == "out" then g.dx = -g.dx; g.dy = -g.dy end end end
		end
		if bonus then bonus.t -= dt; if bonus.t <= 0 then bonus = nil end end
		local spd = SPEED() * ((pl.y == 9 and (pl.x < 3 or pl.x > 15)) and .9 or 1)
		stepEntity(pl, spd, dt, chooseP)
		if pl.dx ~= 0 or pl.dy ~= 0 then pl.mouth += dt * 14; pl.face = pl.dx ~= 0 and pl.dx or pl.face end
		if bonus and math.abs(pl.px - bonus.x) < .6 and math.abs(pl.py - bonus.y) < .6 then score += 200 * level; bonus = nil; sfx.bonus(); msg = "+" .. 200 * level; msgT = 1 end
		for _, g in ipairs(gh) do
			g.t += dt; stepEntity(g, speedOf(g), dt, chooseG)
			if g.state == "out" and math.abs(g.px - pl.px) < .6 and math.abs(g.py - pl.py) < .6 then
				if fright > 0 and not g.eaten and not g.immune then g.eaten = true; g.state = "eyes"; eatChain += 1; local pts = 200 * 2 ^ (eatChain - 1); score += pts; msg = "+" .. pts; msgT = 1; sfx.ghost()
				elseif not g.eaten then state = "dying"; stateT = 0; sfx.die() return end
			end
		end
	end
	local livesN = -1
	local function draw(t, dt)
		for y = 0, R - 1 do for x = 0, C - 1 do local f = dotF[y][x] if f then local v = dots and dots[y][x] or 0; f.Visible = v > 0 and (v == 1 or math.sin(t * 8) > -.3) end end end
		bonusF.Visible = bonus ~= nil
		local showCrew = gh and (state ~= "dying" or stateT < .6)
		for i, G in ipairs(ghostF) do
			local g = gh and gh[i]
			if not g or not showCrew then G.f.Visible = false; G.eyes.Visible = false
			else
				local X, Y = g.px * T + T / 2, g.py * T + T / 2
				local scared = fright > 0 and not g.eaten and not g.immune and g.state ~= "eyes"
				local fl = scared and fright < 2 and math.sin(t * 16) > 0
				if g.state == "eyes" then
					G.f.Visible = false; G.eyes.Visible = true; G.eyes.Position = UDim2.fromOffset(X, Y - 4)
					for k, ex in ipairs({ -4, 4 }) do G.pupils[k].Position = UDim2.fromOffset(8 + ex + g.dx * 2, 1 + g.dy * 2) end
				else
					G.eyes.Visible = false; G.f.Visible = true
					local bob = math.sin(t * 10 + g.i) * 1.2
					G.f.Position = UDim2.fromOffset(X - S / 2, Y - S * .66 + bob)
					G.normal.Visible = not scared; G.scared.Visible = scared and not fl; G.flash.Visible = scared and fl
				end
			end
		end
		plF.Visible = pl ~= nil
		if pl then
			local X, Y = pl.px * T + T / 2, pl.py * T + T / 2
			plF.Position = UDim2.fromOffset(X, Y); plF.Visible = true
			if state == "dying" then
				local k = math.max(0, 1 - (stateT - .6) / 1.2)
				plF.Rotation = math.deg(stateT * 10); plF.Size = UDim2.fromOffset(80 * k, 80 * k)
				plHead.Size = UDim2.fromOffset(PD * k, PD * k); plHead.Position = UDim2.fromOffset(40 * k - PD * k / 2, 40 * k - PD * k * .636)
			else
				flip(pl.face < 0)
				local ang = pl.dy ~= 0 and (pl.dy > 0 and 90 or -90) * (pl.face < 0 and -1 or 1) or 0
				plF.Rotation = ang * (pl.face < 0 and -1 or 1); plF.Size = UDim2.fromOffset(80, 80)
				local s = 1 + math.abs(math.sin(pl.mouth)) * .12
				plHead.Size = UDim2.fromOffset(PD * s, PD / s); plHead.Position = UDim2.fromOffset(40 - PD * s / 2, 40 - PD / s * .636)
			end
		end
		scoreL.Text = tostring(score or 0); bestL.Text = "BEST " .. math.max(best, score or 0); levelL.Text = "LEVEL " .. (level or 1)
		if livesN ~= lives then
			livesN = lives; livesF:ClearAllChildren()
			for i = 0, (lives or 0) - 2 do Art.icon(livesF, { c = "#c8102e" }, 20, { Position = UDim2.fromOffset(W - 30 - i * 24, 12) }) end
		end
		if msgT > 0 and msg ~= "" then msgT -= dt; msgL.Visible = true; msgL.Text = msg; msgL.Position = UDim2.fromOffset(pl.px * T + T / 2, pl.py * T - 6) else msgL.Visible = false end
		if state == "ready" then midL.Visible = true; midL.Text = "READY!"; midL.TextColor3 = UI.HI
		elseif state == "clear" then midL.Visible = math.sin(t * 12) > 0; midL.Text = "LEVEL CLEAR!"; midL.TextColor3 = rgb(127, 227, 255)
		else midL.Visible = false end
		panelF.Visible = state == "title" or state == "over"
		if state == "title" then pl1.Text = "PAC-JOHN"; pl2.Text = "Eat every pizza slice."; pl3.Text = "Whole pizzas scare the crew."
		elseif state == "over" then pl1.Text = "GAME OVER"; pl2.Text = "Score " .. score; pl3.Text = score >= best and "New best!" or ("Best " .. best) end
		pl4.Text = "Tap or press any key"; pl4.Visible = math.sin(t * 5) > -.3
	end
	local tt = 0
	table.insert(conns, RunService.RenderStepped:Connect(function(dt) dt = math.min(.033, dt); tt += dt; update(dt); draw(tt, dt) end))

	------------------------------------------------------------ input
	local function want(d) if pl then pl.want = d end end
	local function anyStart() if state == "title" or (state == "over" and stateT > 1) then newGame() return true end return false end
	local DIRS = { Up = { 0, -1 }, W = { 0, -1 }, Down = { 0, 1 }, S = { 0, 1 }, Left = { -1, 0 }, A = { -1, 0 }, Right = { 1, 0 }, D = { 1, 0 }, DPadUp = { 0, -1 }, DPadDown = { 0, 1 }, DPadLeft = { -1, 0 }, DPadRight = { 1, 0 } }
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		if io.UserInputType == Enum.UserInputType.Keyboard or io.UserInputType.Name:find("Gamepad") then
			if io.KeyCode == Enum.KeyCode.ButtonB then return end
			if anyStart() then return end
			local d = DIRS[io.KeyCode.Name]; if d then want(d) end
		end
	end))
	table.insert(conns, UIS.InputChanged:Connect(function(io)
		if io.KeyCode == Enum.KeyCode.Thumbstick1 then local v = io.Position; if v.Magnitude > .6 then want(math.abs(v.X) > math.abs(v.Y) and { math.sign(v.X), 0 } or { 0, -math.sign(v.Y) }) end end
	end))
	local sw = nil
	cv.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then if anyStart() then return end sw = io.Position end end)
	table.insert(conns, UIS.InputChanged:Connect(function(io)
		if not sw or not (io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseMovement) then return end
		local d = io.Position - sw
		if d.Magnitude > 24 then want(math.abs(d.X) > math.abs(d.Y) and { math.sign(d.X), 0 } or { 0, math.sign(d.Y) }); sw = io.Position end
	end))
	table.insert(conns, UIS.InputEnded:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then sw = nil end end))
	for _, d in ipairs({ { "▲", { 0, -1 }, 1, 0 }, { "◀", { -1, 0 }, 0, 1 }, { "▼", { 0, 1 }, 1, 1 }, { "▶", { 1, 0 }, 2, 1 } }) do
		local b = UI.button(pad, d[1], { BackgroundColor3 = rgb(31, 16, 24), TextSize = 22, Position = UDim2.fromOffset(d[3] * 70, d[4] * 62), Size = UDim2.fromOffset(64, 56) })
		b.Border.Color = rgb(74, 42, 58); b.UICorner.CornerRadius = UDim.new(0, 14)
		b.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then if anyStart() then return end want(d[2]) end end)
	end
	resetDots()
	return function() for _, c in ipairs(conns) do c:Disconnect() end end
end
