-- Big John Wordle, ported from the website: Daily (same word as the website each day), Unlimited and Revision,
-- 4 to 7 letters, Easy/Medium/Hard (Hard makes you use the letters you've found), hints, stats and settings.
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local BJ = script.Parent.Parent
local REV = require(BJ:WaitForChild("WRev"))
local SUBJ = { "All", "IT", "Web", "English", "History", "Psychology" }
local WLraw = {}
local WL = {}
local function split(s, n) local t = {} for i = 1, #s, n do t[#t + 1] = s:sub(i, i + n - 1):lower() end return t end
local function loadLen(n)
	if not WL[n] then
		local m = require(BJ:WaitForChild("W" .. n))
		WL[n] = { easy = split(m.easy, n), medium = split(m.medium, n), hard = split(m.hard, n), allowed = split(m.allowed, n) }
	end
	return WL[n]
end
local okSets = {}
local function okSet(n)
	if not okSets[n] then
		local s = {}
		for _, k in ipairs({ "allowed", "easy", "medium", "hard" }) do for _, w in ipairs(WL[n][k]) do s[w] = true end end
		for _, r in ipairs(REV) do if #r[1] == n then s[r[1]:lower()] = true end end
		okSets[n] = s
	end
	return okSets[n]
end
local DIFF = { easy = { label = "Easy", tries = 7, hints = 2, rule = false, pool = { "easy" } }, medium = { label = "Medium", tries = 6, hints = 1, rule = false, pool = { "medium" } }, hard = { label = "Hard", tries = 6, hints = 0, rule = true, pool = { "hard" } } }
local DIFF_ORDER = { "easy", "medium", "hard" }
local LINES = {
	g1 = { "Not bad.", "Go on.", "Hm.", "Interesting.", "Bold start.", "Okay." },
	none = { "Nothing. Ouch.", "Zero letters. Classic.", "Clean miss." },
	good = { "Now we’re talking.", "Ooh.", "Getting warm.", "Closer.", "Nice." },
	lot = { "So close.", "You can smell it.", "One more push." },
	mid = { "Think.", "Hmm.", "Careful now.", "Tick tock.", "Come on." },
	last = { "Last go. No pressure.", "Final guess. Don’t choke." },
	bad = { "Not a word.", "Is that English?", "Real words only.", "Made that up?" },
	win1 = { "First go? Suspicious.", "Hacker.", "No way." }, win2 = { "Genius.", "Show-off.", "Impressive." }, win = { "Nice one.", "Fine. You win.", "Not bad.", "Got there." }, winLate = { "Phew.", "Close one.", "Cutting it fine." },
	lose = { "Unlucky.", "Too bad.", "Bruh.", "Next time." },
	hint = { "Fine. Here.", "Just this once.", "Don’t tell anyone." },
}
local MODES = { daily = "Daily", free = "Unlimited", rev = "Revision" }
local function pick(t) return t[math.random(#t)] end
local function blankStats() return { p = 0, w = 0, s = 0, b = 0, d = { 0, 0, 0, 0, 0, 0, 0 } } end
-- days since 1 Jan 2026 on your own clock, same as the website
local function dayNo()
	local t = os.date("*t")
	local a = os.time({ year = t.year, month = t.month, day = t.day, hour = 12 })
	local b = os.time({ year = 2026, month = 1, day = 1, hour = 12 })
	return math.floor((a - b) / 86400 + .5)
end
-- Math.imul(x, 1103515245) + 12345 >>> 0, done without losing precision
local function lcg(x)
	local a = 1103515245
	local hi, lo = math.floor(x / 65536), x % 65536
	local p = ((hi * a) % 65536) * 65536 + lo * a
	return (p + 12345) % 4294967296
end
local C = {
	g = Color3.fromRGB(74, 158, 79), y = Color3.fromRGB(212, 167, 44), x = Color3.fromRGB(124, 114, 117),
	cbg = Color3.fromRGB(245, 121, 58), cby = Color3.fromRGB(133, 192, 249),
	key = Color3.fromRGB(230, 220, 215), tileBorder = Color3.fromRGB(203, 189, 182),
}

return function(root, ctx)
	local UI, LS = ctx.UI, ctx.LS
	LS.ready()
	local conns = {}
	local set = { cb = false, talk = true, len = 5, diff = "medium" }
	for k, v in pairs(LS.get("bj_wd_set", {})) do set[k] = v end
	local mode, subj = LS.get("bj_wd_mode", "daily"), LS.get("bj_wd_subj", "All")
	local target, L, diff, clue, rows, cur, done, busy, hints, keys = "", 5, "medium", nil, {}, "", false, false, {}, {}
	local stats = { daily = blankStats(), free = blankStats(), rev = blankStats() }
	for k, v in pairs(LS.get("bj_wd_stats", {})) do stats[k] = v; while #stats[k].d < 7 do table.insert(stats[k].d, 0) end end
	local function D() return DIFF[diff] or DIFF.medium end
	local function tries() return D().tries end
	local function col(s) if s == "g" then return set.cb and C.cbg or C.g elseif s == "y" then return set.cb and C.cby or C.y else return C.x end end
	local function txtCol(s) return (s == "y" and set.cb) and Color3.fromRGB(16, 32, 46) or UI.WHITE end
	local function pool() local t = {} for _, k in ipairs(D().pool) do for _, w in ipairs(WL[L][k]) do t[#t + 1] = w end end return t end
	local dailyCache = {}
	local function dailyWord()
		local k = L .. diff
		if not dailyCache[k] then
			local a = pool(); table.sort(a)
			local x = 20260101 + L * 1009 + #diff * 7919
			local function rnd() x = lcg(x) return x / 4294967296 end
			for i = #a, 2, -1 do local j = math.floor(rnd() * i) + 1; a[i], a[j] = a[j], a[i] end
			dailyCache[k] = a
		end
		local a = dailyCache[k]
		return a[(dayNo() % #a) + 1]
	end

	------------------------------------------------------------------ layout (the website's <main>, max 520 wide)
	local main = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 10), Size = UDim2.new(1, -20, 1, -16) }, root)
	UI.new("UISizeConstraint", { MaxSize = Vector2.new(500, 4000) }, main)
	UI.list(main, Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	local modesF, setModes = UI.seg(main, { { "daily", "Daily" }, { "free", "Unlimited" }, { "rev", "Revision" } }, mode, nil, true, { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 46) })
	local opts = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 2 }, main)
	local subjF = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 3, Visible = false }, main)
	UI.list(subjF, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Left)
	local bar = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 4 }, main)
	local face = UI.head(bar, ctx.look().c, 36, nil, ctx.look().h); face.Position = UDim2.fromOffset(0, 2)
	local sayL = UI.label(bar, "", 15, { FontFace = UI.TB, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -150, 0, 20), TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
	local subL = UI.label(bar, "", 12, { FontFace = UI.TB, TextColor3 = UI.MUT, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(44, 20), Size = UDim2.new(1, -150, 0, 16) })
	local hintB = UI.ghost(bar, "Hint", { AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, 0, .5, 0), Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, TextSize = 13 })
	UI.new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, hintB); hintB.UICorner.CornerRadius = UDim.new(0, 10)
	local clueL = UI.text(main, "", 14, { LayoutOrder = 5, TextColor3 = UI.INK, BackgroundTransparency = 0, BackgroundColor3 = UI.CARD, Visible = false })
	UI.corner(clueL, 12); UI.pad(clueL, 7, 12); local cs = UI.stroke(clueL, UI.LINE2, 2)
	local boardF = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 200), LayoutOrder = 6, ClipsDescendants = false }, main)
	local grid = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5) }, boardF)
	local kb = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 180), LayoutOrder = 7 }, main)
	UI.list(kb, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)

	local tilesRows = {} -- [r] = { frame, tiles = {} }
	local keyBtns = {}
	local tileSize = 56
	local keyH = 56
	local function fit()
		keyH = workspace.CurrentCamera.ViewportSize.Y <= 640 and 48 or 56 -- website: shorter keys on short screens
		kb.Size = UDim2.new(1, 0, 0, keyH * 3 + 12)
		for _, r in ipairs(kb:GetChildren()) do if r:IsA("Frame") then r.Size = UDim2.new(1, 0, 0, keyH) end end
		local h = main.AbsoluteSize.Y - (46 + 36 + 40 + 8 * 6) - (subjF.Visible and 40 or 0) - (clueL.Visible and clueL.AbsoluteSize.Y + 8 or 0) - (keyH * 3 + 12) - 8
		boardF.Size = UDim2.new(1, 0, 0, math.max(60, h))
		local w = main.AbsoluteSize.X
		local gap = 5
		local t = math.min((math.min(w, 330 * L / 5 + 30) - gap * (L - 1)) / L, (math.max(60, h) - gap * (tries() - 1)) / tries(), L >= 7 and 52 or 62)
		t = math.max(16, math.floor(t))
		tileSize = t
		grid.Size = UDim2.fromOffset(L * t + gap * (L - 1), tries() * t + gap * (tries() - 1))
		for r, row in pairs(tilesRows) do
			row.frame.Position = UDim2.fromOffset(0, (r - 1) * (t + gap)); row.frame.Size = UDim2.fromOffset(L * t + gap * (L - 1), t)
			for i, tl in ipairs(row.tiles) do tl.Position = UDim2.fromOffset((i - 1) * (t + gap) + t / 2, t / 2); tl.Size = UDim2.fromOffset(t, t); tl.TextSize = math.clamp(math.floor(t * .52), 18, 32) end
		end
	end
	table.insert(conns, main:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))

	local function build()
		grid:ClearAllChildren(); tilesRows = {}
		for r = 1, tries() do
			local fr = UI.new("Frame", { BackgroundTransparency = 1 }, grid)
			local ts = {}
			for i = 1, L do
				local t = UI.label(fr, "", 28, { FontFace = UI.H, AnchorPoint = Vector2.new(.5, .5), BackgroundTransparency = 0, BackgroundColor3 = UI.WHITE, TextWrapped = false })
				UI.corner(t, 6); local st = UI.stroke(t, C.tileBorder, 2); st.Name = "B"
				ts[i] = t
			end
			tilesRows[r] = { frame = fr, tiles = ts }
		end
		-- keyboard
		kb:ClearAllChildren(); keyBtns = {}
		UI.list(kb, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
		for ri, r in ipairs({ "qwertyuiop", "_asdfghjkl_", "+zxcvbnm-" }) do
			local fr = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), LayoutOrder = ri }, kb)
			UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, HorizontalFlex = Enum.UIFlexAlignment.Fill }, fr)
			for i = 1, #r do
				local c = r:sub(i, i)
				if c == "_" then
					UI.new("Frame", { BackgroundTransparency = 1, LayoutOrder = i, Size = UDim2.new(0, 10, 1, 0) }, fr).Name = "half"
				else
					local wide = c == "+" or c == "-"
					local b = UI.new("TextButton", { Text = c == "+" and "ENTER" or c == "-" and "⌫" or c:upper(), FontFace = UI.B, TextSize = wide and (c == "-" and 20 or 12) or 16, TextColor3 = UI.INK, BackgroundColor3 = C.key, AutoButtonColor = true, LayoutOrder = i, Size = UDim2.new(0, 10, 1, 0), Selectable = true }, fr)
					UI.corner(b, 7); UI.ring(b, 7)
					if c == "-" then b.Text = ""; UI.new("ImageLabel", { BackgroundTransparency = 1, Image = UI.Art.id(UI.Art.UI.backspace), ImageColor3 = UI.INK, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(22, 22) }, b) end
					local fl = UI.new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Custom, GrowRatio = wide and 1.55 or 1, ShrinkRatio = 1 }, b)
					UI.new("UISizeConstraint", { MaxSize = Vector2.new(wide and 70 or 46, 56) }, b)
					local k = c == "+" and "enter" or c == "-" and "back" or c
					b.Activated:Connect(function() ctx._press(k) end)
					keyBtns[k] = b
				end
			end
			for _, h in ipairs(fr:GetChildren()) do if h.Name == "half" then UI.new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Custom, GrowRatio = .5 }, h); UI.new("UISizeConstraint", { MaxSize = Vector2.new(22, 56) }, h) end end
		end
		fit()
	end

	local function status() return (mode == "daily" and ("Daily #" .. (dayNo() + 1)) or mode == "rev" and ("Revision" .. (subj ~= "All" and (" · " .. subj) or "")) or "Unlimited") .. " · " .. L .. "-letter word" end
	local function sub() return (done and "Game over" or ("Guess " .. math.min(#rows + 1, tries()) .. " of " .. tries())) .. " · " .. D().label end
	local function say(k, p)
		if k and set.talk and math.random() < (p or 1) then
			sayL.Text = pick(LINES[k]); subL.Text = status()
			UI.tween(face, .15, { Rotation = -8 }); task.delay(.15, function() UI.tween(face, .2, { Rotation = 5 }); task.wait(.2); UI.tween(face, .15, { Rotation = 0 }) end)
		else sayL.Text = status(); subL.Text = sub() end
	end
	local function score(g, t)
		local n, res, left = #t, {}, {}
		for i = 1, n do if g:sub(i, i) == t:sub(i, i) then res[i] = "g" else res[i] = "x"; local c = t:sub(i, i); left[c] = (left[c] or 0) + 1 end end
		for i = 1, n do local c = g:sub(i, i) if res[i] ~= "g" and (left[c] or 0) > 0 then res[i] = "y"; left[c] -= 1 end end
		return res
	end
	local function STEP() return L > 5 and .24 or .3 end
	local function paintKeys(upTo)
		local rank = { x = 1, y = 2, g = 3 }; keys = {}
		for r = 1, (upTo or #rows) do local g = rows[r]; for i, s in ipairs(score(g, target)) do local c = g:sub(i, i) if rank[s] > (rank[keys[c]] or 0) then keys[c] = s end end end
		for _, h in ipairs(hints) do keys[h.l] = "g" end
		for k, b in pairs(keyBtns) do
			if #k == 1 then local s = keys[k]
				if s then b.BackgroundColor3 = col(s); b.TextColor3 = s == "x" and UI.WHITE or txtCol(s) else b.BackgroundColor3 = C.key; b.TextColor3 = UI.INK end
			end
		end
	end
	local function setTile(t, s)
		t.BackgroundColor3 = col(s); t.TextColor3 = txtCol(s); t.B.Transparency = 1
	end
	local function paintRow(r, instant)
		local g = rows[r]; local sc = score(g, target)
		for i, t in ipairs(tilesRows[r].tiles) do
			t.Text = g:sub(i, i):upper()
			if instant then setTile(t, sc[i])
			else
				task.delay((i - 1) * STEP(), function()
					local s = t.Size
					UI.tween(t, .25, { Size = UDim2.fromOffset(s.X.Offset, 0) }, Enum.EasingStyle.Sine); task.wait(.25)
					setTile(t, sc[i]); UI.tween(t, .25, { Size = s }, Enum.EasingStyle.Sine)
				end)
			end
		end
	end
	local function paintCur()
		if done or #rows >= tries() then return end
		for i, t in ipairs(tilesRows[#rows + 1].tiles) do
			local c = cur:sub(i, i)
			if t.Text ~= c:upper() then
				t.Text = c:upper(); t.B.Color = c ~= "" and UI.MUT or C.tileBorder
				if c ~= "" then local s = t.Size; t.Size = UDim2.fromOffset(s.X.Offset * 1.1, s.Y.Offset * 1.1); UI.tween(t, .12, { Size = s }) end
			end
		end
	end
	local function gkey(m) return "bj_wd_g2_" .. m .. (m == "rev" and ("_" .. subj) or ("_" .. L .. "_" .. diff)) end
	local function save() LS.set(gkey(mode), { target = target, rows = rows, done = done, day = mode == "daily" and dayNo() or nil, clue = clue, hints = hints, L = L, diff = diff }) end
	local function hardCheck(g)
		for _, prev in ipairs(rows) do
			local sc = score(prev, target)
			for i = 1, L do if sc[i] == "g" and g:sub(i, i) ~= prev:sub(i, i) then return ("Letter %d must be %s"):format(i, prev:sub(i, i):upper()) end end
			local need = {}
			for i = 1, L do if sc[i] ~= "x" then local c = prev:sub(i, i) need[c] = (need[c] or 0) + 1 end end
			for l, n in pairs(need) do local _, have = g:gsub(l, l) if have < n then return "Guess must contain " .. l:upper() end end
		end
	end
	local function shake()
		local r = tilesRows[#rows + 1]; if not r then return end
		local f = r.frame; local p = f.Position
		task.spawn(function() for _, dx in ipairs({ -7, 7, -7, 7, 0 }) do f.Position = p + UDim2.fromOffset(dx, 0); task.wait(.08) end f.Position = p end)
	end
	local function updHint()
		local max = D().hints; local left = max - #hints
		hintB.Visible = max > 0
		local dis = done or busy or left <= 0 or #rows >= tries() - 1
		hintB.Active = not dis; hintB.AutoButtonColor = not dis; hintB.TextTransparency = dis and .55 or 0
		hintB.Text = left <= 0 and "No hints left" or max > 1 and ("Hint (" .. left .. ")") or "Hint"
	end
	local showStats
	local function finish(win, silent)
		done = true; save(); updHint()
		if not silent then
			local s = stats[mode]; s.p += 1
			if win then s.w += 1; s.s += 1; s.b = math.max(s.b, s.s); s.d[#rows] += 1 else s.s = 0 end
			LS.set("bj_wd_stats", stats)
			say(win and (#rows == 1 and "win1" or #rows == 2 and "win2" or #rows >= tries() - 1 and "winLate" or "win") or "lose")
			if win then
				for i, t in ipairs(tilesRows[#rows].tiles) do task.delay((i - 1) * .09, function()
					local p = t.Position; UI.tween(t, .15, { Position = p - UDim2.fromOffset(0, 18) }); task.wait(.15); UI.tween(t, .12, { Position = p + UDim2.fromOffset(0, 2) }); task.wait(.12); UI.tween(t, .1, { Position = p - UDim2.fromOffset(0, 5) }); task.wait(.1); UI.tween(t, .1, { Position = p })
				end) end
			else ctx.toast(target:upper(), 3) end
			task.delay(win and 1.5 or 2, function() if root.Parent then showStats() end end)
		else say(nil) end
	end
	function ctx._press(k)
		if done or busy or target == "" then return end
		if k == "enter" then
			if #cur < L then shake(); ctx.toast("Needs " .. L .. " letters") return end
			if not okSet(L)[cur] then shake(); ctx.toast("Not in word list"); say("bad", .6) return end
			if D().rule then local e = hardCheck(cur) if e then shake(); ctx.toast(e) return end end
			table.insert(rows, cur); cur = ""; local r = #rows; busy = true; save()
			paintRow(r, false)
			task.delay(L * STEP() + .26, function()
				if not root.Parent then return end
				busy = false; paintKeys(); local win = rows[r] == target
				if win or #rows == tries() then finish(win) return end
				local sc = score(rows[r], target); local gn, hit = 0, 0
				for _, s in ipairs(sc) do if s == "g" then gn += 1 end if s ~= "x" then hit += 1 end end
				if #rows == tries() - 1 then say("last", .8) elseif gn >= L - 2 then say("lot", .6) elseif hit == 0 then say("none", .45) elseif #rows == 1 then say("g1", .35) elseif hit >= 3 then say("good", .35) else say("mid", .25) end
				updHint()
			end)
			return
		end
		if k == "back" then cur = cur:sub(1, -2); paintCur() return end
		if k:match("^%l$") and #cur < L then cur ..= k; paintCur() end
	end
	local function doHint()
		if done or busy or #hints >= D().hints or not hintB.Active then return end
		local known = {}
		for _, h in ipairs(hints) do known[h.i] = true end
		for _, g in ipairs(rows) do for i, s in ipairs(score(g, target)) do if s == "g" then known[i] = true end end end
		local o = {} for i = 1, L do if not known[i] then o[#o + 1] = i end end
		if #o == 0 then return end
		local i = pick(o); table.insert(hints, { i = i, l = target:sub(i, i) }); save(); paintKeys(); updHint(); say("hint")
		ctx.toast(("Letter %d is %s"):format(i, target:sub(i, i):upper()), 2.6)
	end
	hintB.Activated:Connect(doHint)

	------------------------------------------------------------------ dialogs
	local function exRow(body, word, which, s)
		local f = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38) }, body)
		UI.list(f, Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Left)
		for i = 1, #word do
			local t = UI.label(f, word:sub(i, i):upper(), 19, { FontFace = UI.H, Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 0, BackgroundColor3 = UI.WHITE, LayoutOrder = i })
			UI.corner(t, 6); local st = UI.stroke(t, C.tileBorder, 2)
			if i == which then t.BackgroundColor3 = col(s); t.TextColor3 = txtCol(s); st.Transparency = 1 end
		end
	end
	local function help()
		ctx.dialog("How to play", function(b)
			UI.text(b, "Guess the hidden word. Pick <b>4, 5, 6 or 7 letters</b>; there's one box for each letter. Each guess must be a real word. Press Enter to check it.", 15, { TextColor3 = UI.INK })
			exRow(b, "brain", 1, "g"); UI.text(b, "<b>Green:</b> right letter, right spot.", 15, { TextColor3 = UI.INK })
			exRow(b, "pixel", 2, "y"); UI.text(b, "<b>Yellow:</b> the letter is in the word, but in another spot.", 15, { TextColor3 = UI.INK })
			exRow(b, "verse", 4, "x"); UI.text(b, "<b>Grey:</b> the letter is not in the word.", 15, { TextColor3 = UI.INK })
			UI.text(b, "<b>Daily</b> is the same word for everyone, new at midnight. <b>Unlimited</b> gives a fresh word every game. <b>Revision</b> words come from your courses, with a clue.", 15, { TextColor3 = UI.INK })
			UI.text(b, "<b>Easy:</b> everyday words, 7 tries, 2 hints. <b>Medium:</b> trickier words, 6 tries, 1 hint. <b>Hard:</b> rare words, 6 tries, no hints, and any letters you've found must be used in every later guess.", 15, { TextColor3 = UI.INK })
		end)
	end
	local startGame
	function showStats()
		local s = stats[mode]
		local win = done and rows[#rows] == target
		ctx.dialog(MODES[mode] .. " statistics", function(b, close)
			if done then
				local r = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, b)
				UI.list(r, Enum.FillDirection.Vertical, 4); UI.pad(r, 4)
				UI.label(r, win and ("Got it in " .. #rows) or "Out of guesses", 24, { FontFace = UI.H })
				UI.label(r, target:upper():gsub(".", "%0 "), 26, { FontFace = UI.H, TextColor3 = UI.RED })
				if clue then UI.text(r, clue, 14, { TextColor3 = UI.INK, TextXAlignment = Enum.TextXAlignment.Center }) end
				UI.new("Frame", { BackgroundColor3 = UI.LINE, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 2) }, b)
			end
			local nums = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52) }, b)
			UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalFlex = Enum.UIFlexAlignment.Fill, SortOrder = Enum.SortOrder.LayoutOrder }, nums)
			for i, nl in ipairs({ { s.p, "Played" }, { s.p > 0 and math.floor(s.w / s.p * 100 + .5) or 0, "Win %" }, { s.s, "Streak" }, { s.b, "Best streak" } }) do
				local c = UI.new("Frame", { BackgroundTransparency = 1, LayoutOrder = i, Size = UDim2.new(0, 10, 1, 0) }, nums)
				UI.label(c, tostring(nl[1]), 28, { FontFace = UI.H, Size = UDim2.new(1, 0, 0, 32) })
				UI.label(c, nl[2], 12, { FontFace = UI.T, TextColor3 = UI.MUT, Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 0, 16) })
			end
			UI.h(b, "Guess distribution", 15, { Size = UDim2.new(1, 0, 0, 22) })
			local n = s.d[7] > 0 and 7 or 6; local mx = 1
			for i = 1, n do mx = math.max(mx, s.d[i]) end
			for i = 1, n do
				local r = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22) }, b)
				UI.label(r, tostring(i), 14, { Size = UDim2.fromOffset(12, 22) })
				local me = done and win and #rows == i
				local bar2 = UI.label(r, tostring(s.d[i]) .. " ", 14, { TextColor3 = UI.WHITE, TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 0, BackgroundColor3 = me and col("g") or C.x, Position = UDim2.fromOffset(18, 1), Size = UDim2.new(math.max(.07, s.d[i] / mx), -18, 0, 20) })
				UI.corner(bar2, 4); UI.new("UISizeConstraint", { MinSize = Vector2.new(24, 20) }, bar2)
			end
			local acts = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46) }, b)
			UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalFlex = Enum.UIFlexAlignment.Fill }, acts)
			local label = mode == "daily" and (done and "Play unlimited" or nil) or (done and "Next word" or "New word")
			if label then
				local nb = UI.button(acts, label, { Size = UDim2.new(0, 10, 1, 0) })
				nb.Activated:Connect(function() close(); startGame(mode == "daily" and "free" or mode, true) end)
			else acts:Destroy() end
			if mode == "daily" and done then
				local nx = UI.text(b, "", 14, { TextXAlignment = Enum.TextXAlignment.Center })
				task.spawn(function()
					while nx.Parent do
						local t = os.date("*t"); local left = 86400 - (t.hour * 3600 + t.min * 60 + t.sec)
						nx.Text = ("Next daily word in <b><font color=\"#1d1416\">%02d:%02d:%02d</font></b>"):format(left // 3600, (left % 3600) // 60, left % 60)
						task.wait(1)
					end
				end)
			end
		end)
	end
	local function toggle(b, title, small, on, fn)
		local r = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, b)
		UI.new("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12) }, r)
		local tx = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -60, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, r)
		UI.list(tx, Enum.FillDirection.Vertical, 2, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
		UI.label(tx, title, 16, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 20) })
		UI.text(tx, small, 13)
		local sw = UI.new("TextButton", { Text = "", AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, 0, .5, 0), Size = UDim2.fromOffset(46, 28), AutoButtonColor = false, Selectable = true }, r)
		UI.corner(sw, 14); UI.ring(sw, 14)
		local knob = UI.new("Frame", { Size = UDim2.fromOffset(22, 22), BackgroundColor3 = UI.WHITE }, sw); UI.corner(knob, 11)
		local function draw() sw.BackgroundColor3 = on and C.g or UI.LINE; knob.Position = UDim2.fromOffset(on and 21 or 3, 3) end
		draw()
		sw.Activated:Connect(function() on = not on; draw(); fn(on) end)
		UI.new("Frame", { BackgroundColor3 = UI.LINE, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, 11) }, r)
	end
	local function applySet() LS.set("bj_wd_set", set) end
	local function settings()
		ctx.dialog("Settings", function(b)
			toggle(b, "High-contrast colours", "Orange and blue instead of green and yellow, for colour blindness.", set.cb, function(v) set.cb = v; applySet(); for r = 1, #rows do paintRow(r, true) end paintKeys() end)
			toggle(b, "Big John talks", "His comments after each guess.", set.talk, function(v) set.talk = v; applySet(); say(nil) end)
		end)
	end
	-- added right to left, so on screen they read ?, stats, settings like the website
	ctx.headerButton("", settings, UI.Art.id(UI.Art.UI.gear))
	ctx.headerButton("", function() showStats() end, UI.Art.id(UI.Art.UI.stats))
	ctx.headerButton("?", help)

	------------------------------------------------------------------ options and starting a game
	local buildOpts
	local function buildSubj()
		subjF:ClearAllChildren(); UI.list(subjF, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Left)
		for i, x in ipairs(SUBJ) do
			local on = x == subj
			local b = UI.new("TextButton", { Text = x, FontFace = UI.TB, TextSize = 13, TextColor3 = on and UI.RED or UI.INK, BackgroundColor3 = UI.PANEL, Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, Selectable = true }, subjF)
			UI.corner(b, 16); UI.stroke(b, on and UI.RED or UI.LINE2, 2); UI.ring(b, 16); UI.new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, b)
			b.Activated:Connect(function() if x == subj then return end subj = x; LS.set("bj_wd_subj", subj); buildSubj(); startGame("rev", false) end)
		end
	end
	local function smallSeg(parent, labelText, options, selected, onPick, order)
		local f = UI.new("Frame", { BackgroundColor3 = UI.CARD, Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = order }, parent)
		UI.corner(f, 10); UI.stroke(f, UI.LINE2, 2); UI.pad(f, 2)
		UI.list(f, Enum.FillDirection.Horizontal, 3, Enum.HorizontalAlignment.Left)
		if labelText then UI.label(f, "  " .. labelText .. " ", 11, { FontFace = UI.B, TextColor3 = UI.MUT, Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 0, TextWrapped = false }) end
		for i, o in ipairs(options) do
			local on = o[1] == selected
			local b = UI.new("TextButton", { Text = o[2], FontFace = UI.B, TextSize = 13, TextColor3 = on and UI.BG or UI.INK, BackgroundColor3 = UI.INK, BackgroundTransparency = on and 0 or 1, Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, Selectable = true }, f)
			UI.corner(b, 7); UI.ring(b, 7); UI.new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, b); UI.new("UISizeConstraint", { MinSize = Vector2.new(30, 30) }, b)
			b.Activated:Connect(function() onPick(o[1]) end)
		end
		return f
	end
	function buildOpts()
		opts:ClearAllChildren()
		if mode ~= "rev" then
			smallSeg(opts, "LETTERS", { { 4, "4" }, { 5, "5" }, { 6, "6" }, { 7, "7" } }, set.len, function(n) if n == set.len then return end set.len = n; applySet(); startGame(mode, false) end)
		end
		local d = smallSeg(opts, nil, { { "easy", "Easy" }, { "medium", "Medium" }, { "hard", "Hard" } }, set.diff, function(v) if v == set.diff then return end set.diff = v; applySet(); startGame(mode, false) end)
		d.AnchorPoint = Vector2.new(1, 0); d.Position = UDim2.fromScale(1, 0)
	end
	local startId = 0
	function startGame(m, fresh)
		startId += 1; local id = startId
		mode = m; LS.set("bj_wd_mode", m); setModes(m)
		subjF.Visible = m == "rev"; if m == "rev" then buildSubj() end
		buildOpts()
		diff = set.diff; cur = ""; busy = false; target = ""
		local sv = (not fresh) and LS.get(gkey(m), nil) or nil
		if m == "rev" then
			local svr = (not fresh) and LS.get("bj_wd_g2_rev_" .. subj, nil) or nil
			if svr and svr.target and svr.diff == diff then
				target = svr.target; L = #target; rows = svr.rows or {}; done = not not svr.done; clue = svr.clue; hints = svr.hints or {}
			else
				local p = {} for _, r in ipairs(REV) do if subj == "All" or r[2] == subj then p[#p + 1] = r end end
				local last = (LS.get("bj_wd_g2_rev_" .. subj, {}) or {}).target
				local r repeat r = pick(p) until not (#p > 1 and r[1]:lower() == last)
				target = r[1]:lower(); L = #target; rows = {}; done = false; hints = {}
				clue = ("<b><font color=\"#c8102e\">%s:</font></b> %s <b><font color=\"#c8102e\">(%d letters)</font></b>"):format(r[2], r[3]:gsub("&", "&amp;"):gsub("<", "&lt;"), L)
			end
		else L = set.len end
		loadLen(L)
		if id ~= startId then return end
		if m ~= "rev" then
			if sv and sv.target and #sv.target == L and (m ~= "daily" or sv.day == dayNo()) then
				target = sv.target; rows = sv.rows or {}; done = not not sv.done; clue = nil; hints = sv.hints or {}
			else
				rows = {}; done = false; clue = nil; hints = {}
				if m == "daily" then target = dailyWord()
				else local p = pool(); local last = sv and sv.target; local w repeat w = pick(p) until not (#p > 1 and w == last); target = w end
			end
		end
		clueL.Visible = clue ~= nil; clueL.Text = clue or ""
		build()
		for r = 1, #rows do paintRow(r, true) end
		paintCur(); paintKeys(); save(); updHint()
		if done then say(nil); finish(rows[#rows] == target, true) else say(nil) end
		task.defer(fit)
	end
	for _, b in ipairs(modesF:GetChildren()) do if b:IsA("TextButton") then
		local m = b.Text == "Daily" and "daily" or b.Text == "Unlimited" and "free" or "rev"
		b.Activated:Connect(function() if m ~= mode then startGame(m, false) end end)
	end end

	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		if gp or ctx.gui:FindFirstChild("Dialog") then return end
		if io.KeyCode == Enum.KeyCode.Return or io.KeyCode == Enum.KeyCode.KeypadEnter then ctx._press("enter")
		elseif io.KeyCode == Enum.KeyCode.Backspace or io.KeyCode == Enum.KeyCode.ButtonX then ctx._press("back")
		elseif io.KeyCode == Enum.KeyCode.ButtonY then doHint()
		else local k = io.KeyCode.Name if #k == 1 and k:match("%u") then ctx._press(k:lower()) end end
	end))
	startGame(mode, false)
	task.defer(function() ctx.select(keyBtns.q) end)
	if not LS.get("bj_wd_seen", false) then LS.set("bj_wd_seen", true); help() end
	return function() for _, c in ipairs(conns) do c:Disconnect() end end
end
