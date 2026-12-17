-- Johntris: falling blocks in the crew's colours. Hold, next pieces, ghost piece, levels.
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local COLS, ROWS = 10, 20
local SHAPES = {
	I = { { 0, 1 }, { 1, 1 }, { 2, 1 }, { 3, 1 } }, O = { { 1, 0 }, { 2, 0 }, { 1, 1 }, { 2, 1 } }, T = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 2, 1 } },
	S = { { 1, 0 }, { 2, 0 }, { 0, 1 }, { 1, 1 } }, Z = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 2, 1 } }, J = { { 0, 0 }, { 0, 1 }, { 1, 1 }, { 2, 1 } }, L = { { 2, 0 }, { 0, 1 }, { 1, 1 }, { 2, 1 } },
}
local CENTRE = { I = { 1.5, 1.5 }, O = { 1.5, .5 }, T = { 1, 1 }, S = { 1, 1 }, Z = { 1, 1 }, J = { 1, 1 }, L = { 1, 1 } }
local COLOR = { I = Color3.fromRGB(53, 201, 240), O = Color3.fromRGB(245, 197, 24), T = Color3.fromRGB(176, 79, 224), S = Color3.fromRGB(61, 220, 132), Z = Color3.fromRGB(200, 16, 46), J = Color3.fromRGB(47, 111, 214), L = Color3.fromRGB(255, 138, 42) }
local ORDER = { "I", "O", "T", "S", "Z", "J", "L" }

return function(root, ctx)
	local UI = ctx.UI
	local conns = {}
	local grid, bag, nextQ = {}, {}, {}
	local piece, hold, canHold, score, lines, level, over, paused = nil, nil, true, 0, 0, 1, false, false
	local fallT, held, rep = 0, {}, {}
	local best = 0

	local H = math.max(300, root.AbsoluteSize.Y - 150)
	local CS = math.floor(math.min(H / ROWS, (root.AbsoluteSize.X - 360) / COLS))
	local wrap = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 60), Size = UDim2.fromOffset(COLS * CS + 300, ROWS * CS), BackgroundTransparency = 1 }, root)
	local boardF = UI.new("Frame", { Position = UDim2.fromOffset(150, 0), Size = UDim2.fromOffset(COLS * CS, ROWS * CS), BackgroundColor3 = Color3.fromRGB(14, 6, 18), BorderSizePixel = 0 }, wrap)
	UI.stroke(boardF, Color3.fromRGB(123, 63, 209), 3)
	local cells = {}
	for y = 1, ROWS do cells[y] = {} for x = 1, COLS do
		local c = UI.new("Frame", { Position = UDim2.fromOffset((x - 1) * CS, (y - 1) * CS), Size = UDim2.fromOffset(CS - 1, CS - 1), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(30, 16, 36) }, boardF)
		cells[y][x] = c
	end end
	local function side(x, title, h) local f = UI.new("Frame", { Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(130, h), BackgroundColor3 = UI.CARD, BorderSizePixel = 0 }, wrap); UI.corner(f, 10); UI.label(f, title, 16, { Size = UDim2.new(1, 0, 0, 24) }) return f end
	local holdF = side(0, "HOLD", 110)
	local stats = side(0, "", 170); stats.Position = UDim2.fromOffset(0, 124)
	local statL = UI.label(stats, "", 18, { Size = UDim2.new(1, -10, 1, -10), Position = UDim2.fromOffset(5, 5), Font = UI.BODY, TextYAlignment = Enum.TextYAlignment.Top })
	local nextF = side(COLS * CS + 170, "NEXT", 300)
	local function mini(parent, kind, y)
		local fr = UI.new("Frame", { Position = UDim2.fromOffset(15, y), Size = UDim2.fromOffset(100, 60), BackgroundTransparency = 1 }, parent)
		if kind then for _, c in ipairs(SHAPES[kind]) do local b = UI.new("Frame", { Position = UDim2.fromOffset(10 + c[1] * 20, 10 + c[2] * 20), Size = UDim2.fromOffset(19, 19), BackgroundColor3 = COLOR[kind], BorderSizePixel = 0 }, fr); UI.corner(b, 4) end end
		return fr
	end
	local holdMini, nextMinis = nil, {}
	local overF = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(320, 200), BackgroundColor3 = UI.CARD, Visible = false, ZIndex = 5 }, boardF)
	UI.corner(overF, 16); UI.list(overF, Enum.FillDirection.Vertical, 10)
	local overT = UI.label(overF, "GAME OVER", 32, { ZIndex = 6 })
	local overS = UI.label(overF, "", 18, { Font = UI.BODY, ZIndex = 6 })
	local again = UI.button(overF, "Play again", { ZIndex = 6 })

	local function newGrid() grid = {} for y = 1, ROWS do grid[y] = {} end end
	local function takeNext()
		while #nextQ < 4 do
			if #bag == 0 then bag = table.clone(ORDER) for i = #bag, 2, -1 do local j = math.random(i); bag[i], bag[j] = bag[j], bag[i] end end
			table.insert(nextQ, table.remove(bag))
		end
		return table.remove(nextQ, 1)
	end
	local function cellsOf(p) local out = {} for _, c in ipairs(p.cells) do out[#out + 1] = { p.x + c[1], p.y + c[2] } end return out end
	local function fits(p, dx, dy, cs)
		for _, c in ipairs(cs or p.cells) do
			local x, y = p.x + c[1] + (dx or 0), p.y + c[2] + (dy or 0)
			if x < 1 or x > COLS or y > ROWS then return false end
			if y >= 1 and grid[y][x] then return false end
		end
		return true
	end
	local function spawn(kind)
		local cs = {} for _, c in ipairs(SHAPES[kind]) do cs[#cs + 1] = { c[1], c[2] } end
		piece = { kind = kind, cells = cs, x = 4, y = 0 }
		if not fits(piece) then over = true; overF.Visible = true; best = math.max(best, score); overS.Text = ("Score %d · Best %d"):format(score, best); ctx.select(again) end
	end
	local function rotate(dir)
		if not piece or piece.kind == "O" then return end
		local c0 = CENTRE[piece.kind]; local cs = {}
		for _, c in ipairs(piece.cells) do local x, y = c[1] - c0[1], c[2] - c0[2]; cs[#cs + 1] = { math.floor(c0[1] - y * dir + .5), math.floor(c0[2] + x * dir + .5) } end
		for _, kick in ipairs({ 0, -1, 1, -2, 2 }) do
			if fits(piece, kick, 0, cs) then piece.cells = cs; piece.x += kick; return end
		end
	end
	local function lock()
		for _, c in ipairs(cellsOf(piece)) do if c[2] < 1 then over = true else grid[c[2]][c[1]] = piece.kind end end
		local cleared = 0
		local y = ROWS
		while y >= 1 do
			local full = true for x = 1, COLS do if not grid[y][x] then full = false break end end
			if full then table.remove(grid, y); table.insert(grid, 1, {}); cleared += 1 else y -= 1 end
		end
		if cleared > 0 then
			lines += cleared; score += ({ 100, 300, 500, 800 })[math.min(4, cleared)] * level; level = math.floor(lines / 10) + 1
			if cleared >= 4 then ctx.toast("JOHNTRIS! Big John is speechless.") end
		end
		canHold = true
		if over then overF.Visible = true; best = math.max(best, score); overS.Text = ("Score %d · Best %d"):format(score, best); ctx.select(again) return end
		spawn(takeNext())
	end
	local function step() if fits(piece, 0, 1) then piece.y += 1 return true end lock() return false end
	local function hardDrop() local n = 0 while fits(piece, 0, 1) do piece.y += 1; n += 1 end score += n * 2; lock() end
	local function doHold()
		if not canHold then return end
		canHold = false; local k = piece.kind
		if hold then spawn(hold) else spawn(takeNext()) end
		hold = k
	end
	local function draw()
		for y = 1, ROWS do for x = 1, COLS do local k = grid[y][x]; local c = cells[y][x]; c.BackgroundColor3 = k and COLOR[k] or Color3.fromRGB(30, 16, 36); c.BackgroundTransparency = 0 end end
		if piece and not over then
			local gy = 0 while fits(piece, 0, gy + 1) do gy += 1 end
			for _, c in ipairs(cellsOf(piece)) do local y = c[2] + gy if y >= 1 then local cell = cells[y][c[1]]; cell.BackgroundColor3 = COLOR[piece.kind]; cell.BackgroundTransparency = .7 end end
			for _, c in ipairs(cellsOf(piece)) do if c[2] >= 1 then local cell = cells[c[2]][c[1]]; cell.BackgroundColor3 = COLOR[piece.kind]; cell.BackgroundTransparency = 0 end end
		end
		statL.Text = ("SCORE\n%d\n\nLINES\n%d\n\nLEVEL\n%d"):format(score, lines, level)
		if holdMini then holdMini:Destroy() end holdMini = mini(holdF, hold, 30)
		for _, m in ipairs(nextMinis) do m:Destroy() end nextMinis = {}
		for i = 1, 3 do nextMinis[i] = mini(nextF, nextQ[i], 26 + (i - 1) * 88) end
	end
	local function start()
		newGrid(); bag, nextQ, hold, canHold, score, lines, level, over = {}, {}, nil, true, 0, 0, 1, false
		overF.Visible = false; spawn(takeNext()); draw()
	end
	local function act(a)
		if over or not piece then return end
		if a == "L" then if fits(piece, -1, 0) then piece.x -= 1 end
		elseif a == "R" then if fits(piece, 1, 0) then piece.x += 1 end
		elseif a == "D" then if step() then score += 1 end; fallT = 0
		elseif a == "ROT" then rotate(1) elseif a == "ROTL" then rotate(-1)
		elseif a == "DROP" then hardDrop() elseif a == "HOLD" then doHold() end
		draw()
	end
	local KEYMAP = {
		[Enum.KeyCode.Left] = "L", [Enum.KeyCode.A] = "L", [Enum.KeyCode.DPadLeft] = "L",
		[Enum.KeyCode.Right] = "R", [Enum.KeyCode.D] = "R", [Enum.KeyCode.DPadRight] = "R",
		[Enum.KeyCode.Down] = "D", [Enum.KeyCode.S] = "D", [Enum.KeyCode.DPadDown] = "D",
		[Enum.KeyCode.Up] = "ROT", [Enum.KeyCode.X] = "ROT", [Enum.KeyCode.W] = "ROT", [Enum.KeyCode.ButtonA] = "ROT", [Enum.KeyCode.DPadUp] = "ROT",
		[Enum.KeyCode.Z] = "ROTL", [Enum.KeyCode.ButtonL1] = "ROTL",
		[Enum.KeyCode.Space] = "DROP", [Enum.KeyCode.ButtonY] = "DROP",
		[Enum.KeyCode.C] = "HOLD", [Enum.KeyCode.ButtonX] = "HOLD", [Enum.KeyCode.ButtonR1] = "HOLD",
	}
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		if gp and io.KeyCode ~= Enum.KeyCode.ButtonA then return end
		if over and (io.KeyCode == Enum.KeyCode.Space or io.KeyCode == Enum.KeyCode.Return) then start() return end
		local a = KEYMAP[io.KeyCode]; if not a then return end
		if over then return end
		act(a); if a == "L" or a == "R" or a == "D" then held[a] = os.clock() + .17 end
	end))
	table.insert(conns, UIS.InputEnded:Connect(function(io) local a = KEYMAP[io.KeyCode]; if a then held[a] = nil end end))
	-- touch / mouse buttons along the bottom
	local pad = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -10), Size = UDim2.fromOffset(420, 60), BackgroundTransparency = 1 }, root)
	UI.list(pad, Enum.FillDirection.Horizontal, 8)
	for _, b in ipairs({ { "◀", "L" }, { "⟳", "ROT" }, { "▶", "R" }, { "▼", "D" }, { "⤓", "DROP" }, { "H", "HOLD" } }) do
		local btn = UI.button(pad, b[1], { Size = UDim2.fromOffset(62, 56), TextSize = 24, BackgroundColor3 = Color3.fromRGB(60, 30, 70), Selectable = false })
		btn.MouseButton1Down:Connect(function() act(b[2]); if b[2] == "L" or b[2] == "R" or b[2] == "D" then held[b[2]] = os.clock() + .17 end end)
		btn.MouseButton1Up:Connect(function() held[b[2]] = nil end)
		btn.MouseLeave:Connect(function() held[b[2]] = nil end)
	end
	pad.Visible = UIS.TouchEnabled or not UIS.KeyboardEnabled
	again.Activated:Connect(start)
	table.insert(conns, RunService.RenderStepped:Connect(function(dt)
		if over then return end
		fallT += dt
		local speed = math.max(.07, .8 - (level - 1) * .07)
		if fallT >= speed then fallT = 0; step(); draw() end
		for a, t in pairs(held) do if os.clock() >= t then held[a] = os.clock() + .05; act(a) end end
	end))
	start()
	ctx.toast(ctx.usingPad() and "D-pad move · Ⓐ rotate · Ⓨ drop · Ⓧ hold" or "Arrows move · Up rotate · Space drop · C hold")
	return function() for _, c in ipairs(conns) do c:Disconnect() end end
end
