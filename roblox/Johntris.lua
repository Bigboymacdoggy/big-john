local Snd = require(game:GetService("ReplicatedStorage"):WaitForChild("BJ"):WaitForChild("Snd"))
-- Johntris, ported from the website: same pieces, colours, face blocks, kicks, scoring, speeds, hold and 3 next pieces.
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local COLS, ROWS, HID = 10, 20, 2
local SHAPES = { I = { { 0, 1 }, { 1, 1 }, { 2, 1 }, { 3, 1 } }, O = { { 1, 0 }, { 2, 0 }, { 1, 1 }, { 2, 1 } }, T = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 2, 1 } }, S = { { 1, 0 }, { 2, 0 }, { 0, 1 }, { 1, 1 } }, Z = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 2, 1 } }, J = { { 0, 0 }, { 0, 1 }, { 1, 1 }, { 2, 1 } }, L = { { 2, 0 }, { 0, 1 }, { 1, 1 }, { 2, 1 } } }
local KEYS_ORDER = { "I", "O", "T", "S", "Z", "J", "L" }
local HEX = { I = "#35c9f0", O = "#f5c518", T = "#b04fe0", S = "#3ddc84", Z = "#e8364f", J = "#3b6ff0", L = "#ff8a2a" }
local function c3(h) local n = tonumber(h:sub(2), 16) return Color3.fromRGB(math.floor(n / 65536), math.floor(n / 256) % 256, n % 256) end
local KICKS = { { 0, 0 }, { -1, 0 }, { 1, 0 }, { 0, -1 }, { -2, 0 }, { 2, 0 }, { 0, 1 } }
local BG, BOX, LINE, LABEL, BOARD = Color3.fromRGB(18, 12, 22), Color3.fromRGB(30, 20, 36), Color3.fromRGB(58, 42, 68), Color3.fromRGB(201, 179, 214), Color3.fromRGB(11, 7, 14)

return function(root, ctx)
	local UI, LS, Art = ctx.UI, ctx.LS, ctx.UI.Art
	LS.ready()
	root.BackgroundColor3 = BG
	local conns = {}
	local grid, cur, hold, canHold, queue, bag = nil, nil, nil, true, {}, {}
	local score, lines, level, over, paused, dropT, lockT, clearing = 0, 0, 1, true, false, 0, 0, nil
	local function tone(f, d, type, v, t0) Snd.tone(f, f, d, type or "square", v or .05, t0) end
	local sfx = { move = function() tone(220, .04, "square", .02) end, rot = function() tone(440, .05, "triangle", .04) end, drop = function() tone(110, .12, "sine", .12) end,
		clear = function(n) for i, f in ipairs({ 523, 659, 784, 1047 }) do if i <= n then tone(f, .15, "triangle", .08, (i - 1) * .06) end end end,
		level = function() for i, f in ipairs({ 523, 784, 1047 }) do tone(f, .2, "square", .05, (i - 1) * .1) end end }
	local TUNE = { { 659, 1 }, { 587, 1 }, { 523, 2 }, { 587, 1 }, { 659, 1 }, { 784, 2 }, { 659, 1 }, { 587, 1 }, { 523, 1 }, { 440, 1 }, { 494, 2 }, { 523, 2 }, { 392, 1 }, { 440, 1 }, { 494, 1 }, { 523, 1 }, { 587, 2 }, { 494, 2 }, { 440, 4 } }
	local mOn, mi, mTok = LS.get("bj_tris_music", true), 0, 0
	local function music(on)
		mTok += 1; local my = mTok
		if not on or not mOn then return end
		task.spawn(function()
			while my == mTok and not over do
				local beat = .2 * .97 ^ (level - 1)
				if not paused then local n = TUNE[mi % #TUNE + 1]; tone(n[1], beat * n[2] * .9, "triangle", .035); tone(n[1] / 4, beat * n[2] * .9, "sine", .04); mi += 1; task.wait(beat * n[2]) else task.wait(.2) end
			end
		end)
	end
	local best = LS.get("bj_tris_best", 0)
	local flashText, flashTime = "", 0
	local CS = 30

	-- block picture: the website draws a face on each block
	local function block(parent, k, alpha)
		local id = Art.TRIS and Art.TRIS[k]
		local b
		if id then b = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.id(id), ImageTransparency = 1 - (alpha or 1) }, parent)
		else b = UI.new("Frame", { BackgroundColor3 = c3(HEX[k]), BackgroundTransparency = 1 - (alpha or 1), BorderSizePixel = 0 }, parent); UI.corner(b, 6) end
		return b
	end

	------------------------------------------------------------ layout
	local gm = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 10), Size = UDim2.new(1, 0, 1, -10) }, root)
	local row = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, 0), Size = UDim2.fromOffset(600, 600) }, gm)
	local function box(parent, y, h)
		local b = UI.new("Frame", { BackgroundColor3 = BOX, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, h) }, parent)
		UI.corner(b, 12); UI.stroke(b, LINE, 2); return b
	end
	local left = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(110, 500) }, row)
	local right = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(110, 500) }, row)
	local holdBox = box(left, 0, 92)
	UI.label(holdBox, "HOLD", 12, { TextColor3 = LABEL, Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 16), FontFace = UI.B })
	local holdC = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 24), Size = UDim2.fromOffset(90, 60) }, holdBox)
	local statVals = {}
	for i, nme in ipairs({ "SCORE", "LINES", "LEVEL" }) do
		local b = box(left, 92 + 10 + (i - 1) * 74, 64)
		UI.label(b, nme, 11, { TextColor3 = LABEL, Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 14) })
		statVals[nme] = UI.label(b, "0", 22, { FontFace = UI.H, TextColor3 = UI.WHITE, Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 28) })
	end
	local nextBox = box(right, 0, 220)
	UI.label(nextBox, "NEXT", 12, { TextColor3 = LABEL, Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 16) })
	local nextC = {}
	for i = 1, 3 do nextC[i] = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 24 + (i - 1) * 62), Size = UDim2.fromOffset(90, 60) }, nextBox) end
	local pauseBox = box(right, 230, 56)
	local pauseB = UI.button(pauseBox, "Pause", { BackgroundColor3 = Color3.fromRGB(42, 31, 48), TextSize = 14, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.new(1, -16, 0, 36) })
	pauseB.Border.Color = Color3.fromRGB(74, 58, 84)
	local board = UI.new("Frame", { BackgroundColor3 = BOARD, ClipsDescendants = true }, row)
	UI.corner(board, 10); UI.stroke(board, LINE, 3)
	local gridLines = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, board)
	local layer = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, board)
	local flashL = UI.label(board, "", 34, { FontFace = UI.H, TextColor3 = UI.HI, TextStrokeColor3 = BG, TextStrokeTransparency = 0, Position = UDim2.fromScale(0, .4), Size = UDim2.new(1, 0, 0, 44), ZIndex = 5 })
	local pauseOv = UI.new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .4, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 6 }, board)
	UI.label(pauseOv, "PAUSED", 36, { FontFace = UI.H, TextColor3 = UI.WHITE, Position = UDim2.fromScale(0, .45), Size = UDim2.new(1, 0, 0, 44), ZIndex = 7 })
	local overF = UI.new("Frame", { BackgroundColor3 = Color3.fromRGB(10, 6, 14), BackgroundTransparency = .18, Size = UDim2.fromScale(1, 1), ZIndex = 8 }, board)
	UI.corner(overF, 10); UI.list(overF, Enum.FillDirection.Vertical, 10); UI.pad(overF, 10)
	local oT = UI.label(overF, "JOHNTRIS", 38, { FontFace = UI.H, TextColor3 = Color3.fromRGB(255, 77, 102), LayoutOrder = 1, ZIndex = 9, TextStrokeColor3 = Color3.fromRGB(85, 0, 0), TextStrokeTransparency = .2, TextScaled = true, TextWrapped = false, Size = UDim2.new(1, 0, 0, 44) })
	UI.new("UITextSizeConstraint", { MaxTextSize = 40, MinTextSize = 20 }, oT)
	local oP = UI.label(overF, "Stack the blocks. Clear lines. Don’t reach the top.", 16, { TextColor3 = UI.WHITE, LayoutOrder = 2, ZIndex = 9, AutomaticSize = Enum.AutomaticSize.Y, RichText = true })
	local goB = UI.button(overF, "Play", { LayoutOrder = 3, ZIndex = 9, TextSize = 17, Size = UDim2.fromOffset(0, 42), AutomaticSize = Enum.AutomaticSize.X })
	UI.new("UIPadding", { PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 24) }, goB)
	local bestL = UI.label(overF, best > 0 and ("Best: " .. best) or "", 13, { TextColor3 = LABEL, LayoutOrder = 4, ZIndex = 9 })
	-- phone buttons and the keys line
	local touch = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 58), Visible = UIS.TouchEnabled }, gm)
	UI.list(touch, Enum.FillDirection.Horizontal, 8)
	local keysL = UI.label(gm, "Keys: ← → move · ↑ or X rotate · Z rotate back · ↓ soft drop · Space hard drop · C hold · P pause. Controller: D-pad move · Ⓐ rotate · Ⓧ rotate back · Ⓨ hard drop · LB/RB hold · Start pause.", 12, { FontFace = UI.T, TextColor3 = Color3.fromRGB(169, 152, 179), Size = UDim2.new(1, -20, 0, 34), Visible = not UIS.TouchEnabled })

	local function layout()
		local H = math.min(gm.AbsoluteSize.Y * .78, 640)
		if UIS.TouchEnabled then H = math.min(H, gm.AbsoluteSize.Y - 90) end
		local W = H / 2
		local narrow = gm.AbsoluteSize.X < 520
		local sw = narrow and 62 or 110
		if narrow then H = math.min(H, (gm.AbsoluteSize.X - 160) * 2); W = H / 2 end
		local gap = narrow and 6 or 14
		CS = W / COLS
		row.Size = UDim2.fromOffset(sw * 2 + gap * 2 + W, H)
		left.Size = UDim2.fromOffset(sw, H); right.Size = UDim2.fromOffset(sw, H); right.Position = UDim2.fromOffset(sw + gap * 2 + W, 0)
		board.Position = UDim2.fromOffset(sw + gap, 0); board.Size = UDim2.fromOffset(W, H)
		touch.Position = UDim2.fromOffset(0, H + 12); keysL.Position = UDim2.new(0, 10, 0, H + 10)
		gridLines:ClearAllChildren()
		for x = 1, COLS - 1 do UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = .95, BorderSizePixel = 0, Position = UDim2.fromOffset(x * CS, 0), Size = UDim2.new(0, 1, 1, 0) }, gridLines) end
		for y = 1, ROWS - 1 do UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = .95, BorderSizePixel = 0, Position = UDim2.fromOffset(0, y * CS), Size = UDim2.new(1, 0, 0, 1) }, gridLines) end
	end
	table.insert(conns, gm:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
	layout()

	------------------------------------------------------------ the game (same rules as the website)
	local function rot(cells, dir, k)
		local n = k == "I" and 4 or 3
		if k == "O" then return cells end
		local out = {}
		for i, c in ipairs(cells) do local x, y = c[1], c[2]; out[i] = dir > 0 and { n - 1 - y, x } or { y, n - 1 - x } end
		return out
	end
	local function newPiece(k) local cells = {} for i, c in ipairs(SHAPES[k]) do cells[i] = { c[1], c[2] } end return { k = k, cells = cells, x = 3, y = 0 } end
	local function refill()
		if #bag == 0 then bag = table.clone(KEYS_ORDER); for i = #bag, 2, -1 do local j = math.random(i); bag[i], bag[j] = bag[j], bag[i] end end
		return table.remove(bag)
	end
	local function fits(p, dx, dy, cells)
		dx, dy, cells = dx or 0, dy or 0, cells or p.cells
		for _, c in ipairs(cells) do
			local x, y = p.x + c[1] + dx, p.y + c[2] + dy
			if x < 0 or x >= COLS or y >= ROWS + HID then return false end
			if y >= 0 and grid[y + 1][x + 1] then return false end
		end
		return true
	end
	local function stats() statVals.SCORE.Text = tostring(score); statVals.LINES.Text = tostring(lines); statVals.LEVEL.Text = tostring(level) end
	local function mini(holder, k, dim)
		holder:ClearAllChildren(); if not k then return end
		local cells = SHAPES[k]; local minx, maxx, miny, maxy = 9, -9, 9, -9
		for _, c in ipairs(cells) do minx = math.min(minx, c[1]); maxx = math.max(maxx, c[1]); miny = math.min(miny, c[2]); maxy = math.max(maxy, c[2]) end
		local s = 17; local w, h = (maxx - minx + 1), (maxy - miny + 1)
		local ox, oy = (90 - w * s) / 2 - minx * s, (60 - h * s) / 2 - miny * s
		for _, c in ipairs(cells) do local b = block(holder, k, dim and .4 or 1); b.Position = UDim2.fromOffset(ox + c[1] * s, oy + c[2] * s); b.Size = UDim2.fromOffset(s, s) end
	end
	local function drawSide() mini(holdC, hold, not canHold); for i = 1, 3 do mini(nextC[i], queue[i]) end end
	local function bubble(t) flashText = t; flashTime = 1.2 end
	local function speed() return math.max(.05, .8 * .85 ^ (level - 1)) end
	local endGame
	local function spawn()
		cur = newPiece(table.remove(queue, 1)); table.insert(queue, refill()); canHold = true; lockT = 0
		if not fits(cur) then return endGame() end
		drawSide()
	end
	local function start()
		grid = {}; for y = 1, ROWS + HID do grid[y] = {} end
		bag = {}; queue = { refill(), refill(), refill() }; hold = nil; score = 0; lines = 0; level = 1; over = false; paused = false; clearing = nil
		overF.Visible = false; spawn(); stats(); music(true)
	end
	function endGame()
		over = true; music(false)
		if score > best then best = score; LS.set("bj_tris_best", best) end
		oT.Text = "GAME OVER"; oP.Text = ("Score <b>%d</b> · Lines <b>%d</b>"):format(score, lines); goB.Text = "Play again"; bestL.Text = "Best: " .. best
		overF.Visible = true; ctx.select(goB)
	end
	local function active() return not over and not paused and not clearing and cur end
	local function move(dx) if not active() then return end if fits(cur, dx, 0) then cur.x += dx; lockT = 0; sfx.move() end end
	local function rotate(dir)
		if not active() then return end
		local nc = rot(cur.cells, dir, cur.k)
		for _, k in ipairs(KICKS) do if fits(cur, k[1], k[2], nc) then cur.cells = nc; cur.x += k[1]; cur.y += k[2]; lockT = 0; sfx.rot() return end end
	end
	local lock
	local function soft() if not active() then return end if fits(cur, 0, 1) then cur.y += 1; score += 1; stats(); dropT = 0 end end
	local function hard() if not active() then return end local n = 0 while fits(cur, 0, 1) do cur.y += 1; n += 1 end score += n * 2; stats(); lock(); sfx.drop() end
	local function doHold()
		if not active() or not canHold then return end
		local k = cur.k
		if hold then cur = newPiece(hold) else cur = newPiece(table.remove(queue, 1)); table.insert(queue, refill()) end
		hold = k; canHold = false; drawSide(); sfx.rot()
	end
	function lock()
		for _, c in ipairs(cur.cells) do local y = cur.y + c[2] if y >= 0 then grid[y + 1][cur.x + c[1] + 1] = cur.k end end
		local allHidden = true
		for _, c in ipairs(cur.cells) do if cur.y + c[2] >= HID then allHidden = false end end
		if allHidden then return endGame() end
		local full = {}
		for y = 0, ROWS + HID - 1 do local ok = true for x = 1, COLS do if not grid[y + 1][x] then ok = false break end end if ok then table.insert(full, y) end end
		cur = nil
		if #full > 0 then
			clearing = { rows = full, t = 0 }; sfx.clear(#full)
			if #full == 4 then bubble("JOHNTRIS!") elseif math.random() < .25 then bubble(({ "Nice.", "Clean.", "Tidy." })[math.random(3)]) end
		else spawn() end
	end
	local function finishClear()
		for _, y in ipairs(clearing.rows) do table.remove(grid, y + 1); table.insert(grid, 1, {}) end
		local n = #clearing.rows
		score += ({ 100, 300, 500, 800 })[n] * level; lines += n
		local nl = math.floor(lines / 10) + 1
		if nl > level then level = nl; sfx.level(); bubble("Level " .. level) end
		clearing = nil; stats(); spawn()
	end
	local function togglePause() if over then return end paused = not paused; pauseB.Text = paused and "Resume" or "Pause" end

	------------------------------------------------------------ drawing (a pool of block pictures, redrawn each frame)
	local pool, used = {}, 0
	local function put(x, y, k, ghost)
		used += 1
		local b = pool[used]
		if not b or b:GetAttribute("k") ~= (ghost and "g" or k) then
			if b then b:Destroy() end
			if ghost then b = UI.new("Frame", { BackgroundTransparency = 1 }, layer); local s = UI.stroke(b, c3(HEX[k]), 2); s.Transparency = .5; b:SetAttribute("k", "g")
			else b = block(layer, k); b:SetAttribute("k", k) end
			pool[used] = b
		end
		if ghost then b.UIStroke.Color = c3(HEX[k]); b.Position = UDim2.fromOffset(x * CS + 3, y * CS + 3); b.Size = UDim2.fromOffset(CS - 6, CS - 6)
		else b.Position = UDim2.fromOffset(x * CS, y * CS); b.Size = UDim2.fromOffset(CS, CS) end
		b.Visible = true
		return b
	end
	local whites = {}
	local function draw()
		used = 0
		for _, w in ipairs(whites) do w.Visible = false end
		local wi = 0
		if grid then
			for y = HID, ROWS + HID - 1 do for x = 0, COLS - 1 do
				local k = grid[y + 1][x + 1]
				if k then
					local cl = false
					if clearing then for _, r in ipairs(clearing.rows) do if r == y then cl = true end end end
					if cl then
						wi += 1; local w = whites[wi] or UI.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = UI.WHITE }, layer); whites[wi] = w
						w.Visible = true; w.BackgroundTransparency = math.clamp(clearing.t * 3, 0, 1); w.Position = UDim2.fromOffset(x * CS, (y - HID) * CS); w.Size = UDim2.fromOffset(CS, CS)
					else put(x, y - HID, k) end
				end
			end end
		end
		if cur and not over then
			local gy = 0 while fits(cur, 0, gy + 1) do gy += 1 end
			for _, c in ipairs(cur.cells) do local y = cur.y + c[2] + gy - HID if y >= 0 then put(cur.x + c[1], y, cur.k, true) end end
			for _, c in ipairs(cur.cells) do local y = cur.y + c[2] - HID if y >= 0 then put(cur.x + c[1], y, cur.k) end end
		end
		for i = used + 1, #pool do pool[i].Visible = false end
		flashL.Visible = flashTime > 0; flashL.Text = flashText; flashL.TextTransparency = 1 - math.min(1, flashTime * 2); flashL.TextStrokeTransparency = flashL.TextTransparency
		pauseOv.Visible = paused and not over
	end
	table.insert(conns, RunService.Heartbeat:Connect(function(dt)
		dt = math.min(.05, dt); flashTime = math.max(0, flashTime - dt)
		if not over and not paused then
			if clearing then clearing.t += dt; if clearing.t > .3 then finishClear() end
			elseif cur then
				dropT += dt
				if dropT >= speed() then dropT = 0; if fits(cur, 0, 1) then cur.y += 1; lockT = 0 end end
				if cur and not fits(cur, 0, 1) then lockT += dt; if lockT > .5 then lock() end end
			end
		end
		draw()
	end))

	------------------------------------------------------------ input (keys repeat after 170ms, like the website)
	local acts = { left = function() move(-1) end, right = function() move(1) end, rot = function() rotate(1) end, rotb = function() rotate(-1) end, soft = soft, drop = hard, hold = doHold, pause = togglePause }
	local rep = {}
	local function press(a) if over and a ~= "pause" then return end acts[a]() end
	local function holdKey(a)
		press(a)
		if a == "left" or a == "right" or a == "soft" then
			rep[a] = (rep[a] or 0) + 1; local my = rep[a]
			task.delay(.17, function() while rep[a] == my and root.Parent do press(a); task.wait(a == "soft" and .04 or .055) end end)
		end
	end
	local function release(a) rep[a] = (rep[a] or 0) + 1 end
	local K = { Left = "left", Right = "right", Up = "rot", X = "rot", Z = "rotb", Down = "soft", Space = "drop", C = "hold", LeftShift = "hold", RightShift = "hold", P = "pause", Escape = "pause",
		DPadLeft = "left", DPadRight = "right", DPadDown = "soft", DPadUp = "drop", ButtonA = "rot", ButtonX = "rotb", ButtonY = "drop", ButtonL1 = "hold", ButtonR1 = "hold", ButtonStart = "pause" }
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		local a = K[io.KeyCode.Name]; if not a then return end
		if gp and io.UserInputType == Enum.UserInputType.Keyboard then return end
		if over and (io.KeyCode == Enum.KeyCode.Space or io.KeyCode == Enum.KeyCode.Return) then start() return end
		if over and io.KeyCode == Enum.KeyCode.ButtonA and overF.Visible then return end -- Ⓐ presses the Play button instead
		holdKey(a)
	end))
	table.insert(conns, UIS.InputEnded:Connect(function(io) local a = K[io.KeyCode.Name] if a then release(a) end end))
	for _, d in ipairs({ { "left", "◀" }, { "rot", "⟳" }, { "right", "▶" }, { "soft", "▼" }, { "drop", "⤓" }, { "hold", "H" } }) do
		local b = UI.button(touch, d[2], { BackgroundColor3 = Color3.fromRGB(36, 26, 42), TextSize = 22, Size = UDim2.fromOffset(64, 58) })
		b.Border.Color = Color3.fromRGB(74, 58, 84); b.UICorner.CornerRadius = UDim.new(0, 14)
		b.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then holdKey(d[1]) end end)
		b.InputEnded:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then release(d[1]) end end)
	end
	-- swipe on the board: drag sideways to move, down to drop, tap to rotate
	local sw = nil
	board.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then sw = { x = io.Position.X, y = io.Position.Y, t = os.clock(), moved = false } end end)
	table.insert(conns, UIS.InputChanged:Connect(function(io)
		if not sw or not (io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseMovement) then return end
		local dx = io.Position.X - sw.x
		while math.abs(dx) > CS do move(math.sign(dx)); sw.x += math.sign(dx) * CS; dx = io.Position.X - sw.x; sw.moved = true end
		if io.Position.Y - sw.y > CS * 1.2 then soft(); sw.y += CS * .9; sw.moved = true end
	end))
	table.insert(conns, UIS.InputEnded:Connect(function(io)
		if not sw or not (io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1) then return end
		local dt, dy = os.clock() - sw.t, io.Position.Y - sw.y
		if not sw.moved and dt < .25 then rotate(1) elseif dy > 60 and dt < .25 then hard() end
		sw = nil
	end))
	pauseB.Activated:Connect(togglePause); goB.Activated:Connect(start)
	ctx.select(goB)
	return function() over = true; music(false); for _, c in ipairs(conns) do c:Disconnect() end end
end
