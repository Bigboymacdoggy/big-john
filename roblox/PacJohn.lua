-- Pac-John: eat every pizza slice; the crew chase you. Whole pizzas make them run.
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local MAZE = {
"###################",
"#........#........#",
"#o##.###.#.###.##o#",
"#.................#",
"#.##.#.#####.#.##.#",
"#....#...#...#....#",
"####.###.#.###.####",
"XXX#.#.......#.#XXX",
"####.#.##-##.#.####",
"    ...#GGG#...    ",
"####.#.#####.#.####",
"XXX#.#.......#.#XXX",
"####.#.#####.#.####",
"#........#........#",
"#.##.###.#.###.##.#",
"#o.#.....P.....#.o#",
"##.#.#.#####.#.#.##",
"#....#...#...#....#",
"#.######.#.######.#",
"#.................#",
"###################" }
local C, R = 19, 21
local DIRS = { L = { -1, 0 }, R = { 1, 0 }, U = { 0, -1 }, D = { 0, 1 } }
local OPP = { L = "R", R = "L", U = "D", D = "U" }
local CREW = { { "Jumbo Janice", Color3.fromRGB(255, 61, 127) }, { "Johnny Johnson", Color3.fromRGB(245, 197, 24) }, { "Jeff", Color3.fromRGB(61, 200, 110) }, { "Party John", Color3.fromRGB(53, 201, 240) } }

return function(root, ctx)
	local UI = ctx.UI
	local Look = require(game:GetService("ReplicatedStorage").BJ.JohnLook)
	local conns = {}
	local T = math.floor(math.min((root.AbsoluteSize.Y - 130) / R, (root.AbsoluteSize.X - 40) / C))
	local field = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 100), Size = UDim2.fromOffset(C * T, R * T), BackgroundColor3 = Color3.fromRGB(8, 4, 12), BorderSizePixel = 0 }, root)
	local hud = UI.label(root, "", 22, { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 62), Size = UDim2.fromOffset(C * T, 30) })
	local walls, dots = {}, {}
	local wallC = Color3.fromRGB(255, 40, 90)
	for y = 1, R do for x = 1, C do
		local ch = MAZE[y]:sub(x, x)
		if ch == "#" then local w = UI.new("Frame", { Position = UDim2.fromOffset((x - 1) * T + 2, (y - 1) * T + 2), Size = UDim2.fromOffset(T - 4, T - 4), BackgroundColor3 = Color3.fromRGB(40, 6, 20), BorderSizePixel = 0 }, field); UI.corner(w, 4); UI.stroke(w, wallC, 2) end
		if ch == "-" then UI.new("Frame", { Position = UDim2.fromOffset((x - 1) * T, (y - .5) * T - 2), Size = UDim2.fromOffset(T, 4), BackgroundColor3 = Color3.fromRGB(255, 200, 220), BorderSizePixel = 0 }, field) end
	end end
	local function isWall(x, y, ghost) if y < 1 or y > R then return true end if x < 1 or x > C then return false end local ch = MAZE[y]:sub(x, x) return ch == "#" or ch == "X" or (ch == "-" and not ghost) end
	local pac = UI.head(field, Look.hex(ctx.look().c), T * 1.05); pac.AnchorPoint = Vector2.new(.5, .5); pac.ZIndex = 5
	for _, d in ipairs(pac:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 5 end end
	local ghosts = {}
	for i, c in ipairs(CREW) do local g = UI.head(field, c[2], T * 1.05); g.AnchorPoint = Vector2.new(.5, .5); g.ZIndex = 4; ghosts[i] = { f = g, col = c[2], name = c[1] } end
	local P, score, lives, level, state, scaredT, left, best = {}, 0, 3, 1, "ready", 0, 0, 0
	local want = "L"
	local function placeDots()
		for _, d in pairs(dots) do d.f:Destroy() end dots, left = {}, 0
		for y = 1, R do for x = 1, C do local ch = MAZE[y]:sub(x, x)
			if ch == "." or ch == "o" then
				local big = ch == "o"; local s = big and T * .55 or T * .22
				local f = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset((x - .5) * T, (y - .5) * T), Size = UDim2.fromOffset(s, s), BackgroundColor3 = big and Color3.fromRGB(255, 180, 60) or Color3.fromRGB(255, 220, 140), BorderSizePixel = 0, ZIndex = 2 }, field)
				UI.corner(f, big and 6 or 2); if big then UI.stroke(f, Color3.fromRGB(200, 40, 20), 2) end
				dots[x .. "," .. y] = { f = f, big = big }; left += 1
			end
		end end
	end
	local function reset()
		P = { x = 10, y = 16, fx = 10, fy = 16, dir = "L", t = 0 }; want = "L"
		local starts = { { 9, 10 }, { 10, 10 }, { 11, 10 }, { 10, 8 } }
		for i, g in ipairs(ghosts) do g.x, g.y, g.dir, g.t, g.home, g.eaten = starts[i][1], starts[i][2], "U", 0, (i - 1) * 2.5 + .5, false end
		scaredT = 0
	end
	local function newGame() score, lives, level = 0, 3, 1; placeDots(); reset(); state = "ready" end
	local function canGo(x, y, d, ghost) local v = DIRS[d] return not isWall(x + v[1], y + v[2], ghost) end
	local function wrapX(x) if x < 1 then return C elseif x > C then return 1 end return x end
	local speed = function() return 7 + level * .4 end
	local function moveEnt(e, d, dt, sp, ghost)
		e.t += dt * sp
		while e.t >= 1 do
			e.t -= 1
			if e.choose then e.choose(e) end
			if canGo(e.x, e.y, e.dir, ghost) then e.x = wrapX(e.x + DIRS[e.dir][1]); e.y += DIRS[e.dir][2] else e.t = 0 end
		end
	end
	P.choose = nil
	local function pacChoose()
		if canGo(P.x, P.y, want) then P.dir = want end
		local k = P.x .. "," .. P.y; local dt = dots[k]
		if dt then dt.f:Destroy(); dots[k] = nil; left -= 1; score += dt.big and 50 or 10
			if dt.big then scaredT = math.max(2, 7 - level); for _, g in ipairs(ghosts) do g.scared = true; g.dir = OPP[g.dir] or g.dir end end
		end
	end
	local function ghostChoose(g)
		local opts = {}
		for d, v in pairs(DIRS) do if d ~= OPP[g.dir] and canGo(g.x, g.y, d, true) then opts[#opts + 1] = d end end
		if #opts == 0 then g.dir = OPP[g.dir] return end
		local tx, ty
		if g.eaten then tx, ty = 10, 9 elseif g.scared then g.dir = opts[math.random(#opts)] return
		else
			tx, ty = P.x, P.y
			if g.name == "Johnny Johnson" then tx += DIRS[P.dir][1] * 4; ty += DIRS[P.dir][2] * 4 end
			if g.name == "Jeff" and (math.abs(g.x - P.x) + math.abs(g.y - P.y)) < 8 then tx, ty = 2, 20 end
			if g.name == "Party John" and math.random() < .3 then g.dir = opts[math.random(#opts)] return end
		end
		local best, bd = nil, math.huge
		for _, d in ipairs(opts) do local nx, ny = g.x + DIRS[d][1], g.y + DIRS[d][2]; local dd = (nx - tx) ^ 2 + (ny - ty) ^ 2; if dd < bd then bd, best = dd, d end end
		g.dir = best
		if g.eaten and g.x == 10 and g.y == 9 then g.eaten = false; g.scared = false end
	end
	for _, g in ipairs(ghosts) do g.choose = ghostChoose end
	local function key(io, gp)
		if gp and not io.KeyCode.Name:find("DPad") then return end
		local m = ({ Left = "L", A = "L", DPadLeft = "L", Right = "R", D = "R", DPadRight = "R", Up = "U", W = "U", DPadUp = "U", Down = "D", S = "D", DPadDown = "D" })[io.KeyCode.Name]
		if io.KeyCode == Enum.KeyCode.Thumbstick1 then local p = io.Position; if math.abs(p.X) > .5 then m = p.X > 0 and "R" or "L" elseif math.abs(p.Y) > .5 then m = p.Y > 0 and "U" or "D" end end
		if m then want = m; if state == "ready" then state = "play" end end
		if (io.KeyCode == Enum.KeyCode.Space or io.KeyCode == Enum.KeyCode.ButtonA) and state == "over" then newGame() end
	end
	table.insert(conns, UIS.InputBegan:Connect(key)); table.insert(conns, UIS.InputChanged:Connect(function(io, gp) if io.KeyCode == Enum.KeyCode.Thumbstick1 then key(io, gp) end end))
	-- swipe and on-screen arrows for touch
	local pad = UI.new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.fromOffset(180, 120), BackgroundTransparency = 1, Visible = UIS.TouchEnabled }, root)
	for _, b in ipairs({ { "▲", "U", 60, 0 }, { "◀", "L", 0, 60 }, { "▼", "D", 60, 60 }, { "▶", "R", 120, 60 } }) do
		local btn = UI.button(pad, b[1], { Position = UDim2.fromOffset(b[3], b[4]), Size = UDim2.fromOffset(56, 56), TextSize = 22, BackgroundColor3 = Color3.fromRGB(60, 30, 70), Selectable = false })
		btn.MouseButton1Down:Connect(function() want = b[2]; if state ~= "play" and state ~= "dying" then if state == "over" then newGame() end state = "play" end end)
	end
	table.insert(conns, RunService.RenderStepped:Connect(function(dt)
		dt = math.min(dt, 1 / 30)
		if state == "play" then
			P.choose = pacChoose; moveEnt(P, P.dir, dt, speed(), false)
			if scaredT > 0 then scaredT -= dt; if scaredT <= 0 then for _, g in ipairs(ghosts) do g.scared = false end end end
			for _, g in ipairs(ghosts) do
				if g.home > 0 then g.home -= dt; if g.home <= 0 then g.x, g.y = 10, 8 end
				else moveEnt(g, g.dir, dt, g.eaten and 14 or g.scared and 4.5 or (speed() - .6), true) end
				if g.home <= 0 and g.x == P.x and g.y == P.y then
					if g.scared and not g.eaten then g.eaten = true; g.scared = false; score += 200; ctx.toast(g.name .. " has had enough pizza.")
					elseif not g.eaten then state = "dying"; lives -= 1
						task.delay(1.2, function() if lives <= 0 then state = "over"; best = math.max(best, score) else reset(); state = "ready" end end)
					end
				end
			end
			if left <= 0 then level += 1; placeDots(); reset(); state = "ready"; ctx.toast("Level " .. level .. "! The crew are faster.") end
		end
		local function pos(e) local v = DIRS[e.dir]; local t = (state == "play" and e.t or 0); if not canGo(e.x, e.y, e.dir, e ~= P) then t = 0 end return UDim2.fromOffset((e.x - .5 + v[1] * t) * T, (e.y - .5 + v[2] * t) * T) end
		pac.Position = pos(P); pac.Rotation = ({ L = 0, R = 0, U = 0, D = 0 })[P.dir]
		for _, g in ipairs(ghosts) do g.f.Position = pos(g); g.f.BackgroundColor3 = g.eaten and Color3.fromRGB(40, 40, 60) or g.scared and (scaredT < 1.5 and math.floor(os.clock() * 6) % 2 == 0 and Color3.new(1, 1, 1) or Color3.fromRGB(60, 80, 230)) or g.col end
		hud.Text = state == "over" and ("GAME OVER · Score %d · Best %d · Ⓐ / Space to play again"):format(score, best) or state == "ready" and ("Score %d · Lives %d · Press an arrow to start"):format(score, lives) or ("Score %d · Lives %d · Level %d"):format(score, lives, level)
	end))
	newGame()
	return function() for _, c in ipairs(conns) do c:Disconnect() end end
end
