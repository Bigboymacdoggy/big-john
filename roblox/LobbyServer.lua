-- Online play for Chess, Connect 4, Battleships and John Kart: who's online, "Find someone", challenges, and a private
-- channel between the two players of each game (the website does this with its own servers; here it's the Roblox server).
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local R = game:GetService("ReplicatedStorage"):WaitForChild("BJ"):WaitForChild("Remotes"):WaitForChild("Lobby")
local KINDS = { chess = true, c4 = true, bs = true, kart = true }
local who = {}       -- [player] = { kind, status = "free"|"searching"|"playing", at }
local seek = {}      -- [kind] = { players in order }
local sessions = {}  -- [sid] = { a, b, kind }
local chal = {}      -- [from] = { to, kind, sid, at }
local rate = {}

local function list()
	local out = {}
	for p, w in pairs(who) do if p.Parent and not w.hidden then table.insert(out, { id = p.UserId, name = p.DisplayName, status = w.status, game = w.kind, elo = w.elo or 800 }) end end
	return out
end
local function broadcast() local l = list() for p in pairs(who) do if p.Parent then R:FireClient(p, { t = "list", players = l }) end end end
local function unseek(p) for _, q in pairs(seek) do for i = #q, 1, -1 do if q[i] == p then table.remove(q, i) end end end end
local codes = {} -- [code] = { host, kind, col }
local function eloOf(p) return who[p] and who[p].elo or 800 end
local function start(a, b, kind, aFirstForced)
	local sid = HttpService:GenerateGUID(false)
	sessions[sid] = { a = a, b = b, kind = kind }
	local aFirst = math.random() < .5
	if aFirstForced ~= nil then aFirst = aFirstForced end
	unseek(a); unseek(b)
	if who[a] then who[a].status = "playing" end
	if who[b] then who[b].status = "playing" end
	R:FireClient(a, { t = "start", sid = sid, kind = kind, iFirst = aFirst, opp = { id = b.UserId, name = b.DisplayName, elo = eloOf(b) } })
	R:FireClient(b, { t = "start", sid = sid, kind = kind, iFirst = not aFirst, opp = { id = a.UserId, name = a.DisplayName, elo = eloOf(a) } })
	broadcast()
end
local function endSessionsOf(p)
	for sid, s in pairs(sessions) do
		if s.a == p or s.b == p then
			local o = s.a == p and s.b or s.a
			if o.Parent then R:FireClient(o, { t = "left", sid = sid }) end
			sessions[sid] = nil
		end
	end
end

R.OnServerEvent:Connect(function(p, m)
	if type(m) ~= "table" or type(m.t) ~= "string" then return end
	local now = os.clock()
	rate[p] = rate[p] or { n = 0, t = now }
	if now - rate[p].t > 1 then rate[p] = { n = 0, t = now } end
	rate[p].n += 1; if rate[p].n > 30 then return end
	if m.t == "hello" and KINDS[m.kind] then
		who[p] = who[p] or {}; who[p].kind = m.kind; who[p].status = who[p].status == "playing" and "playing" or "free"; who[p].at = now
		if type(m.elo) == "number" and m.elo == m.elo then who[p].elo = math.clamp(math.floor(m.elo), 100, 3500) end
		who[p].hidden = m.hidden == true
		R:FireClient(p, { t = "list", players = list() }); broadcast()
	elseif m.t == "away" then
		unseek(p); who[p] = nil; broadcast()
	elseif m.t == "status" and who[p] and (m.status == "free" or m.status == "playing") then
		if m.status == "free" then unseek(p) end
		who[p].status = m.status; broadcast()
	elseif m.t == "find" and KINDS[m.kind] and who[p] then
		who[p].status = "searching"; who[p].kind = m.kind
		seek[m.kind] = seek[m.kind] or {}
		local q = seek[m.kind]
		for i, o in ipairs(q) do if o ~= p and o.Parent then table.remove(q, i); start(o, p, m.kind) return end end
		table.insert(q, p); broadcast()
	elseif m.t == "stop" then
		unseek(p); if who[p] and who[p].status == "searching" then who[p].status = "free" end; broadcast()
	elseif m.t == "challenge" and KINDS[m.kind] then
		local to = Players:GetPlayerByUserId(tonumber(m.to) or 0)
		if chal[p] then R:FireClient(p, { t = "chalResult", r = "wait" }) return end
		if not to or to == p or not who[to] then R:FireClient(p, { t = "chalResult", r = "timeout" }) return end
		if who[to].status == "playing" or chal[to] then R:FireClient(p, { t = "chalResult", r = "busy" }) return end
		chal[p] = { to = to, kind = m.kind, at = now }
		R:FireClient(to, { t = "challenged", from = p.UserId, name = p.DisplayName, kind = m.kind })
		local mine = chal[p]
		task.delay(30, function() if chal[p] == mine then chal[p] = nil; R:FireClient(p, { t = "chalResult", r = "timeout" }); if to.Parent then R:FireClient(to, { t = "chalCancel", from = p.UserId, name = p.DisplayName }) end end end)
	elseif m.t == "cancel" then
		local c = chal[p]; if c then chal[p] = nil; R:FireClient(p, { t = "chalResult", r = "cancelled" }); if c.to.Parent then R:FireClient(c.to, { t = "chalCancel", from = p.UserId, name = p.DisplayName }) end end
	elseif m.t == "answer" then
		local from = Players:GetPlayerByUserId(tonumber(m.from) or 0)
		local c = from and chal[from]
		if not c or c.to ~= p then return end
		chal[from] = nil
		if m.yes then R:FireClient(from, { t = "chalResult", r = "yes" }); who[p] = who[p] or { kind = c.kind, status = "free" }; start(from, p, c.kind)
		else R:FireClient(from, { t = "chalResult", r = "no" }) end
	elseif m.t == "host" and KINDS[m.kind] then
		for c, h in pairs(codes) do if h.host == p then codes[c] = nil end end
		local A = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"; local code = ""
		repeat code = "" for _ = 1, 6 do local i = math.random(#A) code ..= A:sub(i, i) end until not codes[code]
		codes[code] = { host = p, kind = m.kind, col = m.col }
		R:FireClient(p, { t = "hosted", code = code })
	elseif m.t == "unhost" then
		for c, h in pairs(codes) do if h.host == p then codes[c] = nil end end
	elseif m.t == "joinCode" and type(m.code) == "string" then
		local h = codes[m.code:upper()]
		if not h or not h.host.Parent then R:FireClient(p, { t = "joinResult", r = "none" }) return end
		if h.host == p then R:FireClient(p, { t = "joinResult", r = "self" }) return end
		codes[m.code:upper()] = nil
		who[p] = who[p] or { kind = h.kind, status = "free" }
		local forced = h.col == "white" and true or h.col == "black" and false or nil
		start(h.host, p, h.kind, forced)
	elseif m.t == "send" and type(m.sid) == "string" then
		local s = sessions[m.sid]; if not s or (s.a ~= p and s.b ~= p) then return end
		local ok, enc = pcall(HttpService.JSONEncode, HttpService, m.msg)
		if not ok or #enc > 4000 then return end
		local o = s.a == p and s.b or s.a
		if o.Parent then R:FireClient(o, { t = "msg", sid = m.sid, msg = m.msg }) end
	elseif m.t == "bye" and type(m.sid) == "string" then
		local s = sessions[m.sid]; if not s or (s.a ~= p and s.b ~= p) then return end
		local o = s.a == p and s.b or s.a
		sessions[m.sid] = nil
		if o.Parent then R:FireClient(o, { t = "left", sid = m.sid }) end
		if who[p] then who[p].status = "free" end; broadcast()
	end
end)
Players.PlayerRemoving:Connect(function(p)
	unseek(p); who[p] = nil; rate[p] = nil
	for c, h in pairs(codes) do if h.host == p then codes[c] = nil end end
	local c = chal[p]; if c then chal[p] = nil; if c.to.Parent then R:FireClient(c.to, { t = "chalCancel", from = p.UserId, name = p.DisplayName }) end end
	for f, c2 in pairs(chal) do if c2.to == p then chal[f] = nil; if f.Parent then R:FireClient(f, { t = "chalResult", r = "timeout" }) end end end
	endSessionsOf(p); broadcast()
end)
