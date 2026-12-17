-- Big John Chess: you play white; Big John (his king has his face) plays black at 5 levels.
local VAL = { P = 100, N = 320, B = 330, R = 500, Q = 900, K = 0 }
local GLYPH = { K = "♚", Q = "♛", R = "♜", B = "♝", N = "♞", P = "♟" }
local LEVELS = { { "Noob John", 1, .5 }, { "Casual John", 2, .15 }, { "Club John", 2, 0 }, { "Serious John", 3, .05 }, { "Big Boss John", 3, 0 } }
local TAUNTS = { "Coward.", "Wimp.", "Bold.", "Hmm.", "Really?", "Brave.", "Sure.", "Yikes." }
local ROAST = { "Your move.", "Thinking? Don't.", "I've seen better.", "Interesting." }
local function upper(p) return p ~= "." and p == p:upper() end
local function side(p) if p == "." then return nil end return upper(p) and "w" or "b" end
-- piece-square bonus: knights and pawns like the centre, king likes safety early
local function psq(p, i)
	local f, r = i % 8, i // 8
	local centre = 3.5 - math.max(math.abs(f - 3.5), math.abs(r - 3.5))
	local t = p:upper()
	if t == "N" or t == "B" then return centre * 8 end
	if t == "P" then local adv = upper(p) and (6 - r) or (r - 1) return adv * 6 + centre * 3 end
	if t == "K" then return -centre * 6 end
	return centre * 2
end

local function newBoard()
	local b = {}
	local start = "rnbqkbnrpppppppp................................PPPPPPPPRNBQKBNR"
	for i = 0, 63 do b[i] = start:sub(i + 1, i + 1) end
	return { b = b, turn = "w", castle = { K = true, Q = true, k = true, q = true }, ep = nil }
end
local DIRS = { N = { { -2, -1 }, { -2, 1 }, { -1, -2 }, { -1, 2 }, { 1, -2 }, { 1, 2 }, { 2, -1 }, { 2, 1 } }, K = { { -1, -1 }, { -1, 0 }, { -1, 1 }, { 0, -1 }, { 0, 1 }, { 1, -1 }, { 1, 0 }, { 1, 1 } }, B = { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } }, R = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } } }
local function attacked(st, sq, by)
	local b = st.b; local r0, f0 = sq // 8, sq % 8
	for _, d in ipairs(DIRS.N) do local r, f = r0 + d[1], f0 + d[2] if r >= 0 and r < 8 and f >= 0 and f < 8 then local p = b[r * 8 + f] if p ~= "." and side(p) == by and p:upper() == "N" then return true end end end
	for _, d in ipairs(DIRS.K) do local r, f = r0 + d[1], f0 + d[2] if r >= 0 and r < 8 and f >= 0 and f < 8 then local p = b[r * 8 + f] if p ~= "." and side(p) == by and p:upper() == "K" then return true end end end
	for kind, dirs in pairs({ B = DIRS.B, R = DIRS.R }) do for _, d in ipairs(dirs) do
		local r, f = r0 + d[1], f0 + d[2]
		while r >= 0 and r < 8 and f >= 0 and f < 8 do local p = b[r * 8 + f]
			if p ~= "." then if side(p) == by and (p:upper() == kind or p:upper() == "Q") then return true end break end
			r += d[1]; f += d[2] end
	end end
	local pr = by == "w" and 1 or -1
	for _, df in ipairs({ -1, 1 }) do local r, f = r0 + pr, f0 + df if r >= 0 and r < 8 and f >= 0 and f < 8 then local p = b[r * 8 + f] if p == (by == "w" and "P" or "p") then return true end end end
	return false
end
local function kingSq(st, s) local k = s == "w" and "K" or "k" for i = 0, 63 do if st.b[i] == k then return i end end end
local function pseudo(st)
	local b, s, out = st.b, st.turn, {}
	local function add(a, z, promo) out[#out + 1] = { a, z, promo } end
	for i = 0, 63 do local p = b[i]
		if p ~= "." and side(p) == s then
			local t, r0, f0 = p:upper(), i // 8, i % 8
			if t == "P" then
				local dir = s == "w" and -1 or 1; local r = r0 + dir; local last = s == "w" and 0 or 7
				if r >= 0 and r < 8 and b[r * 8 + f0] == "." then add(i, r * 8 + f0, r == last and "Q" or nil)
					local home = s == "w" and 6 or 1
					if r0 == home and b[(r0 + 2 * dir) * 8 + f0] == "." then add(i, (r0 + 2 * dir) * 8 + f0) end end
				for _, df in ipairs({ -1, 1 }) do local f = f0 + df
					if f >= 0 and f < 8 and r >= 0 and r < 8 then local z = r * 8 + f; local q = b[z]
						if (q ~= "." and side(q) ~= s) or st.ep == z then add(i, z, r == last and "Q" or nil) end end end
			elseif t == "N" or t == "K" then
				for _, d in ipairs(DIRS[t]) do local r, f = r0 + d[1], f0 + d[2] if r >= 0 and r < 8 and f >= 0 and f < 8 then local q = b[r * 8 + f] if q == "." or side(q) ~= s then add(i, r * 8 + f) end end end
				if t == "K" then
					local opp = s == "w" and "b" or "w"; local kr = s == "w" and 7 or 0
					if i == kr * 8 + 4 and not attacked(st, i, opp) then
						local K, Q = s == "w" and "K" or "k", s == "w" and "Q" or "q"
						if st.castle[K] and b[kr * 8 + 5] == "." and b[kr * 8 + 6] == "." and not attacked(st, kr * 8 + 5, opp) then add(i, kr * 8 + 6) end
						if st.castle[Q] and b[kr * 8 + 3] == "." and b[kr * 8 + 2] == "." and b[kr * 8 + 1] == "." and not attacked(st, kr * 8 + 3, opp) then add(i, kr * 8 + 2) end
					end
				end
			else
				local dirs = t == "B" and DIRS.B or t == "R" and DIRS.R or DIRS.K
				for _, d in ipairs(dirs) do local r, f = r0 + d[1], f0 + d[2]
					while r >= 0 and r < 8 and f >= 0 and f < 8 do local q = b[r * 8 + f]
						if q == "." then add(i, r * 8 + f) else if side(q) ~= s then add(i, r * 8 + f) end break end
						r += d[1]; f += d[2] end
				end
			end
		end
	end
	return out
end
local function make(st, m)
	local b = st.b; local a, z, promo = m[1], m[2], m[3]
	local undo = { a = a, z = z, pa = b[a], pz = b[z], ep = st.ep, castle = table.clone(st.castle), turn = st.turn }
	local p = b[a]; b[z] = promo and (upper(p) and promo or promo:lower()) or p; b[a] = "."
	if p:upper() == "P" and z == st.ep then local cap = z + (upper(p) and 8 or -8); undo.epSq = cap; undo.epP = b[cap]; b[cap] = "." end
	if p:upper() == "K" and math.abs(z - a) == 2 then local rf, rt = z > a and a + 3 or a - 4, z > a and a + 1 or a - 1; b[rt] = b[rf]; b[rf] = "."; undo.rook = { rf, rt } end
	st.ep = (p:upper() == "P" and math.abs(z - a) == 16) and (a + z) // 2 or nil
	if p == "K" then st.castle.K, st.castle.Q = false, false elseif p == "k" then st.castle.k, st.castle.q = false, false end
	for sq, k in pairs({ [63] = "K", [56] = "Q", [7] = "k", [0] = "q" }) do if a == sq or z == sq then st.castle[k] = false end end
	st.turn = st.turn == "w" and "b" or "w"
	return undo
end
local function unmake(st, u)
	local b = st.b; b[u.a] = u.pa; b[u.z] = u.pz
	if u.epSq then b[u.epSq] = u.epP end
	if u.rook then b[u.rook[1]] = b[u.rook[2]]; b[u.rook[2]] = "." end
	st.ep, st.castle, st.turn = u.ep, u.castle, u.turn
end
local function legal(st)
	local out = {}; local me = st.turn; local opp = me == "w" and "b" or "w"
	for _, m in ipairs(pseudo(st)) do local u = make(st, m); if not attacked(st, kingSq(st, me), opp) then out[#out + 1] = m end unmake(st, u) end
	return out
end
local function eval(st)
	local s = 0
	for i = 0, 63 do local p = st.b[i] if p ~= "." then local v = VAL[p:upper()] + psq(p, i) if upper(p) then s += v else s -= v end end end
	return st.turn == "w" and s or -s
end
local nodes = 0
local function search(st, depth, a, z)
	nodes += 1; if nodes % 400 == 0 then task.wait() end
	local moves = legal(st)
	if #moves == 0 then if attacked(st, kingSq(st, st.turn), st.turn == "w" and "b" or "w") then return -100000 - depth end return 0 end
	if depth == 0 then return eval(st) end
	table.sort(moves, function(m1, m2) local c1, c2 = st.b[m1[2]], st.b[m2[2]] return (c1 ~= "." and VAL[c1:upper()] or 0) > (c2 ~= "." and VAL[c2:upper()] or 0) end)
	for _, m in ipairs(moves) do
		local u = make(st, m); local v = -search(st, depth - 1, -z, -a); unmake(st, u)
		if v > a then a = v end
		if a >= z then break end
	end
	return a
end

return function(root, ctx)
	local UI = ctx.UI
	local st, sel, over, busy, lvl, targets = newBoard(), nil, false, false, 2, {}
	local top = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(150, 56), Size = UDim2.new(1, -300, 0, 46) }, root)
	UI.list(top, Enum.FillDirection.Horizontal, 8)
	UI.label(top, "BIG JOHN CHESS", 28, { Size = UDim2.fromOffset(250, 40) })
	local lvlBtn = UI.button(top, LEVELS[lvl][1], { Size = UDim2.fromOffset(160, 40), TextSize = 16, BackgroundColor3 = Color3.fromRGB(60, 30, 70) })
	local newBtn = UI.button(top, "New game", { Size = UDim2.fromOffset(130, 40), TextSize = 16, BackgroundColor3 = UI.GREEN })
	local talkRow = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 106), Size = UDim2.fromOffset(560, 40), BackgroundTransparency = 1 }, root)
	UI.list(talkRow, Enum.FillDirection.Horizontal, 8); UI.head(talkRow, UI.RED, 36)
	local talk = UI.label(talkRow, "", 18, { Size = UDim2.fromOffset(500, 36), Font = UI.BODY, BackgroundColor3 = UI.WHITE, BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(30, 30, 30), TextXAlignment = Enum.TextXAlignment.Left }); UI.corner(talk, 12); UI.pad(talk, 6)
	local function say(t) talk.Text = t end
	local CS = math.floor(math.min((root.AbsoluteSize.Y - 170) / 8, (root.AbsoluteSize.X - 40) / 8))
	local boardF = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 155), Size = UDim2.fromOffset(CS * 8, CS * 8), BackgroundTransparency = 1 }, root)
	UI.stroke(boardF, Color3.fromRGB(80, 50, 30), 4)
	local sq = {}
	for i = 0, 63 do
		local r, f = i // 8, i % 8
		local light = (r + f) % 2 == 0
		local b = UI.new("TextButton", { Text = "", Font = Enum.Font.Arial, TextScaled = true, Position = UDim2.fromOffset(f * CS, r * CS), Size = UDim2.fromOffset(CS, CS), BackgroundColor3 = light and Color3.fromRGB(240, 217, 181) or Color3.fromRGB(181, 136, 99), BorderSizePixel = 0, AutoButtonColor = false, Selectable = true }, boardF)
		local ring = UI.new("Frame", { BackgroundTransparency = .5, BackgroundColor3 = UI.YELLOW, Size = UDim2.fromScale(1, 1) }); b.SelectionImageObject = ring
		b:SetAttribute("base", (light and Color3.fromRGB(240, 217, 181) or Color3.fromRGB(181, 136, 99)):ToHex())
		local head = UI.head(b, UI.RED, CS * .8); head.AnchorPoint = Vector2.new(.5, .5); head.Position = UDim2.fromScale(.5, .5); head.Visible = false
		sq[i] = { b = b, head = head }
	end
	local function draw(last)
		for i = 0, 63 do
			local p, s = st.b[i], sq[i]
			s.b.BackgroundColor3 = Color3.fromHex(s.b:GetAttribute("base"))
			if last and (i == last[1] or i == last[2]) then s.b.BackgroundColor3 = s.b.BackgroundColor3:Lerp(UI.YELLOW, .45) end
			if sel == i then s.b.BackgroundColor3 = Color3.fromRGB(120, 200, 120) elseif targets[i] then s.b.BackgroundColor3 = s.b.BackgroundColor3:Lerp(Color3.fromRGB(80, 160, 255), .5) end
			s.head.Visible = p == "k"
			s.b.Text = (p ~= "." and p ~= "k") and GLYPH[p:upper()] or ""
			s.b.TextColor3 = upper(p) and Color3.new(1, 1, 1) or Color3.fromRGB(20, 20, 20)
			s.b.TextStrokeTransparency = upper(p) and 0 or 1
		end
	end
	local function checkEnd()
		local moves = legal(st)
		if #moves == 0 then over = true
			if attacked(st, kingSq(st, st.turn), st.turn == "w" and "b" or "w") then say(st.turn == "w" and "Checkmate. Big John wins. Obviously." or "Checkmate?! You beat Big John. Rematch.")
			else say("Stalemate. Boring.") end
			ctx.select(newBtn) return true end
		if attacked(st, kingSq(st, st.turn), st.turn == "w" and "b" or "w") then say(st.turn == "w" and "Check." or "Check? Fine.") end
		return false
	end
	local function bjMove()
		busy = true; say(ROAST[math.random(#ROAST)]); task.wait(.3)
		local moves = legal(st); local best, bestM = -math.huge, moves[1]
		local depth, blunder = LEVELS[lvl][2], LEVELS[lvl][3]
		if math.random() < blunder then bestM = moves[math.random(#moves)]
		else
			nodes = 0
			for _, m in ipairs(moves) do local u = make(st, m); local v = -search(st, depth - 1, -math.huge, -best) + math.random() * (lvl >= 4 and 1 or 8); unmake(st, u); if v > best then best, bestM = v, m end end
		end
		local u = make(st, bestM); if u.pz ~= "." and math.random() < .5 then say(TAUNTS[math.random(#TAUNTS)]) end
		draw({ bestM[1], bestM[2] }); busy = false
		if not checkEnd() then ctx.select(sq[52].b) end
	end
	for i = 0, 63 do sq[i].b.Activated:Connect(function()
		if over or busy or st.turn ~= "w" then return end
		local p = st.b[i]
		if targets[i] and sel then
			local m = targets[i]; local u = make(st, m); sel, targets = nil, {}
			if u.pz ~= "." and math.random() < .4 then say(({ "Rude.", "I needed that.", "Lucky." })[math.random(3)]) end
			draw({ m[1], m[2] })
			if not checkEnd() then task.spawn(bjMove) end
			return
		end
		sel, targets = nil, {}
		if p ~= "." and upper(p) then sel = i; for _, m in ipairs(legal(st)) do if m[1] == i then targets[m[2]] = m end end end
		draw()
	end) end
	local function newGame() st, sel, over, busy, targets = newBoard(), nil, false, false, {}; draw(); say(("You're white. %s is ready."):format(LEVELS[lvl][1])); ctx.select(sq[52].b) end
	lvlBtn.Activated:Connect(function() lvl = lvl % #LEVELS + 1; lvlBtn.Text = LEVELS[lvl][1]; newGame() end)
	newBtn.Activated:Connect(newGame)
	newGame()
	return function() over = true end
end
