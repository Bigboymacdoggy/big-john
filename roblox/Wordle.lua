-- John Wordle: guess the hidden 4, 5, 6 or 7 letter word. Easy, Medium and Hard, with Big John's hints.
local UIS = game:GetService("UserInputService")
local WORDS = require(script.Parent.Parent:WaitForChild("Words"))
local cache = {}
local function list(n, diff)
	local k = n .. diff
	if not cache[k] then local s, t = WORDS[n][diff], {} for i = 1, #s, n do t[#t + 1] = s:sub(i, i + n - 1) end cache[k] = t end
	return cache[k]
end
local okSet = {}
local function valid(w)
	local n = #w
	if not okSet[n] then okSet[n] = {} for _, d in ipairs({ "easy", "medium", "hard" }) do for _, x in ipairs(list(n, d)) do okSet[n][x] = true end end end
	return okSet[n][w]
end
local DIFF = { easy = { label = "Easy", tries = 7, hints = 2 }, medium = { label = "Medium", tries = 6, hints = 1 }, hard = { label = "Hard", tries = 6, hints = 0 } }
local GREEN, YELLOW, GREY, EMPTY = Color3.fromRGB(83, 141, 78), Color3.fromRGB(201, 164, 30), Color3.fromRGB(70, 66, 78), Color3.fromRGB(42, 20, 50)
local LINES = {
	win = { "Fine. You got it.", "Lucky.", "Even Big John is impressed. Slightly.", "Took you long enough." },
	lose = { "The word was %s. Obviously.", "%s. Come on.", "It was %s. Big John knew straight away." },
	bad = { "Not in Big John's word list.", "That's not a word. Big John checked." },
}
local pick = function(t) return t[math.random(#t)] end

return function(root, ctx)
	local UI = ctx.UI
	local conns = {}
	local state = { n = 5, diff = "medium" }
	local target, rows, row, cur, done, hintsLeft = "", {}, 1, "", false, 0
	local keyBtns = {}

	local top = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(150, 56), Size = UDim2.new(1, -300, 0, 46) }, root)
	UI.list(top, Enum.FillDirection.Horizontal, 8)
	UI.label(top, "JOHN WORDLE", 30, { Size = UDim2.fromOffset(230, 40) })
	local lenBtn = UI.button(top, "5 letters", { Size = UDim2.fromOffset(120, 40), TextSize = 16, BackgroundColor3 = UI.BLUE })
	local diffBtn = UI.button(top, "Medium", { Size = UDim2.fromOffset(110, 40), TextSize = 16, BackgroundColor3 = Color3.fromRGB(60, 30, 70) })
	local hintBtn = UI.button(top, "Hint", { Size = UDim2.fromOffset(90, 40), TextSize = 16, BackgroundColor3 = Color3.fromRGB(201, 164, 30) })
	local newBtn = UI.button(top, "New word", { Size = UDim2.fromOffset(120, 40), TextSize = 16, BackgroundColor3 = UI.GREEN })

	local bubble = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 106), Size = UDim2.fromOffset(520, 40), BackgroundTransparency = 1 }, root)
	UI.list(bubble, Enum.FillDirection.Horizontal, 8)
	UI.head(bubble, UI.RED, 36)
	local talk = UI.label(bubble, "Go on then. Guess.", 18, { Size = UDim2.fromOffset(460, 36), Font = UI.BODY, BackgroundColor3 = UI.WHITE, BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(30, 30, 30), TextXAlignment = Enum.TextXAlignment.Left })
	UI.corner(talk, 12); UI.pad(talk, 6)
	local function say(t) talk.Text = t end

	local board = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 154), BackgroundTransparency = 1 }, root)
	local kb = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -14), Size = UDim2.new(1, -20, 0, 170), BackgroundTransparency = 1 }, root)
	UI.new("UISizeConstraint", { MaxSize = Vector2.new(640, 200) }, kb)
	UI.list(kb, Enum.FillDirection.Vertical, 6)

	local function tile(r, i) return rows[r].tiles[i] end
	local function paint(lbl, col, txtCol) lbl.BackgroundColor3 = col; if txtCol then lbl.TextColor3 = txtCol end end
	local function setKey(ch, col)
		local b = keyBtns[ch]; if not b then return end
		local r = col == GREEN and 3 or col == YELLOW and 2 or 1
		if (b:GetAttribute("r") or 0) < r then b:SetAttribute("r", r); b.BackgroundColor3 = col end
	end

	local function build()
		board:ClearAllChildren(); rows = {}
		local tries = DIFF[state.diff].tries
		local availH = root.AbsoluteSize.Y - 154 - 200
		local sz = math.clamp(math.floor(math.min(availH / tries - 6, (root.AbsoluteSize.X - 40) / state.n - 6)), 30, 62)
		board.Size = UDim2.fromOffset(state.n * (sz + 6), tries * (sz + 6))
		UI.list(board, Enum.FillDirection.Vertical, 6)
		for r = 1, tries do
			local fr = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(state.n * (sz + 6), sz), LayoutOrder = r }, board)
			UI.list(fr, Enum.FillDirection.Horizontal, 6)
			local t = {}
			for i = 1, state.n do
				local l = UI.label(fr, "", math.floor(sz * .55), { Size = UDim2.fromOffset(sz, sz), BackgroundTransparency = 0, BackgroundColor3 = EMPTY, LayoutOrder = i })
				UI.corner(l, 8); UI.stroke(l, Color3.fromRGB(110, 80, 120), 2)
				t[i] = l
			end
			rows[r] = { frame = fr, tiles = t }
		end
		for _, b in pairs(keyBtns) do b.BackgroundColor3 = Color3.fromRGB(90, 70, 100); b:SetAttribute("r", nil) end
	end
	local function newWord(keepSay)
		local pool = list(state.n, state.diff)
		target = pool[math.random(#pool)]
		row, cur, done = 1, "", false; hintsLeft = DIFF[state.diff].hints
		lenBtn.Text = state.n .. " letters"; diffBtn.Text = DIFF[state.diff].label; hintBtn.Text = "Hint (" .. hintsLeft .. ")"
		build()
		if not keepSay then say(("%d letters, %d tries. Go on then."):format(state.n, DIFF[state.diff].tries)) end
	end
	local function shake()
		local fr = rows[row].frame; local p = fr.Position
		for i = 1, 6 do fr.Position = p + UDim2.fromOffset(i % 2 == 0 and 8 or -8, 0); task.wait(.03) end
		fr.Position = p
	end
	local function typeCh(ch)
		if done or busy or #cur >= state.n then return end
		cur ..= ch; tile(row, #cur).Text = ch
	end
	local function del() if done or busy or #cur == 0 then return end tile(row, #cur).Text = ""; cur = cur:sub(1, -2) end
	local busy = false
	local function enter()
		if done or busy then return end
		if #cur < state.n then say("Not enough letters."); task.spawn(shake) return end
		if not valid(cur) then say(pick(LINES.bad)); task.spawn(shake) return end
		-- score: greens first, then yellows from what's left
		local res, left = {}, {}
		for i = 1, state.n do local a, b = cur:sub(i, i), target:sub(i, i); if a == b then res[i] = GREEN else left[b] = (left[b] or 0) + 1 end end
		for i = 1, state.n do if not res[i] then local a = cur:sub(i, i); if (left[a] or 0) > 0 then res[i] = YELLOW; left[a] -= 1 else res[i] = GREY end end end
		local word = cur; busy = true
		for i = 1, state.n do
			local l = tile(row, i); local s = l.Size
			task.delay((i - 1) * .12, function()
				UI.tween(l, .1, { Size = UDim2.fromOffset(s.X.Offset, 2) }); task.wait(.1)
				paint(l, res[i]); l:FindFirstChildOfClass("UIStroke").Thickness = 0
				UI.tween(l, .1, { Size = s })
				setKey(word:sub(i, i), res[i])
			end)
		end
		task.wait(state.n * .12 + .15); busy = false
		if word == target then done = true; say(pick(LINES.win)); ctx.toast("You got it in " .. row .. "!")
		elseif row >= DIFF[state.diff].tries then done = true; say(pick(LINES.lose):format(target))
		else row += 1; cur = ""; say(({ "Hmm.", "Keep going.", "Not quite.", "Closer. Maybe." })[math.random(4)]) end
	end
	local function hint()
		if done then return end
		if hintsLeft <= 0 then say(state.diff == "hard" and "No hints on Hard." or "No hints left.") return end
		hintsLeft -= 1; hintBtn.Text = "Hint (" .. hintsLeft .. ")"
		local i = math.random(state.n); say(("Letter %d is %s. You're welcome."):format(i, target:sub(i, i)))
	end

	-- on-screen keyboard (works with touch and a controller)
	local KEYS = { "QWERTYUIOP", "ASDFGHJKL", "<ZXCVBNM>" }
	for r, keys in ipairs(KEYS) do
		local fr = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 50), LayoutOrder = r }, kb)
		UI.list(fr, Enum.FillDirection.Horizontal, 5)
		for i = 1, #keys do
			local ch = keys:sub(i, i)
			local wide = ch == "<" or ch == ">"
			local b = UI.button(fr, ch == "<" and "ENTER" or ch == ">" and "⌫" or ch, { Size = UDim2.new(wide and .14 or .085, 0, 1, 0), TextSize = wide and 14 or 20, BackgroundColor3 = Color3.fromRGB(90, 70, 100), LayoutOrder = i })
			b.Activated:Connect(function() if ch == "<" then task.spawn(enter) elseif ch == ">" then del() else typeCh(ch) end end)
			if not wide then keyBtns[ch] = b end
		end
	end
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		if gp then return end
		local k = io.KeyCode.Name
		if #k == 1 and k:match("%u") then typeCh(k)
		elseif io.KeyCode == Enum.KeyCode.Return then task.spawn(enter)
		elseif io.KeyCode == Enum.KeyCode.Backspace then del()
		elseif io.KeyCode == Enum.KeyCode.ButtonY then hint()
		elseif io.KeyCode == Enum.KeyCode.ButtonX then del() end
	end))
	lenBtn.Activated:Connect(function() state.n = state.n == 7 and 4 or state.n + 1; newWord() end)
	diffBtn.Activated:Connect(function() state.diff = state.diff == "easy" and "medium" or state.diff == "medium" and "hard" or "easy"; newWord() end)
	hintBtn.Activated:Connect(hint)
	newBtn.Activated:Connect(function() newWord() end)
	newWord()
	ctx.select(keyBtns.Q)
	if ctx.usingPad() then ctx.toast("Ⓐ press a key · Ⓧ delete · Ⓨ hint · Ⓑ menu") end
	return function() for _, c in ipairs(conns) do c:Disconnect() end end
end
