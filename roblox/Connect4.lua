-- Connect 4, ported from the website: Big John at Easy/Medium/Hard (same negamax search and time limits), stats,
-- turns alternate who goes first, and online play against other players in the server.
local UIS = game:GetService("UserInputService")
local W, H = 7, 6
local NOTES = { easy = "Big John looks one move ahead and gets distracted a lot.", medium = "Big John thinks four moves ahead and blocks your obvious wins.", hard = "Big John thinks up to ten moves ahead. Good luck." }
local LINES = {
	start = { "Your go.", "Drop it.", "Let’s see it.", "Go on then." }, bjStart = { "Me first.", "Watch and learn." },
	block = { "Nope.", "Blocked.", "Saw that.", "Not today." }, threat = { "Uh oh.", "Look closer.", "Tick tock." },
	bjWin = { "Four. Easy.", "Connect four, disconnect you.", "Too easy.", "Yawn." }, youWin = { "Rematch. Now.", "Lucky.", "Fine. You win.", "Huh." }, draw = { "Board’s full. Boring.", "Stalemate." },
	mid = { "Hm.", "Interesting.", "Bold.", "Okay." } }
local function pick(t) return t[math.random(#t)] end
local YOU, THEM = Color3.fromRGB(245, 197, 24), Color3.fromRGB(215, 38, 61)
local ORDER = { 3, 2, 4, 1, 5, 0, 6 }
local WINDOWS = {}
for c = 0, W - 1 do for r = 0, H - 1 do for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 } }) do
	local ec, er = c + d[1] * 3, r + d[2] * 3
	if ec >= 0 and ec < W and er >= 0 and er < H then local w = {} for i = 0, 3 do w[i + 1] = { c + d[1] * i, r + d[2] * i } end table.insert(WINDOWS, w) end
end end end

return function(root, ctx)
	local UI, LS, Art = ctx.UI, ctx.LS, ctx.UI.Art
	LS.ready()
	local Online = ctx.online()
	local conns = {}
	local look = ctx.look()
	local b, heights, turn, over, moves, mode, busy = nil, nil, 1, false, 0, "bot", false
	local diff, youFirst = LS.get("bj_c4_diff", "medium"), LS.get("bj_c4_first", true)
	local sess, lobby, oppName, iAmFirst, want = nil, nil, "Opponent", true, { me = false, them = false }
	local stats = LS.get("bj_c4_stats", { easy = { w = 0, l = 0, d = 0 }, medium = { w = 0, l = 0, d = 0 }, hard = { w = 0, l = 0, d = 0 }, online = { w = 0, l = 0, d = 0 } })

	------------------------------------------------------------ layout: board on the left, panels on the right (340 wide)
	local scroll = UI.new("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 6, ScrollBarImageColor3 = UI.LINE2, BorderSizePixel = 0, Selectable = false }, root)
	local main = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 14), Size = UDim2.new(1, -28, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, scroll)
	UI.new("UISizeConstraint", { MaxSize = Vector2.new(972, 100000) }, main)
	UI.new("UIPadding", { PaddingBottom = UDim.new(0, 20) }, main)
	local sec = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -358, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, main)
	UI.list(sec, Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	local aside = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 340, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, main)
	UI.list(aside, Enum.FillDirection.Vertical, 14, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local function fit()
		local narrow = main.AbsoluteSize.X < 792
		sec.Size = narrow and UDim2.new(1, 0, 0, 0) or UDim2.new(1, -358, 0, 0)
		aside.AnchorPoint = narrow and Vector2.new(0, 0) or Vector2.new(1, 0)
		aside.Position = narrow and UDim2.fromOffset(0, sec.AbsoluteSize.Y + 18) or UDim2.fromScale(1, 0)
		aside.Size = narrow and UDim2.new(1, 0, 0, 0) or UDim2.new(0, 340, 0, 0)
	end
	table.insert(conns, main:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	table.insert(conns, sec:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))

	local modesF, setModes = UI.seg(sec, { { "bot", "vs Big John" }, { "online", "Online" } }, "bot", nil, true, { LayoutOrder = 1 })
	local sayRow = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 50), LayoutOrder = 2 }, sec)
	UI.head(sayRow, "#c8102e", 42).Position = UDim2.fromOffset(0, 4)
	local bubble = UI.label(sayRow, "", 16, { BackgroundTransparency = 0, BackgroundColor3 = UI.PANEL, AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 52, .5, 0), Size = UDim2.fromOffset(0, 38), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, Visible = false })
	UI.corner(bubble, 14); UI.stroke(bubble, UI.LINE2, 2); UI.new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, bubble)
	local plRow = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 3 }, sec)
	local function plBox(right, colour)
		local f = UI.new("Frame", { BackgroundColor3 = UI.CARD, BackgroundTransparency = 1, AnchorPoint = Vector2.new(right and 1 or 0, 0), Position = UDim2.fromScale(right and 1 or 0, 0), Size = UDim2.fromOffset(0, 38), AutomaticSize = Enum.AutomaticSize.X }, plRow)
		UI.corner(f, 12); local st = UI.stroke(f, UI.INK, 2); st.Transparency = 1
		UI.new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, f)
		UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, f)
		local chip = UI.new("Frame", { BackgroundColor3 = colour, Size = UDim2.fromOffset(22, 22), LayoutOrder = right and 2 or 1 }, f); UI.corner(chip, 11)
		local nm = UI.label(f, "", 16, { Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = right and 1 or 2, TextWrapped = false })
		return { f = f, st = st, nm = nm }
	end
	local plY, plR = plBox(false, YOU), plBox(true, THEM)
	local wrap = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 400), LayoutOrder = 4 }, sec)
	UI.new("UISizeConstraint", { MaxSize = Vector2.new(560, 10000) }, wrap)
	local shadowF = UI.new("Frame", { BackgroundColor3 = Color3.fromRGB(23, 47, 122), Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromOffset(0, 14) }, wrap); UI.corner(shadowF, 18)
	local boardF = UI.new("Frame", { BackgroundColor3 = UI.WHITE, Size = UDim2.fromScale(1, 1) }, wrap)
	local statusL = UI.label(sec, "", 18, { LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 45), TextYAlignment = Enum.TextYAlignment.Bottom })
	local botPanel = UI.panel(aside, { LayoutOrder = 1 })
	UI.h(botPanel, "Big John’s level", 20, { Size = UDim2.new(1, 0, 0, 26) })
	local diffSeg, setDiffSeg = UI.seg(botPanel, { { "easy", "Easy" }, { "medium", "Medium" }, { "hard", "Hard" } }, diff, nil, false)
	local noteL = UI.text(botPanel, "", 14)
	local newB = UI.button(botPanel, "New game", { Size = UDim2.new(1, 0, 0, 46) })
	UI.text(botPanel, "You and Big John take turns to go first.", 14)
	local statsF = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46) }, botPanel)
	local onlinePanel = UI.panel(aside, { LayoutOrder = 2, Visible = false })
	local gamePanel = UI.panel(aside, { LayoutOrder = 3, Visible = false })
	UI.h(gamePanel, "Online game", 20, { Size = UDim2.new(1, 0, 0, 26) })
	local gpInfo = UI.text(gamePanel, "", 14)
	local gpRow = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46) }, gamePanel)
	UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalFlex = Enum.UIFlexAlignment.Fill, SortOrder = Enum.SortOrder.LayoutOrder }, gpRow)
	local resignB = UI.ghost(gpRow, "Resign", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 1 })
	local rematchB = UI.button(gpRow, "Rematch", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 2, Visible = false })
	local leaveB = UI.ghost(gpRow, "Leave", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 3 })
	UI.text(aside, "Get four of your counters in a row: across, down or diagonally. Tap a column to drop a counter.", 14, { LayoutOrder = 4 })

	local sayN = 0
	local function say(k, p)
		if math.random() > (p or 1) then return end
		bubble.Text = pick(LINES[k]); bubble.Visible = true
		local u = Instance.new("UIScale"); u.Scale = .6; u.Parent = bubble; UI.tween(u, .3, { Scale = 1 }, Enum.EasingStyle.Back); task.delay(.3, function() u:Destroy() end)
		sayN += 1; local n = sayN; task.delay(3.5, function() if sayN == n then bubble.Visible = false end end)
	end

	------------------------------------------------------------ board UI
	local cols, cells = {}, {}
	local function myP() return mode == "online" and (iAmFirst and 1 or 2) or 1 end
	local human
	local function holeStroke(cell) UI.new("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = .72, Thickness = 2 }, cell) end
	local function build()
		boardF:ClearAllChildren(); UI.corner(boardF, 18); UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(29, 78, 216), Color3.fromRGB(30, 64, 175)) }, boardF)
		cols, cells = {}, {}
		for c = 0, W - 1 do
			local col = UI.new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = UI.WHITE, BackgroundTransparency = 1, Selectable = true }, boardF)
			UI.corner(col, 12); UI.ring(col, 12)
			col.MouseEnter:Connect(function() col.BackgroundTransparency = .88 end)
			col.MouseLeave:Connect(function() col.BackgroundTransparency = 1 end)
			col.SelectionGained:Connect(function() col.BackgroundTransparency = .88 end)
			col.SelectionLost:Connect(function() col.BackgroundTransparency = 1 end)
			col.Activated:Connect(function() human(c) end)
			cols[c] = col; cells[c] = {}
			for r = 0, H - 1 do
				local cell = UI.new("Frame", { BackgroundColor3 = UI.BG }, col); UI.corner(cell, 1000); holeStroke(cell)
				cells[c][r] = cell
			end
		end
	end
	local function layout()
		local w = math.min(560, wrap.AbsoluteSize.X)
		if w <= 0 or not cols[0] then return end
		local gap = math.clamp(w * .013, 4, 10); local pad = math.clamp(w * .018, 6, 14)
		local cw = (w - pad * 2 - gap * (W - 1)) / W
		local hh = pad * 2 + H * cw + (H - 1) * gap + 6
		wrap.Size = UDim2.new(1, 0, 0, hh)
		for c = 0, W - 1 do
			local col = cols[c]
			col.Position = UDim2.fromOffset(pad + c * (cw + gap), pad - 3); col.Size = UDim2.fromOffset(cw, hh - pad * 2 + 6)
			for r = 0, H - 1 do cells[c][r].Position = UDim2.fromOffset(0, 3 + (H - 1 - r) * (cw + gap)); cells[c][r].Size = UDim2.fromOffset(cw, cw) end
		end
	end
	table.insert(conns, wrap:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
	local function disc(c, r, p)
		local cell = cells[c][r]
		local d = UI.new("Frame", { BackgroundColor3 = p == 1 and YOU or THEM, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, cell); UI.corner(d, 1000)
		UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(.12, Color3.fromRGB(240, 240, 240)), ColorSequenceKeypoint.new(.86, Color3.fromRGB(232, 232, 232)), ColorSequenceKeypoint.new(1, Color3.fromRGB(196, 196, 196)) }) }, d)
		local s = cell.AbsoluteSize.X
		local isDefault = look.c == "#c8102e" and look.h == "none"
		if p == myP() and not isDefault then local hs = s * .96 / .64; Art.head(d, look, hs, { Position = UDim2.fromOffset((s - hs) / 2, s * .98 - hs), ZIndex = 3 })
		elseif p == 2 and mode == "bot" then Art.icon(d, { c = "#c8102e" }, s * .78, { Position = UDim2.fromOffset(s * .11, s * .11), ZIndex = 3 }) end
		return d
	end
	local function place(c, r, p, anim)
		local d = disc(c, r, p)
		if anim then
			local fall = H - r
			local dur = .18 + fall * .06
			d.Position = UDim2.fromScale(0, -fall * 1.2)
			task.spawn(function()
				UI.tween(d, dur * .75, { Position = UDim2.fromScale(0, 0) }, Enum.EasingStyle.Quad).Completed:Wait()
				UI.tween(d, dur * .12, { Position = UDim2.fromScale(0, -.12) }, Enum.EasingStyle.Quad).Completed:Wait()
				UI.tween(d, dur * .13, { Position = UDim2.fromScale(0, 0) }, Enum.EasingStyle.Quad)
			end)
		end
	end
	local function newBoard()
		b = {}; heights = {}
		for c = 0, W - 1 do b[c] = {}; heights[c] = 0; for r = 0, H - 1 do b[c][r] = 0 end end
		moves = 0; over = false; build(); layout()
	end
	local function setTurnUI()
		local y, r = not over and turn == 1, not over and turn == 2
		plY.st.Transparency = y and 0 or 1; plY.f.BackgroundTransparency = y and 0 or 1
		plR.st.Transparency = r and 0 or 1; plR.f.BackgroundTransparency = r and 0 or 1
		if over then return end
		if mode == "bot" then statusL.Text = turn == 1 and "Your turn" or "Big John is thinking…"
		else statusL.Text = (not sess) and "Waiting for your opponent to connect…" or (turn == myP() and "Your turn" or (oppName .. "’s turn")) end
	end

	------------------------------------------------------------ rules and Big John (same search as the website)
	local function winLine(B, c, r)
		local p = B[c][r]; if p == 0 then return nil end
		for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 } }) do
			local line = { { c, r } }
			for _, s in ipairs({ 1, -1 }) do
				local x, y = c + d[1] * s, r + d[2] * s
				while x >= 0 and x < W and y >= 0 and y < H and B[x][y] == p do table.insert(line, { x, y }); x += d[1] * s; y += d[2] * s end
			end
			if #line >= 4 then return line end
		end
	end
	local function drop(c, p, anim) if heights[c] >= H then return -1 end local r = heights[c]; heights[c] += 1; b[c][r] = p; moves += 1; place(c, r, p, anim ~= false); return r end
	local function afterMove(c, r)
		local line = winLine(b, c, r)
		if line then
			over = true
			task.delay(.45, function() for _, xy in ipairs(line) do local d = cells[xy[1]][xy[2]]:FindFirstChildWhichIsA("Frame")
				if d then local st = UI.new("UIStroke", { Color = UI.WHITE, Thickness = 4 }, d); task.spawn(function() while st.Parent do UI.tween(st, .7, { Transparency = .85 }).Completed:Wait(); UI.tween(st, .7, { Transparency = 0 }).Completed:Wait() end end) end end end)
			return b[c][r]
		end
		if moves == W * H then over = true; return 0 end
		turn = 3 - turn; return nil
	end
	local function evalFor(B, p)
		local o, s = 3 - p, 0
		for r = 0, H - 1 do if B[3][r] == p then s += 3 elseif B[3][r] == o then s -= 3 end end
		for _, w in ipairs(WINDOWS) do
			local mp, mo = 0, 0
			for _, xy in ipairs(w) do local v = B[xy[1]][xy[2]]; if v == p then mp += 1 elseif v == o then mo += 1 end end
			if not (mp > 0 and mo > 0) then
				if mp == 3 then s += 6 elseif mp == 2 then s += 2 elseif mo == 3 then s -= 7 elseif mo == 2 then s -= 2 end
			end
		end
		return s
	end
	-- think time is counted like the website's, but the search takes short breaks so the game never freezes
	local nodes, spent, budget, lastT = 0, 0, 0, 0
	local function tick()
		nodes += 1
		if nodes % 1024 == 0 then
			local now = os.clock(); spent += now - lastT
			if spent > budget then error("time", 0) end
			task.wait(); lastT = os.clock()
		end
	end
	local function negamax(B, Hs, depth, alpha, beta, p, mv)
		tick()
		if mv == W * H then return 0 end
		for _, c in ipairs(ORDER) do if Hs[c] < H then B[c][Hs[c]] = p; local w = winLine(B, c, Hs[c]); B[c][Hs[c]] = 0; if w then return 100000 - mv end end end
		if depth == 0 then return evalFor(B, p) end
		local best = -1e9
		for _, c in ipairs(ORDER) do
			if Hs[c] < H then
				local r = Hs[c]; Hs[c] += 1; B[c][r] = p
				local v = -negamax(B, Hs, depth - 1, -beta, -alpha, 3 - p, mv + 1)
				B[c][r] = 0; Hs[c] -= 1
				if v > best then best = v end
				if v > alpha then alpha = v end
				if alpha >= beta then break end
			end
		end
		return best
	end
	local function bestMove(p, maxDepth, ms)
		local B, Hs = {}, {}
		local function reset() for c = 0, W - 1 do B[c] = table.clone(b[c]); Hs[c] = heights[c] end end
		reset()
		nodes, spent, budget, lastT = 0, 0, ms / 1000, os.clock()
		local best; for _, c in ipairs(ORDER) do if Hs[c] < H then best = c break end end
		for d = 1, maxDepth do
			local cb, cv = nil, -1e9
			local ok, err = pcall(function()
				for _, c in ipairs(ORDER) do
					if Hs[c] < H then
						local r = Hs[c]; Hs[c] += 1; B[c][r] = p
						local w = winLine(B, c, r)
						local v = w and 100000 or -negamax(B, Hs, d - 1, -1e9, 1e9, 3 - p, moves + 1)
						B[c][r] = 0; Hs[c] -= 1
						if v > cv then cv = v; cb = c end
					end
				end
			end)
			if not ok then if err == "time" then reset() break else error(err) end end
			best = cb
			if cv > 90000 then break end
		end
		return best
	end
	local function botMove()
		local legal = {} for c = 0, W - 1 do if heights[c] < H then table.insert(legal, c) end end
		if diff == "easy" then return math.random() < .45 and pick(legal) or bestMove(2, 2, 200)
		elseif diff == "medium" then return math.random() < .1 and pick(legal) or bestMove(2, 4, 500)
		else return bestMove(2, 10, 1100) end
	end
	local function threatFor(p)
		for c = 0, W - 1 do if heights[c] < H then b[c][heights[c]] = p; local w = winLine(b, c, heights[c]); b[c][heights[c]] = 0; if w then return c end end end
		return -1
	end
	local function showStats()
		statsF:ClearAllChildren(); UI.list(statsF, Enum.FillDirection.Horizontal, 16, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
		local s = stats[diff]
		for i, x in ipairs({ { s.w, "wins" }, { s.l, "losses" }, { s.d, "draws" } }) do
			local f = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(52, 46), LayoutOrder = i }, statsF)
			UI.label(f, tostring(x[1]), 20, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 26) })
			UI.label(f, x[2], 14, { FontFace = UI.T, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 18) })
		end
	end
	local function finish(res)
		setTurnUI()
		local me = myP(); local txt, key
		if res == 0 then txt = "Draw. The board is full."; key = "d"; if mode == "bot" then say("draw") end
		elseif res == me then txt = "You win!"; key = "w"; if mode == "bot" then say("youWin") end
		else txt = mode == "bot" and "Big John wins." or (oppName .. " wins."); key = "l"; if mode == "bot" then say("bjWin") end end
		statusL.Text = txt
		local s = stats[mode == "bot" and diff or "online"]; s[key] += 1; LS.set("bj_c4_stats", stats); showStats()
		if mode == "online" then rematchB.Visible = true; resignB.Active = false; resignB.TextTransparency = .5; if lobby then lobby.free() end end
	end
	function human(c)
		if over or busy or heights[c] >= H then return end
		if mode == "bot" then
			if turn ~= 1 then return end
			local r = drop(c, 1); local res = afterMove(c, r)
			if res ~= nil then return finish(res) end
			setTurnUI(); busy = true
			task.delay(.42 + math.random() * .3, function()
				if not root.Parent or mode ~= "bot" then busy = false return end
				local c2 = botMove(); if not root.Parent or mode ~= "bot" or over then busy = false return end
				local before = threatFor(1); local r2 = drop(c2, 2)
				if before == c2 then say("block", .7) end
				local res2 = afterMove(c2, r2); busy = false
				if res2 ~= nil then return finish(res2) end
				if threatFor(2) ~= -1 then say("threat", .35) else say("mid", .08) end
				setTurnUI()
			end)
			return
		end
		if not sess or turn ~= myP() then return end
		local r = drop(c, myP()); sess.send({ t = "move", c = c, n = moves }); local res = afterMove(c, r)
		if res ~= nil then return finish(res) end
		setTurnUI()
	end
	local function newBotGame()
		mode = "bot"; newBoard(); turn = youFirst and 1 or 2; plY.nm.Text = "You"; plR.nm.Text = "Big John"
		youFirst = not youFirst; LS.set("bj_c4_first", youFirst)
		setTurnUI()
		if turn == 2 then say("bjStart"); busy = true; task.delay(.6, function() if not root.Parent then return end local c = botMove(); local r = drop(c, 2); afterMove(c, r); busy = false; setTurnUI() end)
		else say("start", .6) end
	end
	local function setDiff(d) diff = d; LS.set("bj_c4_diff", d); setDiffSeg(d); noteL.Text = NOTES[d]; showStats() end
	for _, x in ipairs(diffSeg:GetChildren()) do if x:IsA("TextButton") then x.Activated:Connect(function() setDiff(x.Text:lower()); newBotGame() end) end end
	newB.Activated:Connect(newBotGame)

	------------------------------------------------------------ online
	local function setMode(m)
		setModes(m)
		botPanel.Visible = m == "bot"; onlinePanel.Visible = m == "online" and not sess; gamePanel.Visible = m == "online" and sess ~= nil
		if m == "bot" then if sess then sess.close(); sess = nil end if lobby then lobby.reset() end newBotGame()
		else mode = "online"; if not sess then newBoard(); over = true; statusL.Text = "Find someone or challenge a player to start."; plY.nm.Text = "You"; plR.nm.Text = "Opponent"; setTurnUI() end end
	end
	local me = game.Players.LocalPlayer.DisplayName
	local function names() plY.nm.Text = iAmFirst and (me .. " (you)") or oppName; plR.nm.Text = iAmFirst and oppName or (me .. " (you)") end
	local function doRematch()
		iAmFirst = not iAmFirst; want = { me = false, them = false }; newBoard(); turn = 1; names()
		gpInfo.Text = "You are " .. (iAmFirst and "yellow and go first" or "red and go second") .. "."; rematchB.Visible = false; resignB.Active = true; resignB.TextTransparency = 0
		if lobby then lobby.playing() end; setTurnUI()
	end
	local function startOnline(info)
		if sess then sess.close(); sess = nil end
		mode = "online"; oppName = info.opp.name; iAmFirst = info.iFirst
		newBoard(); turn = 1; want = { me = false, them = false }
		sess = Online.session(info, {
			onMsg = function(m)
				if m.t == "move" and not over then
					local c = tonumber(m.c); if not c or turn == myP() or heights[c] == nil or heights[c] >= H then return end
					local r = drop(c, 3 - myP()); local res = afterMove(c, r); if res ~= nil then return finish(res) end; setTurnUI()
				elseif m.t == "resign" and not over then
					over = true; setTurnUI(); statusL.Text = oppName .. " resigned. You win!"; stats.online.w += 1; LS.set("bj_c4_stats", stats); rematchB.Visible = true; resignB.Active = false; if lobby then lobby.free() end
				elseif m.t == "rematch" then want.them = true; if want.me then doRematch() else statusL.Text = oppName .. " wants a rematch." end end
			end,
			onLeft = function() if not over then over = true; setTurnUI(); statusL.Text = oppName .. " left the game." else gpInfo.Text = oppName .. " has left." end rematchB.Visible = false; if lobby then lobby.free() end end,
		})
		setMode("online")
		names(); gpInfo.Text = "You are " .. (iAmFirst and "yellow and go first" or "red and go second") .. "."
		rematchB.Visible = false; resignB.Active = true; resignB.TextTransparency = 0
		if lobby then lobby.playing() end
		setTurnUI()
	end
	local _, lobbyApi = Online.mount(onlinePanel, UI, { kind = "c4", onStart = startOnline })
	lobby = lobbyApi
	rematchB.Activated:Connect(function() if not sess or sess.closed then return end want.me = true; sess.send({ t = "rematch" }); if want.them then doRematch() else statusL.Text = "Rematch asked. Waiting…" end end)
	resignB.Activated:Connect(function() if not sess or over then return end sess.send({ t = "resign" }); over = true; setTurnUI(); statusL.Text = "You resigned."; stats.online.l += 1; LS.set("bj_c4_stats", stats); rematchB.Visible = true; resignB.Active = false; resignB.TextTransparency = .5; lobby.free() end)
	leaveB.Activated:Connect(function() if sess then sess.close(); sess = nil end lobby.reset(); gamePanel.Visible = false; onlinePanel.Visible = true; newBoard(); over = true; statusL.Text = "Find someone or challenge a player to start."; plR.nm.Text = "Opponent"; plY.nm.Text = "You"; setTurnUI() end)
	for _, x in ipairs(modesF:GetChildren()) do if x:IsA("TextButton") then x.Activated:Connect(function() setMode(x.Text == "Online" and "online" or "bot") end) end end
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		if gp then return end
		local n = ({ One = 0, Two = 1, Three = 2, Four = 3, Five = 4, Six = 5, Seven = 6 })[io.KeyCode.Name]
		if n then human(n) end
	end))
	setDiff(diff)
	newBotGame()
	task.defer(function() fit(); layout(); ctx.select(cols[3]) end)
	return function() if sess then sess.close() end if lobby then lobby.destroy() end for _, c in ipairs(conns) do c:Disconnect() end end
end
