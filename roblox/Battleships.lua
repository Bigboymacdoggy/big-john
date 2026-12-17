-- Battleships, ported from the website: place your own fleet (or shuffle), Big John at Easy/Medium/Hard with the
-- same aiming (random, hunt-and-target, probability map), stats, and online games against other players.
local UIS = game:GetService("UserInputService")
local N = 10
local FLEET = { { n = "Carrier", len = 5 }, { n = "Battleship", len = 4 }, { n = "Cruiser", len = 3 }, { n = "Submarine", len = 3 }, { n = "Destroyer", len = 2 } }
local NOTES = { easy = "Big John fires mostly at random.", medium = "Big John hunts properly once he hits something.", hard = "Big John works out where your ships are most likely to be." }
local LINES = { hitYou = { "Boom.", "Got one.", "Direct hit.", "Ooh, that hurt." }, missYou = { "Splash.", "Hm.", "Next time." }, sunkYou = { "Sunk your {s}.", "Bye bye {s}.", "{s}: gone." },
	youHit = { "Lucky.", "Ow.", "Fine.", "That was a fluke." }, youMiss = { "Ha. Water.", "Missed.", "Nope.", "Fish say hi." }, youSunk = { "My {s}. Rude.", "Not my {s}.", "Fine, have that one." },
	win = { "All sunk. Easy.", "Captain Big John wins.", "Too easy." }, lose = { "Rematch. Now.", "My whole navy...", "Lucky." }, start = { "Fire when ready.", "Your shot." } }
local function pick(t) return t[math.random(#t)] end
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local SEA, SEA2, SHIP, HIT, SUNK, MISS = rgb(207, 230, 247), rgb(182, 216, 242), rgb(107, 119, 133), rgb(228, 87, 46), rgb(140, 28, 19), rgb(91, 125, 160)
local function idx(r, c) return r * N + c end
local function rc(i) return i // N, i % N end

return function(root, ctx)
	local UI, LS = ctx.UI, ctx.LS
	LS.ready()
	local Online = ctx.online()
	local conns = {}
	local mode, diff, phase, turnMine, busy = "bot", LS.get("bj_bs_diff", "medium"), "place", true, false
	local myShips, sel, horiz = {}, 1, true
	local myShots, theirShots = {}, {}
	local enemyShips, enemySunk, mySunk = {}, {}, {}
	local sess, lobby, oppName, iFirst, placed, want = nil, nil, "Opponent", true, { me = false, them = false }, { me = false, them = false }
	local stats = LS.get("bj_bs_stats", { easy = { w = 0, l = 0 }, medium = { w = 0, l = 0 }, hard = { w = 0, l = 0 }, online = { w = 0, l = 0 } })

	------------------------------------------------------------ layout (main max 1100, aside 330)
	local scroll = UI.new("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 6, ScrollBarImageColor3 = UI.LINE2, BorderSizePixel = 0, Selectable = false }, root)
	local main = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 14), Size = UDim2.new(1, -28, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, scroll)
	UI.new("UISizeConstraint", { MaxSize = Vector2.new(1072, 100000) }, main)
	UI.new("UIPadding", { PaddingBottom = UDim.new(0, 20) }, main)
	local sec = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -348, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, main)
	UI.list(sec, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local aside = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 330, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, main)
	UI.list(aside, Enum.FillDirection.Vertical, 14, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local modesF, setModes = UI.seg(sec, { { "bot", "vs Big John" }, { "online", "Online" } }, "bot", nil, true, { LayoutOrder = 1 })
	local sayRow = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 50), LayoutOrder = 2 }, sec)
	UI.head(sayRow, "#c8102e", 42).Position = UDim2.fromOffset(0, 4)
	local bubble = UI.label(sayRow, "", 16, { BackgroundTransparency = 0, BackgroundColor3 = UI.PANEL, AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 52, .5, 0), Size = UDim2.fromOffset(0, 38), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, Visible = false })
	UI.corner(bubble, 14); UI.stroke(bubble, UI.LINE2, 2); UI.new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, bubble)
	local statusL = UI.label(sec, "", 18, { LayoutOrder = 3, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	local boards = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 300), LayoutOrder = 4 }, sec)
	local function boardBox(title, hint)
		local f = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(300, 300) }, boards)
		local t = UI.label(f, title, 16, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 24) })
		local h = UI.label(f, hint, 13, { FontFace = UI.TB, TextColor3 = UI.MUT, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.new(1, 0, 0, 24) })
		local g = UI.new("Frame", { BackgroundColor3 = SEA2, Position = UDim2.fromOffset(0, 30), Size = UDim2.fromOffset(300, 300) }, f); UI.corner(g, 12)
		local fleet = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, f)
		UI.new("UIGridLayout", { CellSize = UDim2.fromOffset(96, 24), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, fleet)
		local cells = {}
		return { f = f, title = t, hint = h, g = g, fleet = fleet, cells = cells }
	end
	local enemyB = boardBox("Big John’s sea", "Tap to fire")
	local mineB = boardBox("Your fleet", "Tap to place")
	-- panels
	local placePanel = UI.panel(aside, { LayoutOrder = 1 })
	UI.h(placePanel, "Place your ships", 20, { Size = UDim2.new(1, 0, 0, 26) })
	UI.text(placePanel, "Pick a ship, then tap where it starts. Tap a placed ship to pick it up again.", 14)
	local shipList = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, placePanel)
	UI.list(shipList, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local rotB = UI.ghost(placePanel, "Rotate (R): across", { Size = UDim2.new(1, 0, 0, 46) })
	local row2 = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46) }, placePanel)
	UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalFlex = Enum.UIFlexAlignment.Fill }, row2)
	local shufB = UI.ghost(row2, "Shuffle", { Size = UDim2.new(0, 10, 1, 0) })
	local clearB = UI.ghost(row2, "Clear", { Size = UDim2.new(0, 10, 1, 0) })
	local readyB = UI.button(placePanel, "Ready", { Size = UDim2.new(1, 0, 0, 46) })
	local botPanel = UI.panel(aside, { LayoutOrder = 2 })
	UI.h(botPanel, "Big John’s level", 20, { Size = UDim2.new(1, 0, 0, 26) })
	local diffSeg, setDiffSeg = UI.seg(botPanel, { { "easy", "Easy" }, { "medium", "Medium" }, { "hard", "Hard" } }, diff, nil, false)
	local noteL = UI.text(botPanel, "", 14)
	local newB = UI.ghost(botPanel, "New game", { Size = UDim2.new(1, 0, 0, 46) })
	local statsF = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46) }, botPanel)
	local onlinePanel = UI.panel(aside, { LayoutOrder = 3, Visible = false })
	local gamePanel = UI.panel(aside, { LayoutOrder = 4, Visible = false })
	UI.h(gamePanel, "Online game", 20, { Size = UDim2.new(1, 0, 0, 26) })
	local gpInfo = UI.text(gamePanel, "", 14)
	local gpRow = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46) }, gamePanel)
	UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalFlex = Enum.UIFlexAlignment.Fill, SortOrder = Enum.SortOrder.LayoutOrder }, gpRow)
	local resignB = UI.ghost(gpRow, "Resign", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 1 })
	local rematchB = UI.button(gpRow, "Rematch", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 2, Visible = false })
	local leaveB = UI.ghost(gpRow, "Leave", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 3 })
	UI.text(aside, "Sink all five enemy ships before yours go down. You take turns firing one shot each.", 14, { LayoutOrder = 5 })

	local sayN = 0
	local function say(k, p, s)
		if math.random() > (p or 1) then return end
		bubble.Text = pick(LINES[k]):gsub("{s}", (s or ""):lower()); bubble.Visible = true
		local u = Instance.new("UIScale"); u.Scale = .6; u.Parent = bubble; UI.tween(u, .3, { Scale = 1 }, Enum.EasingStyle.Back); task.delay(.3, function() u:Destroy() end)
		sayN += 1; local n = sayN; task.delay(3.5, function() if sayN == n then bubble.Visible = false end end)
	end

	------------------------------------------------------------ grids
	local fire, placeClick, placeHover
	local function buildGrid(B, onClick, onHover)
		for i = 0, N * N - 1 do
			local cell = UI.new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = SEA, Selectable = true }, B.g)
			UI.corner(cell, 3); UI.ring(cell, 4)
			local dot = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(.28, .28), Name = "Dot" }, cell); UI.corner(dot, 100)
			cell.Activated:Connect(function() onClick(i) end)
			if onHover then cell.MouseEnter:Connect(function() onHover(i) end); cell.SelectionGained:Connect(function() onHover(i) end) end
			B.cells[i] = cell
		end
		if onHover then B.g.MouseLeave:Connect(function() onHover(-1) end) end
	end
	local function layoutGrid(B, w)
		local pad, gap = 4, 2
		local cs = (w - pad * 2 - gap * (N - 1)) / N
		B.f.Size = UDim2.fromOffset(w, 30 + w + 8 + B.fleet.AbsoluteSize.Y)
		B.g.Size = UDim2.fromOffset(w, w); B.fleet.Position = UDim2.fromOffset(0, 30 + w + 8)
		for i = 0, N * N - 1 do local r, c = rc(i); B.cells[i].Position = UDim2.fromOffset(pad + c * (cs + gap), pad + r * (cs + gap)); B.cells[i].Size = UDim2.fromOffset(cs, cs) end
	end
	local function fit()
		local W = main.AbsoluteSize.X
		local narrowMain = W < 832
		sec.Size = narrowMain and UDim2.new(1, 0, 0, 0) or UDim2.new(1, -348, 0, 0)
		aside.AnchorPoint = narrowMain and Vector2.new(0, 0) or Vector2.new(1, 0); aside.Position = narrowMain and UDim2.fromOffset(0, sec.AbsoluteSize.Y + 18) or UDim2.fromScale(1, 0)
		aside.Size = narrowMain and UDim2.new(1, 0, 0, 0) or UDim2.new(0, 330, 0, 0)
		local sw = sec.AbsoluteSize.X
		if phase == "place" then
			enemyB.f.Visible = false
			local w = math.min(520, sw); layoutGrid(mineB, w); mineB.f.Position = UDim2.fromOffset(0, 0)
			boards.Size = UDim2.new(1, 0, 0, mineB.f.Size.Y.Offset)
		else
			enemyB.f.Visible = true
			if sw < 620 then
				local we = sw; local wm = math.min(300, sw)
				layoutGrid(enemyB, we); layoutGrid(mineB, wm)
				enemyB.f.Position = UDim2.fromOffset(0, 0); mineB.f.Position = UDim2.fromOffset(0, enemyB.f.Size.Y.Offset + 18)
				boards.Size = UDim2.new(1, 0, 0, enemyB.f.Size.Y.Offset + 18 + mineB.f.Size.Y.Offset)
			else
				local we = (sw - 18) * 1.25 / 2.25; local wm = (sw - 18) / 2.25
				layoutGrid(enemyB, we); layoutGrid(mineB, wm)
				enemyB.f.Position = UDim2.fromOffset(0, 0); mineB.f.Position = UDim2.fromOffset(we + 18, 0)
				boards.Size = UDim2.new(1, 0, 0, math.max(enemyB.f.Size.Y.Offset, mineB.f.Size.Y.Offset))
			end
		end
	end
	table.insert(conns, main:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	local function shipCells(start, len, h)
		local r, c = rc(start); local out = {}
		for k = 0, len - 1 do local rr, cc = r + (h and 0 or k), c + (h and k or 0); if rr >= N or cc >= N then return nil end table.insert(out, idx(rr, cc)) end
		return out
	end
	local function fits(cells, ships, ignore)
		if not cells then return false end
		local used = {}
		for k, s in pairs(ships) do if s and k ~= ignore then for _, x in ipairs(s.cells) do used[x] = true end end end
		for _, x in ipairs(cells) do if used[x] then return false end end
		return true
	end
	local function randomFleet()
		local ships = {}
		for k = 1, #FLEET do
			local cells, t = nil, 0
			repeat cells = shipCells(math.random(0, N * N - 1), FLEET[k].len, math.random() < .5); t += 1 until (cells and fits(cells, ships)) or t >= 999
			ships[k] = { cells = cells }
		end
		return ships
	end
	local function fleetChips(B, sunk)
		B.fleet:ClearAllChildren(); UI.new("UIGridLayout", { CellSize = UDim2.fromOffset(104, 24), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, B.fleet)
		for k, f in ipairs(FLEET) do
			local dead = table.find(sunk, k) ~= nil
			local l = UI.label(B.fleet, (dead and "<s>%s %d</s>" or "%s %d"):format(f.n, f.len), 12, { RichText = true, BackgroundTransparency = 0, BackgroundColor3 = UI.CARD, LayoutOrder = k, TextTransparency = dead and .5 or 0 })
			UI.corner(l, 12); UI.stroke(l, UI.LINE2, 2).Transparency = dead and .5 or 0
		end
	end
	local function paintCell(cell, kind, prev, bad)
		local dot = cell.Dot
		dot.BackgroundTransparency = 1; dot.Rotation = 0; dot.Size = UDim2.fromScale(.28, .28); local st = dot:FindFirstChildOfClass("UIStroke"); if st then st:Destroy() end
		local col = SEA
		if kind == "ship" then col = SHIP end
		if kind == "miss" then dot.BackgroundTransparency = 0; dot.BackgroundColor3 = MISS end
		if kind == "hit" then col = HIT; dot.BackgroundTransparency = .8; dot.BackgroundColor3 = UI.WHITE; dot.Size = UDim2.fromScale(.46, .46); local s2 = UI.new("UIStroke", { Color = UI.WHITE, Transparency = .5, Thickness = 3 }, dot) end
		if kind == "sunk" then col = SUNK; dot.BackgroundTransparency = .4; dot.BackgroundColor3 = UI.WHITE; dot.Size = UDim2.new(.6, 0, 0, 3); dot.Rotation = 45 end
		if kind == "reveal" then col = rgb(154, 165, 177) end
		if prev then col = bad and rgb(229, 115, 115) or rgb(123, 196, 127) end
		cell.BackgroundColor3 = col
	end
	local function paintMine(prev)
		local own = {}
		for k, s in pairs(myShips) do if s then for _, x in ipairs(s.cells) do own[x] = k end end end
		local pv = {}
		if prev and prev.cells then for _, x in ipairs(prev.cells) do pv[x] = true end end
		for i = 0, N * N - 1 do
			local sh = theirShots[i]
			paintCell(mineB.cells[i], sh or (own[i] and "ship") or nil, pv[i], prev and prev.bad)
			if sh == "miss" and own[i] then mineB.cells[i].BackgroundColor3 = SHIP end
		end
		fleetChips(mineB, mySunk)
	end
	local reveal = {}
	local function paintEnemy()
		for i = 0, N * N - 1 do paintCell(enemyB.cells[i], myShots[i] or (reveal[i] and "reveal") or nil) end
		fleetChips(enemyB, enemySunk)
	end
	local function flash(B, i, kind)
		local cell = B.cells[i]; local u = Instance.new("UIScale"); u.Scale = kind == "boom" and 1.5 or .6; u.Parent = cell
		UI.tween(u, kind == "boom" and .45 or .4, { Scale = 1 }); task.delay(.5, function() u:Destroy() end)
	end

	------------------------------------------------------------ placing
	local function shipListUI()
		shipList:ClearAllChildren(); UI.list(shipList, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
		for k, f in ipairs(FLEET) do
			local b = UI.new("TextButton", { Text = "", BackgroundColor3 = UI.PANEL, Size = UDim2.new(1, 0, 0, 42), LayoutOrder = k, Selectable = true }, shipList)
			UI.corner(b, 10); local st = UI.stroke(b, k == sel and UI.RED or UI.LINE2, k == sel and 4 or 2); UI.ring(b, 10)
			UI.label(b, f.n, 15, { TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), TextTransparency = myShips[k] and .45 or 0 })
			for j = 1, f.len do UI.new("Frame", { BackgroundColor3 = SHIP, BackgroundTransparency = myShips[k] and .45 or 0, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -10 - (f.len - j) * 14, .5, 0), Size = UDim2.fromOffset(12, 12) }, b) end
			b.Activated:Connect(function() sel = k; shipListUI() end)
		end
		local n = 0 for k = 1, #FLEET do if myShips[k] then n += 1 end end
		local ok = n == #FLEET and not placed.me
		readyB.Active = ok; readyB.AutoButtonColor = ok; readyB.BackgroundTransparency = ok and 0 or .5; readyB.Border.Transparency = ok and 0 or .5
		rotB.Text = "Rotate (R): " .. (horiz and "across" or "down")
	end
	function placeClick(i)
		if phase ~= "place" or placed.me then return end
		for k, s in pairs(myShips) do if s and table.find(s.cells, i) then myShips[k] = nil; sel = k; shipListUI(); paintMine() return end end
		if sel < 1 then return end
		local cells = shipCells(i, FLEET[sel].len, horiz)
		if not fits(cells, myShips, sel) then statusL.Text = "It doesn’t fit there." return end
		myShips[sel] = { cells = cells }
		local nxt = -1 for k = 1, #FLEET do if not myShips[k] then nxt = k break end end
		sel = nxt; statusL.Text = nxt < 0 and "All placed. Press Ready." or ("Now place your " .. FLEET[nxt].n:lower() .. ".")
		shipListUI(); paintMine()
	end
	function placeHover(i)
		if phase ~= "place" or placed.me or sel < 1 or i < 0 then paintMine() return end
		local cells = shipCells(i, FLEET[sel].len, horiz)
		paintMine({ cells = cells or { i }, bad = not fits(cells, myShips, sel) })
	end
	local function rotate() horiz = not horiz; shipListUI() end
	rotB.Activated:Connect(rotate)
	shufB.Activated:Connect(function() if placed.me then return end myShips = randomFleet(); sel = -1; shipListUI(); paintMine(); statusL.Text = "All placed. Press Ready." end)
	clearB.Activated:Connect(function() if placed.me then return end myShips = {}; sel = 1; shipListUI(); paintMine(); statusL.Text = "Place your carrier." end)
	local beginPlay, botFire
	readyB.Activated:Connect(function()
		local n = 0 for k = 1, #FLEET do if myShips[k] then n += 1 end end
		if n < #FLEET or placed.me then return end
		if mode == "bot" then beginPlay(math.random() < .5) return end
		placed.me = true; shipListUI(); if sess then sess.send({ t = "placed" }) end
		if placed.them then beginPlay(iFirst) else statusL.Text = "Ready. Waiting for " .. oppName .. " to place their ships…" end
	end)
	local function resetGame()
		phase = "place"; busy = false; myShips = {}; sel = 1; horiz = true; myShots = {}; theirShots = {}; enemySunk = {}; mySunk = {}; reveal = {}
		placed = { me = false, them = false }; want = { me = false, them = false }
		placePanel.Visible = true; mineB.hint.Text = "Tap to place"
		shipListUI(); paintMine(); paintEnemy(); statusL.Text = "Place your carrier."; fit()
	end
	local function setTurn()
		if phase ~= "play" then return end
		statusL.Text = turnMine and "Your shot. Tap the enemy sea." or mode == "bot" and "Big John is aiming…" or (oppName .. " is aiming…")
		paintEnemy()
	end
	function beginPlay(meFirst)
		phase = "play"; turnMine = meFirst; placePanel.Visible = false; mineB.hint.Text = ""
		if mode == "bot" then enemyShips = randomFleet() end
		paintMine(); paintEnemy(); setTurn(); fit()
		if mode == "bot" then if turnMine then say("start", .6) else task.delay(.7, botFire) end end
		task.defer(function() ctx.select(enemyB.cells[44]) end)
	end

	------------------------------------------------------------ shooting
	local function resolveOn(ships, shots, i)
		for k, s in pairs(ships) do
			if table.find(s.cells, i) then
				local sunk = true
				for _, x in ipairs(s.cells) do if not (x == i or shots[x] == "hit" or shots[x] == "sunk") then sunk = false end end
				return { hit = true, k = k, sunk = sunk, cells = s.cells }
			end
		end
		return { hit = false }
	end
	local finish
	local function applyMyShot(i, r)
		if not r.hit then myShots[i] = "miss"; paintEnemy(); flash(enemyB, i, "splash"); if mode == "bot" then say("youMiss", .25) end return end
		myShots[i] = "hit"
		if r.sunk then for _, x in ipairs(r.cells) do myShots[x] = "sunk" end table.insert(enemySunk, r.k); if mode == "bot" then say("youSunk", .8, FLEET[r.k].n) end
		elseif mode == "bot" then say("youHit", .3) end
		paintEnemy(); flash(enemyB, i, "boom")
		if #enemySunk == #FLEET then finish(true) end
	end
	local function applyTheirShot(i)
		local r = resolveOn(myShips, theirShots, i)
		if not r.hit then theirShots[i] = "miss"; paintMine(); flash(mineB, i, "splash"); if mode == "bot" then say("missYou", .2) end return r end
		theirShots[i] = "hit"
		if r.sunk then for _, x in ipairs(r.cells) do theirShots[x] = "sunk" end table.insert(mySunk, r.k); if mode == "bot" then say("sunkYou", .85, FLEET[r.k].n) end
		elseif mode == "bot" then say("hitYou", .35) end
		paintMine(); flash(mineB, i, "boom")
		if #mySunk == #FLEET then finish(false) end
		return r
	end
	local function revealEnemy(ships) for _, s in pairs(ships) do for _, x in ipairs(s.cells) do if not myShots[x] then reveal[x] = true end end end paintEnemy() end
	local function showStats()
		statsF:ClearAllChildren(); UI.list(statsF, Enum.FillDirection.Horizontal, 16, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
		local s = stats[diff]
		for i, x in ipairs({ { s.w, "wins" }, { s.l, "losses" } }) do
			local f = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(52, 46), LayoutOrder = i }, statsF)
			UI.label(f, tostring(x[1]), 20, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 26) })
			UI.label(f, x[2], 14, { FontFace = UI.T, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 18) })
		end
	end
	function finish(won)
		phase = "over"; busy = false; paintEnemy()
		statusL.Text = won and "You sank the whole fleet. You win!" or mode == "bot" and "Big John sank your fleet." or (oppName .. " sank your fleet.")
		local s = stats[mode == "bot" and diff or "online"]; s[won and "w" or "l"] += 1; LS.set("bj_bs_stats", stats); showStats()
		if mode == "bot" then say(won and "lose" or "win"); revealEnemy(enemyShips)
		else
			if sess then local t = {} for k = 1, #FLEET do t[k] = myShips[k].cells end sess.send({ t = "reveal", ships = t }) end
			rematchB.Visible = true; resignB.Active = false; resignB.TextTransparency = .5; if lobby then lobby.free() end
		end
	end
	function fire(i)
		if phase ~= "play" or not turnMine or busy or myShots[i] then return end
		if mode == "bot" then
			applyMyShot(i, resolveOn(enemyShips, myShots, i))
			if phase ~= "play" then return end
			turnMine = false; setTurn(); busy = true; task.delay(.65 + math.random() * .35, botFire) return
		end
		if not sess then return end
		busy = true; sess.send({ t = "shot", i = i }); paintEnemy(); statusL.Text = "Firing…"
	end

	------------------------------------------------------------ Big John's aim (same three styles as the website)
	local function allFree() local t = {} for i = 0, N * N - 1 do if not theirShots[i] then table.insert(t, i) end end return t end
	local function density(sloppy)
		local score = {} for i = 0, N * N - 1 do score[i] = 0 end
		local function blocked(i) return theirShots[i] == "miss" or theirShots[i] == "sunk" end
		for k, f in ipairs(FLEET) do
			if not table.find(mySunk, k) then
				for s = 0, N * N - 1 do for _, h in ipairs({ true, false }) do
					local cells = shipCells(s, f.len, h)
					if cells then
						local bad, hits = false, 0
						for _, x in ipairs(cells) do if blocked(x) then bad = true end if theirShots[x] == "hit" then hits += 1 end end
						if not bad then local w = hits > 0 and (1 + hits * 25) or 1; for _, x in ipairs(cells) do if not theirShots[x] then score[x] += w end end end
					end
				end end
			end
		end
		local free = allFree()
		if sloppy then table.sort(free, function(a, b) return score[a] > score[b] end); local top = {} for i = 1, math.min(6, #free) do top[i] = free[i] end return pick(top) end
		local best, bi = -1, {}
		for _, i in ipairs(free) do if score[i] > best then best = score[i]; bi = { i } elseif score[i] == best then table.insert(bi, i) end end
		return pick(bi)
	end
	local function target(open)
		local function ok(i) return i >= 0 and i < N * N and not theirShots[i] end
		local function nb(i) local r, c = rc(i); local o = {} for _, d in ipairs({ { r - 1, c }, { r + 1, c }, { r, c - 1 }, { r, c + 1 } }) do if d[1] >= 0 and d[1] < N and d[2] >= 0 and d[2] < N then table.insert(o, idx(d[1], d[2])) end end return o end
		for _, h in ipairs(open) do
			local r, c = rc(h)
			for _, d in ipairs({ { 0, 1 }, { 1, 0 } }) do
				local dr, dc = d[1], d[2]
				local r2, c2 = r + dr, c + dc
				if r2 < N and c2 < N and theirShots[idx(r2, c2)] == "hit" then
					local a = { r, c }; while a[1] - dr >= 0 and a[2] - dc >= 0 and theirShots[idx(a[1] - dr, a[2] - dc)] == "hit" do a = { a[1] - dr, a[2] - dc } end
					local z = { r, c }; while z[1] + dr < N and z[2] + dc < N and theirShots[idx(z[1] + dr, z[2] + dc)] == "hit" do z = { z[1] + dr, z[2] + dc } end
					local ends = {}
					for _, e in ipairs({ { a[1] - dr, a[2] - dc }, { z[1] + dr, z[2] + dc } }) do if e[1] >= 0 and e[2] >= 0 and e[1] < N and e[2] < N and ok(idx(e[1], e[2])) then table.insert(ends, idx(e[1], e[2])) end end
					if #ends > 0 then return pick(ends) end
				end
			end
		end
		local cand = {} for _, h in ipairs(open) do for _, x in ipairs(nb(h)) do if ok(x) then table.insert(cand, x) end end end
		return #cand > 0 and pick(cand) or pick(allFree())
	end
	local function botChoose()
		local free = allFree()
		local open = {} for i = 0, N * N - 1 do if theirShots[i] == "hit" then table.insert(open, i) end end
		if diff == "easy" then if #open > 0 and math.random() < .45 then return density(true) end return pick(free) end
		if diff == "medium" then
			if #open > 0 then return target(open) end
			local par = {} for _, i in ipairs(free) do local r, c = rc(i) if (r + c) % 2 == 0 then table.insert(par, i) end end
			return pick(#par > 0 and par or free)
		end
		return density(false)
	end
	function botFire()
		if phase ~= "play" or mode ~= "bot" or not root.Parent then return end
		local i = botChoose(); busy = false; applyTheirShot(i)
		if phase ~= "play" then return end
		turnMine = true; setTurn()
	end

	------------------------------------------------------------ modes and online
	local function setDiff(d) diff = d; LS.set("bj_bs_diff", d); setDiffSeg(d); noteL.Text = NOTES[d]; showStats() end
	local function newBot() mode = "bot"; enemyB.title.Text = "Big John’s sea"; resetGame() end
	for _, x in ipairs(diffSeg:GetChildren()) do if x:IsA("TextButton") then x.Activated:Connect(function() setDiff(x.Text:lower()); if mode == "bot" and phase ~= "place" then newBot() end end) end end
	newB.Activated:Connect(newBot)
	local function setMode(m)
		setModes(m)
		botPanel.Visible = m == "bot"; onlinePanel.Visible = m == "online" and not sess; gamePanel.Visible = m == "online" and sess ~= nil
		if m == "bot" then if sess then sess.close(); sess = nil end if lobby then lobby.reset() end newBot()
		else mode = "online"; if not sess then resetGame(); placePanel.Visible = false; statusL.Text = "Find someone or challenge a player to start." end end
	end
	local function doRematch() iFirst = not iFirst; gpInfo.Text = ("Playing %s. %s"):format(oppName, iFirst and "You fire first." or "They fire first."); rematchB.Visible = false; resignB.Active = true; resignB.TextTransparency = 0; lobby.playing(); resetGame() end
	local function startOnline(info)
		if sess then sess.close(); sess = nil end
		mode = "online"; oppName = info.opp.name; iFirst = info.iFirst
		sess = Online.session(info, {
			onMsg = function(m)
				if m.t == "placed" then
					if placed.them then return end
					placed.them = true
					if placed.me and phase == "place" then beginPlay(iFirst) elseif phase == "place" then statusL.Text = oppName .. " is ready. Place your ships, then press Ready." end
				elseif m.t == "shot" and phase == "play" and not turnMine then
					local i = tonumber(m.i); if not i or i < 0 or i >= N * N or theirShots[i] then return end
					local r = applyTheirShot(i)
					sess.send({ t = "res", i = i, hit = r.hit, k = r.sunk and r.k or nil, cells = r.sunk and r.cells or nil, all = #mySunk == #FLEET })
					if phase == "play" then turnMine = true; setTurn() end
				elseif m.t == "res" and phase == "play" and turnMine and busy then
					busy = false; local i = tonumber(m.i)
					applyMyShot(i, { hit = not not m.hit, k = m.k, sunk = m.k ~= nil, cells = type(m.cells) == "table" and m.cells or { i } })
					if m.all and phase == "play" then finish(true) end
					if phase == "play" then turnMine = false; setTurn() end
				elseif m.t == "reveal" and type(m.ships) == "table" then
					local s = {} for _, c in ipairs(m.ships) do table.insert(s, { cells = c }) end revealEnemy(s)
				elseif m.t == "resign" and phase ~= "over" then
					phase = "over"; statusL.Text = oppName .. " resigned. You win!"; stats.online.w += 1; LS.set("bj_bs_stats", stats); rematchB.Visible = true; resignB.Active = false
					local t = {} for k = 1, #FLEET do if myShips[k] then t[#t + 1] = myShips[k].cells end end sess.send({ t = "reveal", ships = t }); lobby.free(); paintEnemy()
				elseif m.t == "rematch" then want.them = true; if want.me then doRematch() else statusL.Text = oppName .. " wants a rematch." end end
			end,
			onLeft = function() if phase ~= "over" then phase = "over"; statusL.Text = oppName .. " left the game." else gpInfo.Text = oppName .. " has left." end rematchB.Visible = false; lobby.free(); paintEnemy() end,
		})
		setMode("online")
		onlinePanel.Visible = false; gamePanel.Visible = true; rematchB.Visible = false; resignB.Active = true; resignB.TextTransparency = 0
		enemyB.title.Text = oppName .. "’s sea"; gpInfo.Text = ("Playing %s. %s"):format(oppName, iFirst and "You fire first." or "They fire first.")
		resetGame(); lobby.playing(); statusL.Text = oppName .. " is here. Place your ships, then press Ready."
	end
	local _, lobbyApi = Online.mount(onlinePanel, UI, { kind = "bs", onStart = startOnline })
	lobby = lobbyApi
	rematchB.Activated:Connect(function() if not sess or sess.closed then return end want.me = true; sess.send({ t = "rematch" }); if want.them then doRematch() else statusL.Text = "Rematch asked. Waiting…" end end)
	resignB.Activated:Connect(function() if not sess or phase == "over" then return end sess.send({ t = "resign" }); phase = "over"; statusL.Text = "You resigned."; stats.online.l += 1; LS.set("bj_bs_stats", stats); rematchB.Visible = true; resignB.Active = false; lobby.free(); paintEnemy() end)
	leaveB.Activated:Connect(function() if sess then sess.close(); sess = nil end lobby.reset(); setMode("online") end)
	for _, x in ipairs(modesF:GetChildren()) do if x:IsA("TextButton") then x.Activated:Connect(function() setMode(x.Text == "Online" and "online" or "bot") end) end end
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp) if not gp and (io.KeyCode == Enum.KeyCode.R or io.KeyCode == Enum.KeyCode.ButtonY) then rotate() end end))
	buildGrid(enemyB, function(i) fire(i) end); buildGrid(mineB, function(i) placeClick(i) end, function(i) placeHover(i) end)
	setDiff(diff)
	newBot()
	task.defer(function() fit(); ctx.select(mineB.cells[0]) end)
	return function() if sess then sess.close() end if lobby then lobby.destroy() end for _, c in ipairs(conns) do c:Disconnect() end end
end
