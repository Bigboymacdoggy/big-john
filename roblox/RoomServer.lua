-- Rooms for the co-op 3D games (Backrooms, Doors). The website uses MQTT topics like bkr/<code>/...; here the Roblox
-- server keeps rooms of up to 4 players and passes each message on to the others in the room. Messages are game data only.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Remotes = game:GetService("ReplicatedStorage"):WaitForChild("BJ"):WaitForChild("Remotes")
local R = Remotes:FindFirstChild("Room") or Instance.new("RemoteEvent")
R.Name = "Room"; R.Parent = Remotes
local rooms = {} -- code -> { game, members = { [player] = joinTime }, public }
local where = {} -- player -> code
local rate = {}
local LETTERS = "ABCDEFGHJKLMNPQRSTUVWXYZ"
local function newCode()
	for _ = 1, 50 do
		local c = "" for _ = 1, 4 do local i = math.random(1, #LETTERS); c ..= LETTERS:sub(i, i) end
		if not rooms[c] then return c end
	end
	return tostring(math.random(1000, 9999))
end
local function count(r) local n = 0 for _ in pairs(r.members) do n += 1 end return n end
local function cap(game) return game == "jta" and 10 or 4 end -- John City holds 10, the co-op games 4
local function roster(code)
	local r = rooms[code]; if not r then return {} end
	local out = {}
	for p, jt in pairs(r.members) do table.insert(out, { id = p.UserId, name = p.DisplayName, jt = jt }) end
	table.sort(out, function(a, b) return a.jt < b.jt end)
	return out
end
local function tell(code, msg) local r = rooms[code]; if not r then return end for p in pairs(r.members) do R:FireClient(p, 0, "", "sys", msg) end end
local function leave(p)
	local code = where[p]; if not code then return end
	where[p] = nil
	local r = rooms[code]
	if r then r.members[p] = nil; if count(r) == 0 then rooms[code] = nil else tell(code, { t = "roster", list = roster(code) }) end end
end
local function join(p, code, game, public)
	leave(p)
	local r = rooms[code]
	if not r then r = { game = game, members = {}, public = public }; rooms[code] = r end
	if r.game ~= game then R:FireClient(p, 0, "", "sys", { t = "joinFail", why = "That code is for a different game." }) return end
	if count(r) >= cap(r.game) then R:FireClient(p, 0, "", "sys", { t = "joinFail", why = "That room is full." }) return end
	r.members[p] = workspace:GetServerTimeNow(); where[p] = code
	R:FireClient(p, 0, "", "sys", { t = "joined", code = code })
	tell(code, { t = "roster", list = roster(code) })
end
R.OnServerEvent:Connect(function(p, m)
	if type(m) ~= "table" then return end
	local game = tostring(m.game or ""):sub(1, 12)
	if m.t == "create" then join(p, newCode(), game, m.public == true)
	elseif m.t == "join" then
		local code = tostring(m.code or ""):upper():gsub("[^A-Z0-9]", ""):sub(1, 4)
		if #code ~= 4 or not rooms[code] then R:FireClient(p, 0, "", "sys", { t = "joinFail", why = "No room with that code here." }) return end
		join(p, code, game, false)
	elseif m.t == "quick" then
		local best
		for code, r in pairs(rooms) do if r.public and r.game == game and count(r) < cap(game) and (not best or count(r) > count(rooms[best])) then best = code end end
		join(p, best or newCode(), game, true)
	elseif m.t == "leave" then leave(p)
	elseif m.t == "pub" then
		local code = where[p]; if not code then return end
		local now = os.clock()
		rate[p] = rate[p] or { t = now, n = 0 }
		if now - rate[p].t > 1 then rate[p] = { t = now, n = 0 } end
		rate[p].n += 1; if rate[p].n > 40 then return end
		local ok, s = pcall(HttpService.JSONEncode, HttpService, m.m)
		if not ok or #s > 3000 then return end
		local kind = tostring(m.k or ""):sub(1, 8)
		for q in pairs(rooms[code].members) do if q ~= p then R:FireClient(q, p.UserId, p.DisplayName, kind, m.m) end end
	end
end)
Players.PlayerRemoving:Connect(function(p) leave(p); rate[p] = nil end)
