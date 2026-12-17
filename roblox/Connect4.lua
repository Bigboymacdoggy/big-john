-- Connect 4 against Big John: Easy, Medium or Hard (he thinks further ahead each time).
local COLS, ROWS = 7, 6
local YOU, BJ = 1, 2
local LINES = { think = { "Hmm.", "Bold.", "Interesting choice.", "Go on then." }, win = { "Four in a row. Obviously.", "Too easy.", "Big John wins again." }, lose = { "Fine. You win. This time.", "That was luck.", "Rematch. Now." }, draw = { "A draw. Boring." } }
local pick = function(t) return t[math.random(#t)] end

local function winner(b)
	for c = 1, COLS do for r = 1, ROWS do local v = b[c][r]
		if v ~= 0 then
			for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 } }) do
				local ok = true
				for k = 1, 3 do local cc, rr = c + d[1] * k, r + d[2] * k if cc > COLS or rr < 1 or rr > ROWS or b[cc][rr] ~= v then ok = false break end end
				if ok then return v end
			end
		end
	end end
	return 0
end
local function full(b) for c = 1, COLS do if b[c][ROWS] == 0 then return false end end return true end
local function drop(b, c, v) for r = 1, ROWS do if b[c][r] == 0 then b[c][r] = v return r end end end
local function undo(b, c) for r = ROWS, 1, -1 do if b[c][r] ~= 0 then b[c][r] = 0 return end end end
local function score(b)
	local s = 0
	for r = 1, ROWS do if b[4][r] == BJ then s += 3 elseif b[4][r] == YOU then s -= 3 end end
	for c = 1, COLS do for r = 1, ROWS do
		for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 } }) do
			local me, them, ok = 0, 0, true
			for k = 0, 3 do local cc, rr = c + d[1] * k, r + d[2] * k if cc > COLS or rr < 1 or rr > ROWS then ok = false break end local v = b[cc][rr] if v == BJ then me += 1 elseif v == YOU then them += 1 end end
			if ok then
				if them == 0 then s += ({ 0, 1, 5, 50, 1000 })[me + 1] end
				if me == 0 then s -= ({ 0, 1, 6, 60, 1000 })[them + 1] end
			end
		end
	end end
	return s
end
local ORDER = { 4, 3, 5, 2, 6, 1, 7 }
local function minimax(b, depth, a, z, maxing)
	local w = winner(b)
	if w == BJ then return 100000 + depth end
	if w == YOU then return -100000 - depth end
	if depth == 0 or full(b) then return score(b) end
	if maxing then
		local best = -math.huge
		for _, c in ipairs(ORDER) do if b[c][ROWS] == 0 then drop(b, c, BJ); best = math.max(best, minimax(b, depth - 1, a, z, false)); undo(b, c); a = math.max(a, best); if a >= z then break end end end
		return best
	else
		local best = math.huge
		for _, c in ipairs(ORDER) do if b[c][ROWS] == 0 then drop(b, c, YOU); best = math.min(best, minimax(b, depth - 1, a, z, true)); undo(b, c); z = math.min(z, best); if a >= z then break end end end
		return best
	end
end

return function(root, ctx)
	local UI = ctx.UI
	local UIS = game:GetService("UserInputService")
	local conns = {}
	local board, turn, over, diff, busy = nil, YOU, false, 2, false
	local wins, losses = 0, 0
	local DIFFS = { { "Easy", 1 }, { "Medium", 4 }, { "Hard", 6 } }

	local top = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(150, 56), Size = UDim2.new(1, -300, 0, 46) }, root)
	UI.list(top, Enum.FillDirection.Horizontal, 8)
	UI.label(top, "CONNECT 4", 30, { Size = UDim2.fromOffset(200, 40) })
	local diffBtn = UI.button(top, "Medium", { Size = UDim2.fromOffset(120, 40), TextSize = 16, BackgroundColor3 = Color3.fromRGB(60, 30, 70) })
	local newBtn = UI.button(top, "New game", { Size = UDim2.fromOffset(130, 40), TextSize = 16, BackgroundColor3 = UI.GREEN })
	local talkRow = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 106), Size = UDim2.fromOffset(560, 40), BackgroundTransparency = 1 }, root)
	UI.list(talkRow, Enum.FillDirection.Horizontal, 8); UI.head(talkRow, UI.RED, 36)
	local talk = UI.label(talkRow, "", 18, { Size = UDim2.fromOffset(500, 36), Font = UI.BODY, BackgroundColor3 = UI.WHITE, BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(30, 30, 30), TextXAlignment = Enum.TextXAlignment.Left }); UI.corner(talk, 12); UI.pad(talk, 6)
	local function say(t) talk.Text = t end

	local CS = math.floor(math.min((root.AbsoluteSize.Y - 200) / (ROWS + .5), (root.AbsoluteSize.X - 60) / COLS))
	local boardF = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 160), Size = UDim2.fromOffset(COLS * CS, ROWS * CS), BackgroundColor3 = UI.BLUE, ClipsDescendants = false }, root)
	UI.corner(boardF, 16); UI.stroke(boardF, Color3.fromRGB(20, 50, 120), 4)
	local holes, colBtns = {}, {}
	local discColour = { [YOU] = UI.YELLOW, [BJ] = UI.RED }
	for c = 1, COLS do
		holes[c] = {}
		for r = 1, ROWS do
			local h = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset((c - .5) * CS, (ROWS - r + .5) * CS), Size = UDim2.fromOffset(CS * .8, CS * .8), BackgroundColor3 = Color3.fromRGB(240, 240, 250) }, boardF)
			UI.corner(h, CS); holes[c][r] = h
		end
		local b = UI.new("TextButton", { Text = "", BackgroundTransparency = 1, Position = UDim2.fromOffset((c - 1) * CS, 0), Size = UDim2.fromOffset(CS, ROWS * CS), Selectable = true, ZIndex = 3 }, boardF)
		local ring = UI.new("Frame", { BackgroundTransparency = .8, BackgroundColor3 = UI.YELLOW, Size = UDim2.fromScale(1, 1) }); UI.corner(ring, 10); b.SelectionImageObject = ring
		colBtns[c] = b
	end
	local function paint()
		for c = 1, COLS do for r = 1, ROWS do local v = board[c][r]; holes[c][r].BackgroundColor3 = v == 0 and Color3.fromRGB(240, 240, 250) or discColour[v] end end
	end
	local function finish(w)
		over = true
		if w == YOU then wins += 1; say(pick(LINES.lose)) elseif w == BJ then losses += 1; say(pick(LINES.win)) else say(pick(LINES.draw)) end
		ctx.toast(("You %d · Big John %d"):format(wins, losses)); ctx.select(newBtn)
	end
	local function animateDrop(c, r, v)
		local h = holes[c][r]; local target = h.Position
		local disc = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset((c - .5) * CS, -CS * .5), Size = h.Size, BackgroundColor3 = discColour[v], ZIndex = 2 }, boardF); UI.corner(disc, CS)
		UI.tween(disc, .25 + (ROWS - r) * .03, { Position = target }, Enum.EasingStyle.Bounce); task.wait(.3 + (ROWS - r) * .03)
		disc:Destroy(); paint()
	end
	local function bjMove()
		busy = true; say(pick(LINES.think)); task.wait(.4)
		local depth = DIFFS[diff][2]
		local best, bestC = -math.huge, nil
		-- on Easy he sometimes just plays somewhere random
		if diff == 1 and math.random() < .35 then local opts = {} for c = 1, COLS do if board[c][ROWS] == 0 then opts[#opts + 1] = c end end bestC = opts[math.random(#opts)]
		else
			for _, c in ipairs(ORDER) do if board[c][ROWS] == 0 then drop(board, c, BJ); local s = minimax(board, depth - 1, -math.huge, math.huge, false) + math.random() ; undo(board, c); if s > best then best, bestC = s, c end end task.wait() end
		end
		local r = drop(board, bestC, BJ); animateDrop(bestC, r, BJ)
		local w = winner(board)
		if w ~= 0 then finish(w) elseif full(board) then finish(0) else turn = YOU; busy = false end
		busy = false
	end
	local function play(c)
		if over or busy or turn ~= YOU or board[c][ROWS] ~= 0 then return end
		busy = true; local r = drop(board, c, YOU); animateDrop(c, r, YOU)
		local w = winner(board)
		if w ~= 0 then busy = false; finish(w) return end
		if full(board) then busy = false; finish(0) return end
		turn = BJ; bjMove()
	end
	for c = 1, COLS do colBtns[c].Activated:Connect(function() task.spawn(play, c) end) end
	local function newGame()
		board = {} for c = 1, COLS do board[c] = {} for r = 1, ROWS do board[c][r] = 0 end end
		over, busy = false, false; paint()
		if (wins + losses) % 2 == 1 then turn = BJ; say("Big John goes first this time."); task.spawn(bjMove) else turn = YOU; say("Your go. You're yellow.") end
		ctx.select(colBtns[4])
	end
	diffBtn.Text = DIFFS[diff][1]
	diffBtn.Activated:Connect(function() diff = diff % 3 + 1; diffBtn.Text = DIFFS[diff][1]; newGame() end)
	newBtn.Activated:Connect(newGame)
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		if gp then return end
		local n = tonumber(({ One = 1, Two = 2, Three = 3, Four = 4, Five = 5, Six = 6, Seven = 7 })[io.KeyCode.Name])
		if n then task.spawn(play, n) end
	end))
	newGame()
	return function() for _, c in ipairs(conns) do c:Disconnect() end over = true end
end
