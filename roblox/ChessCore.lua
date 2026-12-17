-- Chess rules (like chess.js) and Big John's chess brain (alpha-beta search). The website uses Stockfish, which
-- can't run in Roblox, so this is Big John's own engine.
local C = {}
local EMPTY, OFF = 0, 99
local P, N, B, R, Q, K = 1, 2, 3, 4, 5, 6
local LETTER = { [P] = "p", [N] = "n", [B] = "b", [R] = "r", [Q] = "q", [K] = "k" }
local FROM_LETTER = { p = P, n = N, b = B, r = R, q = Q, k = K }
local VAL = { [P] = 100, [N] = 320, [B] = 330, [R] = 500, [Q] = 900, [K] = 0 }
C.VAL = { p = 1, n = 3, b = 3, r = 5, q = 9, k = 0 }
local KN = { -21, -19, -12, -8, 8, 12, 19, 21 }
local KG = { -11, -10, -9, -1, 1, 9, 10, 11 }
local DIAG = { -11, -9, 9, 11 }
local ORTH = { -10, -1, 1, 10 }
local function idx(file, rank) return 21 + file + rank * 10 end -- file/rank 0..7, rank 0 is rank 1
local function fileOf(i) return (i - 21) % 10 end
local function rankOf(i) return (i - 21) // 10 end
local function sqName(i) return string.char(97 + fileOf(i)) .. tostring(rankOf(i) + 1) end
local function sqIndex(s) return idx(s:byte(1) - 97, tonumber(s:sub(2, 2)) - 1) end
C.sqName, C.sqIndex = sqName, sqIndex

-- piece-square tables (from white's view, a8 first like most tables); mirrored for black
local PST = {
	[P] = { 0, 0, 0, 0, 0, 0, 0, 0, 50, 50, 50, 50, 50, 50, 50, 50, 10, 10, 20, 30, 30, 20, 10, 10, 5, 5, 10, 25, 25, 10, 5, 5, 0, 0, 0, 20, 20, 0, 0, 0, 5, -5, -10, 0, 0, -10, -5, 5, 5, 10, 10, -20, -20, 10, 10, 5, 0, 0, 0, 0, 0, 0, 0, 0 },
	[N] = { -50, -40, -30, -30, -30, -30, -40, -50, -40, -20, 0, 0, 0, 0, -20, -40, -30, 0, 10, 15, 15, 10, 0, -30, -30, 5, 15, 20, 20, 15, 5, -30, -30, 0, 15, 20, 20, 15, 0, -30, -30, 5, 10, 15, 15, 10, 5, -30, -40, -20, 0, 5, 5, 0, -20, -40, -50, -40, -30, -30, -30, -30, -40, -50 },
	[B] = { -20, -10, -10, -10, -10, -10, -10, -20, -10, 0, 0, 0, 0, 0, 0, -10, -10, 0, 5, 10, 10, 5, 0, -10, -10, 5, 5, 10, 10, 5, 5, -10, -10, 0, 10, 10, 10, 10, 0, -10, -10, 10, 10, 10, 10, 10, 10, -10, -10, 5, 0, 0, 0, 0, 5, -10, -20, -10, -10, -10, -10, -10, -10, -20 },
	[R] = { 0, 0, 0, 0, 0, 0, 0, 0, 5, 10, 10, 10, 10, 10, 10, 5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, 0, 0, 0, 5, 5, 0, 0, 0 },
	[Q] = { -20, -10, -10, -5, -5, -10, -10, -20, -10, 0, 0, 0, 0, 0, 0, -10, -10, 0, 5, 5, 5, 5, 0, -10, -5, 0, 5, 5, 5, 5, 0, -5, 0, 0, 5, 5, 5, 5, 0, -5, -10, 5, 5, 5, 5, 5, 0, -10, -10, 0, 5, 0, 0, 0, 0, -10, -20, -10, -10, -5, -5, -10, -10, -20 },
	[K] = { -30, -40, -40, -50, -50, -40, -40, -30, -30, -40, -40, -50, -50, -40, -40, -30, -30, -40, -40, -50, -50, -40, -40, -30, -30, -40, -40, -50, -50, -40, -40, -30, -20, -30, -30, -40, -40, -30, -30, -20, -10, -20, -20, -20, -20, -20, -20, -10, 20, 20, 0, 0, 0, 0, 20, 20, 20, 30, 10, 0, 0, 10, 30, 20 },
}
local KEND = { -50, -40, -30, -20, -20, -30, -40, -50, -30, -20, -10, 0, 0, -10, -20, -30, -30, -10, 20, 30, 30, 20, -10, -30, -30, -10, 30, 40, 40, 30, -10, -30, -30, -10, 30, 40, 40, 30, -10, -30, -30, -10, 20, 30, 30, 20, -10, -30, -30, -30, 0, 0, 0, 0, -30, -30, -50, -30, -30, -30, -30, -30, -30, -50 }
local function pstIndex(i, white) local f, r = fileOf(i), rankOf(i) if white then return (7 - r) * 8 + f + 1 end return r * 8 + f + 1 end

-- zobrist keys for spotting repeated positions
local rng = Random.new(20260101)
local ZP = {}
for pc = -6, 6 do ZP[pc] = {} for i = 21, 98 do ZP[pc][i] = rng:NextInteger(0, 2 ^ 30) end end
local ZSIDE = rng:NextInteger(0, 2 ^ 30)
local ZCAS = {} for i = 0, 15 do ZCAS[i] = rng:NextInteger(0, 2 ^ 30) end
local ZEP = {} for i = 0, 120 do ZEP[i] = rng:NextInteger(0, 2 ^ 30) end
local bx = bit32.bxor

local Game = {}
Game.__index = Game

function C.new(fen)
	local g = setmetatable({}, Game)
	g:load(fen or "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1")
	return g
end
function Game:load(fen)
	local b = {}
	for i = 0, 119 do b[i] = OFF end
	for r = 0, 7 do for f = 0, 7 do b[idx(f, r)] = EMPTY end end
	local parts = string.split(fen, " ")
	local r, f = 7, 0
	for ch in parts[1]:gmatch(".") do
		if ch == "/" then r -= 1; f = 0
		elseif ch:match("%d") then f += tonumber(ch)
		else
			local t = FROM_LETTER[ch:lower()]; local v = ch == ch:upper() and t or -t
			b[idx(f, r)] = v
			if t == K then if v > 0 then self.wk = idx(f, r) else self.bk = idx(f, r) end end
			f += 1
		end
	end
	self.b = b
	self.side = parts[2] == "b" and -1 or 1
	local c = 0
	local cs = parts[3] or "-"
	if cs:find("K") then c += 1 end if cs:find("Q") then c += 2 end if cs:find("k") then c += 4 end if cs:find("q") then c += 8 end
	self.castle = c
	self.ep = (parts[4] and parts[4] ~= "-") and sqIndex(parts[4]) or 0
	self.half = tonumber(parts[5] or "0") or 0
	self.full = tonumber(parts[6] or "1") or 1
	self.hist = {}      -- undo records
	self.moveList = {}  -- verbose moves played (for history/SAN)
	self.hash = self:computeHash()
	self.reps = { [self.hash] = 1 }
	self.startFen = fen
end
function Game:computeHash()
	local h = 0
	for i = 21, 98 do local v = self.b[i] if v ~= OFF and v ~= EMPTY then h = bx(h, ZP[v][i]) end end
	if self.side == -1 then h = bx(h, ZSIDE) end
	h = bx(h, ZCAS[self.castle]); h = bx(h, ZEP[self.ep])
	return h
end
function Game:fen()
	local rows = {}
	for r = 7, 0, -1 do
		local s, e = "", 0
		for f = 0, 7 do
			local v = self.b[idx(f, r)]
			if v == EMPTY then e += 1 else
				if e > 0 then s ..= e; e = 0 end
				local l = LETTER[math.abs(v)]; s ..= v > 0 and l:upper() or l
			end
		end
		if e > 0 then s ..= e end
		table.insert(rows, s)
	end
	local cs = ""
	if bit32.band(self.castle, 1) > 0 then cs ..= "K" end if bit32.band(self.castle, 2) > 0 then cs ..= "Q" end
	if bit32.band(self.castle, 4) > 0 then cs ..= "k" end if bit32.band(self.castle, 8) > 0 then cs ..= "q" end
	return table.concat(rows, "/") .. " " .. (self.side == 1 and "w" or "b") .. " " .. (cs == "" and "-" or cs) .. " " .. (self.ep ~= 0 and sqName(self.ep) or "-") .. " " .. self.half .. " " .. self.full
end
function Game:turn() return self.side == 1 and "w" or "b" end

-- is square i attacked by side s (1 white, -1 black)?
function Game:attacked(i, s)
	local b = self.b
	local pawn = s * P
	if s == 1 then if b[i - 9] == pawn or b[i - 11] == pawn then return true end
	else if b[i + 9] == pawn or b[i + 11] == pawn then return true end end
	for _, d in ipairs(KN) do if b[i + d] == s * N then return true end end
	for _, d in ipairs(KG) do if b[i + d] == s * K then return true end end
	for _, d in ipairs(DIAG) do
		local j = i + d
		while b[j] == EMPTY do j += d end
		local v = b[j]; if v == s * B or v == s * Q then return true end
	end
	for _, d in ipairs(ORTH) do
		local j = i + d
		while b[j] == EMPTY do j += d end
		local v = b[j]; if v == s * R or v == s * Q then return true end
	end
	return false
end
function Game:inCheck(s) s = s or self.side; return self:attacked(s == 1 and self.wk or self.bk, -s) end

-- pseudo-legal moves into list: each move is {f, t, pc, cap, promo, flag} where flag: "n" normal, "c" capture, "e" en passant, "k"/"q" castle, "b" double pawn push
local function add(list, f, t, pc, cap, promo, flag) list[#list + 1] = { f = f, t = t, pc = pc, cap = cap, promo = promo, flag = flag } end
function Game:pseudo(capsOnly)
	local b, s, list = self.b, self.side, {}
	for i = 21, 98 do
		local v = b[i]
		if v ~= OFF and v ~= EMPTY and (v > 0) == (s > 0) then
			local t = math.abs(v)
			if t == P then
				local fwd = s * 10
				local lastRank = s == 1 and 7 or 0
				local startRank = s == 1 and 1 or 6
				local one = i + fwd
				if not capsOnly and b[one] == EMPTY then
					if rankOf(one) == lastRank then for _, pr in ipairs({ Q, R, B, N }) do add(list, i, one, v, 0, pr, "n") end
					else
						add(list, i, one, v, 0, nil, "n")
						if rankOf(i) == startRank and b[one + fwd] == EMPTY then add(list, i, one + fwd, v, 0, nil, "b") end
					end
				end
				for _, d in ipairs({ fwd - 1, fwd + 1 }) do
					local j = i + d; local w = b[j]
					if w ~= OFF and w ~= EMPTY and (w > 0) ~= (s > 0) then
						if rankOf(j) == lastRank then for _, pr in ipairs({ Q, R, B, N }) do add(list, i, j, v, w, pr, "c") end
						else add(list, i, j, v, w, nil, "c") end
					elseif j == self.ep and self.ep ~= 0 then add(list, i, j, v, -s * P, nil, "e") end
				end
			elseif t == N or t == K then
				for _, d in ipairs(t == N and KN or KG) do
					local j = i + d; local w = b[j]
					if w == EMPTY then if not capsOnly then add(list, i, j, v, 0, nil, "n") end
					elseif w ~= OFF and (w > 0) ~= (s > 0) then add(list, i, j, v, w, nil, "c") end
				end
				if t == K and not capsOnly then
					local home = s == 1 and idx(4, 0) or idx(4, 7)
					if i == home and not self:attacked(i, -s) then
						local kb, qb = s == 1 and 1 or 4, s == 1 and 2 or 8
						if bit32.band(self.castle, kb) > 0 and b[i + 1] == EMPTY and b[i + 2] == EMPTY and b[i + 3] == s * R and not self:attacked(i + 1, -s) and not self:attacked(i + 2, -s) then add(list, i, i + 2, v, 0, nil, "k") end
						if bit32.band(self.castle, qb) > 0 and b[i - 1] == EMPTY and b[i - 2] == EMPTY and b[i - 3] == EMPTY and b[i - 4] == s * R and not self:attacked(i - 1, -s) and not self:attacked(i - 2, -s) then add(list, i, i - 2, v, 0, nil, "q") end
					end
				end
			else
				local dirs = t == B and DIAG or t == R and ORTH or KG
				for _, d in ipairs(dirs) do
					local j = i + d
					while true do
						local w = b[j]
						if w == EMPTY then if not capsOnly then add(list, i, j, v, 0, nil, "n") end
						elseif w == OFF then break
						else if (w > 0) ~= (s > 0) then add(list, i, j, v, w, nil, "c") end break end
						j += d
					end
				end
			end
		end
	end
	return list
end
local CASTLE_MASK = {}
for i = 0, 119 do CASTLE_MASK[i] = 15 end
CASTLE_MASK[idx(4, 0)] = 15 - 3; CASTLE_MASK[idx(7, 0)] = 15 - 1; CASTLE_MASK[idx(0, 0)] = 15 - 2
CASTLE_MASK[idx(4, 7)] = 15 - 12; CASTLE_MASK[idx(7, 7)] = 15 - 4; CASTLE_MASK[idx(0, 7)] = 15 - 8
function Game:make(m)
	local b, s = self.b, self.side
	local u = { m = m, castle = self.castle, ep = self.ep, half = self.half, hash = self.hash, wk = self.wk, bk = self.bk }
	self.hist[#self.hist + 1] = u
	local h = self.hash
	h = bx(h, ZCAS[self.castle]); h = bx(h, ZEP[self.ep])
	b[m.f] = EMPTY; h = bx(h, ZP[m.pc][m.f])
	if m.flag == "e" then local cs = m.t - s * 10; b[cs] = EMPTY; h = bx(h, ZP[-s * P][cs])
	elseif m.cap ~= 0 then h = bx(h, ZP[m.cap][m.t]) end
	local placed = m.promo and s * m.promo or m.pc
	b[m.t] = placed; h = bx(h, ZP[placed][m.t])
	if m.flag == "k" then b[m.t + 1] = EMPTY; b[m.t - 1] = s * R; h = bx(h, ZP[s * R][m.t + 1]); h = bx(h, ZP[s * R][m.t - 1])
	elseif m.flag == "q" then b[m.t - 2] = EMPTY; b[m.t + 1] = s * R; h = bx(h, ZP[s * R][m.t - 2]); h = bx(h, ZP[s * R][m.t + 1]) end
	if math.abs(m.pc) == K then if s == 1 then self.wk = m.t else self.bk = m.t end end
	self.castle = bit32.band(self.castle, CASTLE_MASK[m.f], CASTLE_MASK[m.t])
	self.ep = m.flag == "b" and (m.f + s * 10) or 0
	self.half = (math.abs(m.pc) == P or m.cap ~= 0) and 0 or self.half + 1
	if s == -1 then self.full += 1 end
	self.side = -s
	h = bx(h, ZSIDE); h = bx(h, ZCAS[self.castle]); h = bx(h, ZEP[self.ep])
	self.hash = h
end
function Game:unmake()
	local u = table.remove(self.hist); if not u then return end
	local m = u.m; local b = self.b
	self.side = -self.side; local s = self.side
	b[m.f] = m.pc
	if m.flag == "e" then b[m.t] = EMPTY; b[m.t - s * 10] = -s * P
	else b[m.t] = m.cap end
	if m.flag == "k" then b[m.t - 1] = EMPTY; b[m.t + 1] = s * R
	elseif m.flag == "q" then b[m.t + 1] = EMPTY; b[m.t - 2] = s * R end
	self.castle, self.ep, self.half, self.hash, self.wk, self.bk = u.castle, u.ep, u.half, u.hash, u.wk, u.bk
	if s == -1 then self.full -= 1 end
end
function Game:legal()
	local out = {}
	for _, m in ipairs(self:pseudo(false)) do
		self:make(m)
		if not self:inCheck(-self.side) then out[#out + 1] = m end
		self:unmake()
	end
	return out
end

-- SAN for a legal move (call before making it)
function Game:san(m, legal)
	local t = math.abs(m.pc)
	local s
	if m.flag == "k" then s = "O-O" elseif m.flag == "q" then s = "O-O-O"
	else
		if t == P then
			s = (m.cap ~= 0) and (sqName(m.f):sub(1, 1) .. "x" .. sqName(m.t)) or sqName(m.t)
			if m.promo then s ..= "=" .. LETTER[m.promo]:upper() end
		else
			s = LETTER[t]:upper()
			local sameFile, sameRank, amb = false, false, false
			for _, o in ipairs(legal or self:legal()) do
				if o ~= m and o.pc == m.pc and o.t == m.t and o.f ~= m.f then
					amb = true
					if fileOf(o.f) == fileOf(m.f) then sameFile = true end
					if rankOf(o.f) == rankOf(m.f) then sameRank = true end
				end
			end
			if amb then
				if not sameFile then s ..= sqName(m.f):sub(1, 1) elseif not sameRank then s ..= sqName(m.f):sub(2, 2) else s ..= sqName(m.f) end
			end
			if m.cap ~= 0 then s ..= "x" end
			s ..= sqName(m.t)
		end
	end
	self:make(m)
	if self:inCheck() then s ..= (#self:legal() == 0) and "#" or "+" end
	self:unmake()
	return s
end
-- chess.js-style verbose move
function Game:verbose(m, legal)
	local flags = m.flag == "c" and "c" or m.flag == "e" and "e" or m.flag == "k" and "k" or m.flag == "q" and "q" or m.flag == "b" and "b" or "n"
	if m.promo then flags ..= "p" end
	return { from = sqName(m.f), to = sqName(m.t), piece = LETTER[math.abs(m.pc)], color = m.pc > 0 and "w" or "b", captured = m.cap ~= 0 and LETTER[math.abs(m.cap)] or nil,
		promotion = m.promo and LETTER[m.promo] or nil, flags = flags, san = self:san(m, legal), raw = m }
end
function Game:moves()
	local legal = self:legal(); local out = {}
	for i, m in ipairs(legal) do out[i] = self:verbose(m, legal) end
	return out
end
-- play a move given {from,to,promotion} or a SAN string; returns verbose move or nil
function Game:move(spec)
	local legal = self:legal()
	for _, m in ipairs(legal) do
		local ok
		if type(spec) == "string" then ok = self:san(m, legal):gsub("[+#]", "") == spec:gsub("[+#!?]", "")
		else ok = sqName(m.f) == spec.from and sqName(m.t) == spec.to and ((not m.promo and true) or LETTER[m.promo] == (spec.promotion or "q")) end
		if ok then
			local v = self:verbose(m, legal)
			self:make(m); self.moveList[#self.moveList + 1] = v
			self.reps[self.hash] = (self.reps[self.hash] or 0) + 1
			return v
		end
	end
end
function Game:undo()
	local v = table.remove(self.moveList); if not v then return nil end
	self.reps[self.hash] = (self.reps[self.hash] or 1) - 1
	self:unmake()
	return v
end
function Game:history(verbose) local out = {} for i, v in ipairs(self.moveList) do out[i] = verbose and v or v.san end return out end
function Game:get(name) local v = self.b[sqIndex(name)] if v == EMPTY or v == OFF then return nil end return { type = LETTER[math.abs(v)], color = v > 0 and "w" or "b" } end
function Game:board()
	local rows = {}
	for r = 7, 0, -1 do local row = {} for f = 0, 7 do local v = self.b[idx(f, r)] row[f + 1] = v ~= EMPTY and { type = LETTER[math.abs(v)], color = v > 0 and "w" or "b", square = sqName(idx(f, r)) } or false end rows[#rows + 1] = row end
	return rows
end
-- squares of the pieces of this colour that could capture on that square (it holds an enemy piece)
function Game:attackers(name, color)
	local s = color == "w" and 1 or -1; local out = {}
	local saveSide, saveEp = self.side, self.ep
	self.side = s; self.ep = 0
	local l = self:pseudo(true)
	self.side = saveSide; self.ep = saveEp
	for _, m in ipairs(l) do if sqName(m.t) == name then out[#out + 1] = sqName(m.f) end end
	return out
end
function Game:isCheckmate() return self:inCheck() and #self:legal() == 0 end
function Game:isStalemate() return not self:inCheck() and #self:legal() == 0 end
function Game:isThreefold() return (self.reps[self.hash] or 0) >= 3 end
function Game:isInsufficient()
	local n, minors, bishopsCol = 0, 0, {}
	for i = 21, 98 do local v = self.b[i] if v ~= OFF and v ~= EMPTY then local t = math.abs(v)
		if t == P or t == R or t == Q then return false end
		if t == N or t == B then minors += 1; if t == B then bishopsCol[(fileOf(i) + rankOf(i)) % 2] = true end end
	end end
	return minors <= 1
end
function Game:isFifty() return self.half >= 100 end
function Game:isDraw() return self:isStalemate() or self:isThreefold() or self:isInsufficient() or self:isFifty() end
function Game:isGameOver() return #self:legal() == 0 or self:isThreefold() or self:isInsufficient() or self:isFifty() end
function Game:clone() local g = C.new(self.startFen) for _, v in ipairs(self.moveList) do g:move({ from = v.from, to = v.to, promotion = v.promotion }) end return g end

------------------------------------------------------------------ the engine
local function evaluate(g)
	local b = g.b
	local score, mat = 0, 0
	for i = 21, 98 do local v = b[i] if v ~= OFF and v ~= EMPTY and math.abs(v) ~= K and math.abs(v) ~= P then mat += VAL[math.abs(v)] end end
	local endgame = mat <= 2600
	for i = 21, 98 do
		local v = b[i]
		if v ~= OFF and v ~= EMPTY then
			local t = math.abs(v); local white = v > 0
			local ps = (t == K and endgame) and KEND[pstIndex(i, white)] or PST[t][pstIndex(i, white)]
			local val = VAL[t] + ps
			if white then score += val else score -= val end
		end
	end
	return score * g.side
end
C.evaluate = evaluate
local MVV = { [0] = 0, [P] = 1, [N] = 3, [B] = 3, [R] = 5, [Q] = 9, [K] = 0 }
local function order(list, best)
	for _, m in ipairs(list) do
		local sc = 0
		if m.cap ~= 0 then sc = 1000 + MVV[math.abs(m.cap)] * 10 - MVV[math.abs(m.pc)] end
		if m.promo then sc += 900 end
		if best and m.f == best.f and m.t == best.t then sc = 1e6 end
		m.o = sc
	end
	table.sort(list, function(a, b) return a.o > b.o end)
end
local MATE = 100000
-- think time counts only real work; the search pauses briefly so Roblox doesn't freeze
function C.search(g, opts)
	local budget = (opts.movetime or 500) / 1000
	local maxDepth = opts.depth or 64
	local spent, lastT, nodes = 0, os.clock(), 0
	local noise = opts.noise or 0
	local function tick()
		nodes += 1
		if nodes % 600 == 0 then
			local now = os.clock(); spent += now - lastT
			if spent > budget then error("time", 0) end
			if now - lastT > .012 then task.wait() end
			lastT = os.clock()
		end
	end
	local function quiesce(alpha, beta, ply)
		tick()
		local stand = evaluate(g)
		if noise > 0 then stand += math.random(-noise, noise) end
		if stand >= beta then return beta end
		if stand > alpha then alpha = stand end
		if ply > 8 then return alpha end
		local list = g:pseudo(true); order(list)
		for _, m in ipairs(list) do
			g:make(m)
			if not g:inCheck(-g.side) then
				local sc = -quiesce(-beta, -alpha, ply + 1)
				g:unmake()
				if sc >= beta then return beta end
				if sc > alpha then alpha = sc end
			else g:unmake() end
		end
		return alpha
	end
	local function negamax(depth, alpha, beta, ply)
		tick()
		if ply > 0 and ((g.reps[g.hash] or 0) >= 2 or g.half >= 100) then return 0 end
		local inCheck = g:inCheck()
		if inCheck then depth += 1 end
		if depth <= 0 then return quiesce(alpha, beta, 0) end
		local list = g:pseudo(false); order(list)
		local any, best = false, -MATE * 2
		for _, m in ipairs(list) do
			g:make(m)
			if not g:inCheck(-g.side) then
				any = true
				g.reps[g.hash] = (g.reps[g.hash] or 0) + 1
				local sc = -negamax(depth - 1, -beta, -alpha, ply + 1)
				g.reps[g.hash] -= 1
				g:unmake()
				if sc > best then best = sc end
				if sc > alpha then alpha = sc end
				if alpha >= beta then break end
			else g:unmake() end
		end
		if not any then return inCheck and (-MATE + ply) or 0 end
		return best
	end
	local root = g:legal()
	if #root == 0 then return nil end
	local bestM, bestScore, prevBest = root[1], -MATE * 2, nil
	local scored = {}
	for d = 1, maxDepth do
		local ok, err = pcall(function()
			order(root, prevBest)
			local alpha, cur, curM = -MATE * 2, -MATE * 2, nil
			local sc2 = {}
			for _, m in ipairs(root) do
				g:make(m)
				g.reps[g.hash] = (g.reps[g.hash] or 0) + 1
				local sc = -negamax(d - 1, -MATE * 2, -alpha, 1)
				g.reps[g.hash] -= 1
				g:unmake()
				sc2[#sc2 + 1] = { m = m, s = sc }
				if sc > cur then cur = sc; curM = m end
				if sc > alpha then alpha = sc end
			end
			bestM, bestScore, prevBest, scored = curM, cur, curM, sc2
		end)
		if not ok then
			if err ~= "time" then error(err) end
			-- undo anything left half-made
			break
		end
		if math.abs(bestScore) > MATE - 200 then break end
	end
	local mate = nil
	if math.abs(bestScore) > MATE - 200 then local plies = MATE - math.abs(bestScore); mate = (bestScore > 0 and 1 or -1) * math.ceil(plies / 2) end
	return { best = sqName(bestM.f) .. sqName(bestM.t) .. (bestM.promo and LETTER[bestM.promo] or ""), cp = bestScore, mate = mate, scored = scored, nodes = nodes }
end
-- a time-out can leave the board mid-search; searching a copy keeps the real game safe
function C.think(game, opts)
	local copy = C.new(game:fen())
	copy.reps = table.clone(game.reps)
	return C.search(copy, opts)
end
-- move generator check: number of positions after d plies
function C.perft(g, d)
	if d == 0 then return 1 end
	local n = 0
	for _, m in ipairs(g:pseudo(false)) do
		g:make(m)
		if not g:inCheck(-g.side) then n += C.perft(g, d - 1) end
		g:unmake()
	end
	return n
end
return C
