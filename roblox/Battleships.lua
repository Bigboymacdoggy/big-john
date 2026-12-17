-- Battleships against Big John. Your fleet is placed for you (shuffle until you like it), then take turns firing.
local N = 10
local SHIPS = { { "Carrier", 5 }, { "Battleship", 4 }, { "Cruiser", 3 }, { "Submarine", 3 }, { "Destroyer", 2 } }
local LINES = { hit = { "Lucky shot.", "Ow.", "That one cost me." }, miss = { "Splash.", "Nothing. Shocking.", "Try aiming." }, bjhit = { "Got one.", "Boom.", "Found you." }, bjmiss = { "Hmm.", "Just warming up." }, sunk = { "You sank my %s. Rude.", "My %s! Unacceptable." }, bjsunk = { "Your %s is gone. Bye bye.", "Sunk your %s." } }
local pick = function(t) return t[math.random(#t)] end

local function place()
	local g, ships = {}, {}
	for x = 1, N do g[x] = {} end
	for i, s in ipairs(SHIPS) do
		while true do
			local horiz = math.random() < .5
			local x, y = math.random(1, horiz and N - s[2] + 1 or N), math.random(1, horiz and N or N - s[2] + 1)
			local ok = true
			for k = 0, s[2] - 1 do local cx, cy = x + (horiz and k or 0), y + (horiz and 0 or k) if g[cx][cy] then ok = false break end end
			if ok then
				local cells = {}
				for k = 0, s[2] - 1 do local cx, cy = x + (horiz and k or 0), y + (horiz and 0 or k) g[cx][cy] = i; cells[#cells + 1] = { cx, cy } end
				ships[i] = { name = s[1], cells = cells, hits = 0, len = s[2] }
				break
			end
		end
	end
	return g, ships
end

return function(root, ctx)
	local UI = ctx.UI
	local mine, myShips, theirs, theirShips, shotsAt, shotsMe
	local phase, busy, diff = "setup", false, 2
	local hunt = {}

	local top = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(150, 56), Size = UDim2.new(1, -300, 0, 46) }, root)
	UI.list(top, Enum.FillDirection.Horizontal, 8)
	UI.label(top, "BATTLESHIPS", 30, { Size = UDim2.fromOffset(230, 40) })
	local diffBtn = UI.button(top, "Medium", { Size = UDim2.fromOffset(110, 40), TextSize = 16, BackgroundColor3 = Color3.fromRGB(60, 30, 70) })
	local shuffleBtn = UI.button(top, "Shuffle ships", { Size = UDim2.fromOffset(150, 40), TextSize = 16, BackgroundColor3 = UI.BLUE })
	local startBtn = UI.button(top, "Start battle", { Size = UDim2.fromOffset(150, 40), TextSize = 16, BackgroundColor3 = UI.GREEN })
	local talkRow = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 106), Size = UDim2.fromOffset(560, 40), BackgroundTransparency = 1 }, root)
	UI.list(talkRow, Enum.FillDirection.Horizontal, 8); UI.head(talkRow, UI.RED, 36)
	local talk = UI.label(talkRow, "", 18, { Size = UDim2.fromOffset(500, 36), Font = UI.BODY, BackgroundColor3 = UI.WHITE, BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(30, 30, 30), TextXAlignment = Enum.TextXAlignment.Left }); UI.corner(talk, 12); UI.pad(talk, 6)
	local function say(t) talk.Text = t end

	local CS = math.floor(math.min((root.AbsoluteSize.Y - 210) / N, (root.AbsoluteSize.X - 80) / (N * 2 + 1)))
	local area = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 180), Size = UDim2.fromOffset(CS * (N * 2 + 1), CS * N), BackgroundTransparency = 1 }, root)
	local function gridF(x, title)
		local f = UI.new("Frame", { Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(CS * N, CS * N), BackgroundColor3 = Color3.fromRGB(20, 70, 110) }, area)
		UI.corner(f, 8); UI.label(f, title, 16, { Position = UDim2.fromOffset(0, -26), Size = UDim2.new(1, 0, 0, 22) })
		return f
	end
	local myF, theirF = gridF(0, "YOUR FLEET"), gridF(CS * (N + 1), "BIG JOHN'S WATERS")
	local myCells, theirCells = {}, {}
	for x = 1, N do myCells[x], theirCells[x] = {}, {} for y = 1, N do
		myCells[x][y] = UI.new("Frame", { Position = UDim2.fromOffset((x - 1) * CS + 1, (y - 1) * CS + 1), Size = UDim2.fromOffset(CS - 2, CS - 2), BackgroundColor3 = Color3.fromRGB(30, 100, 150), BorderSizePixel = 0 }, myF)
		local b = UI.new("TextButton", { Text = "", Font = UI.FONT, TextScaled = true, Position = UDim2.fromOffset((x - 1) * CS + 1, (y - 1) * CS + 1), Size = UDim2.fromOffset(CS - 2, CS - 2), BackgroundColor3 = Color3.fromRGB(30, 100, 150), BorderSizePixel = 0, AutoButtonColor = true, Selectable = true }, theirF)
		local ring = UI.new("Frame", { BackgroundTransparency = .5, BackgroundColor3 = UI.YELLOW, Size = UDim2.fromScale(1, 1) }); b.SelectionImageObject = ring
		theirCells[x][y] = b
	end end
	local function drawMine()
		for x = 1, N do for y = 1, N do
			local c = myCells[x][y]; local s = shotsMe[x][y]
			c.BackgroundColor3 = mine[x][y] and (s and Color3.fromRGB(230, 60, 40) or Color3.fromRGB(150, 150, 160)) or (s and Color3.fromRGB(200, 220, 240) or Color3.fromRGB(30, 100, 150))
		end end
	end
	local function drawTheirs()
		for x = 1, N do for y = 1, N do
			local c = theirCells[x][y]; local s = shotsAt[x][y]
			if s == "hit" then c.BackgroundColor3 = Color3.fromRGB(230, 60, 40); c.Text = "✕"
			elseif s == "miss" then c.BackgroundColor3 = Color3.fromRGB(200, 220, 240); c.Text = "" else c.BackgroundColor3 = Color3.fromRGB(30, 100, 150); c.Text = "" end
			if s == "hit" and theirShips[theirs[x][y]].hits >= theirShips[theirs[x][y]].len then c.BackgroundColor3 = Color3.fromRGB(110, 20, 20) end
		end end
	end
	local function blank() local t = {} for x = 1, N do t[x] = {} end return t end
	local function setup()
		mine, myShips = place(); theirs, theirShips = place()
		shotsAt, shotsMe, hunt, phase, busy = blank(), blank(), {}, "setup", false
		drawMine(); drawTheirs(); startBtn.Visible = true; shuffleBtn.Visible = true
		say("Here's your fleet. Shuffle it or start the battle."); ctx.select(startBtn)
	end
	local function allSunk(ships) for _, s in ipairs(ships) do if s.hits < s.len then return false end end return true end
	local function bjTurn()
		busy = true; task.wait(.7)
		local tx, ty
		while #hunt > 0 and not tx do local c = table.remove(hunt, 1) if c[1] >= 1 and c[1] <= N and c[2] >= 1 and c[2] <= N and not shotsMe[c[1]][c[2]] then tx, ty = c[1], c[2] end end
		if not tx then
			repeat tx, ty = math.random(N), math.random(N) until not shotsMe[tx][ty] and (diff == 1 or (tx + ty) % 2 == 0 or math.random() < .1)
		end
		local idx = mine[tx][ty]; shotsMe[tx][ty] = true
		if idx then
			local s = myShips[idx]; s.hits += 1
			if diff > 1 then for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do table.insert(hunt, diff == 3 and 1 or #hunt + 1, { tx + d[1], ty + d[2] }) end end
			if s.hits >= s.len then say(pick(LINES.bjsunk):format(s.name)) else say(pick(LINES.bjhit)) end
		else say(pick(LINES.bjmiss)) end
		drawMine()
		if allSunk(myShips) then phase = "over"; say("All your ships are sunk. Big John wins."); ctx.select(startBtn); startBtn.Text = "Play again"; startBtn.Visible = true return end
		busy = false
	end
	for x = 1, N do for y = 1, N do theirCells[x][y].Activated:Connect(function()
		if phase ~= "play" or busy or shotsAt[x][y] then return end
		local idx = theirs[x][y]
		if idx then shotsAt[x][y] = "hit"; local s = theirShips[idx]; s.hits += 1; say(s.hits >= s.len and pick(LINES.sunk):format(s.name) or pick(LINES.hit))
		else shotsAt[x][y] = "miss"; say(pick(LINES.miss)) end
		drawTheirs()
		if allSunk(theirShips) then phase = "over"; say("You sank Big John's whole fleet. He's furious."); startBtn.Text = "Play again"; startBtn.Visible = true; ctx.select(startBtn) return end
		task.spawn(bjTurn)
	end) end end
	shuffleBtn.Activated:Connect(function() if phase == "setup" then mine, myShips = place(); drawMine() end end)
	startBtn.Activated:Connect(function()
		if phase == "over" then startBtn.Text = "Start battle"; setup() return end
		phase = "play"; startBtn.Visible = false; shuffleBtn.Visible = false; say("Fire at Big John's waters."); ctx.select(theirCells[5][5])
	end)
	local DN = { "Easy", "Medium", "Hard" }
	diffBtn.Activated:Connect(function() diff = diff % 3 + 1; diffBtn.Text = DN[diff] end)
	setup()
	return function() phase = "over" end
end
