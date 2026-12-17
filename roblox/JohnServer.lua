-- Big John's Games: saves each player's John, turns their character into it, and moves them between game zones.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local DSS = game:GetService("DataStoreService")
local BJ = RS:WaitForChild("BJ")
local Look = require(BJ.JohnLook)
local Remotes = BJ.Remotes

local store = nil
pcall(function() store = DSS:GetDataStore("BigJohnAvatar_v1") end)
local looks, saveAt = {}, {}

local function load(p)
	local d = nil
	if store then
		local ok, res = pcall(function() return store:GetAsync("u" .. p.UserId) end)
		if ok then d = res end
	end
	looks[p] = Look.sanitize(d or Look.DEFAULT)
	p:SetAttribute("JohnLook", game:GetService("HttpService"):JSONEncode(looks[p]))
end
local function save(p)
	if not store or not looks[p] then return end
	local d = looks[p]
	pcall(function() store:SetAsync("u" .. p.UserId, d) end)
end
local function dress(p)
	local ch = p.Character
	if ch and looks[p] then Look.apply(ch, looks[p]) end
end

Players.PlayerAdded:Connect(function(p)
	load(p)
	p.CharacterAdded:Connect(function(ch) ch:WaitForChild("Head", 5); task.wait(.2); dress(p) end)
	if p.Character then dress(p) end
end)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(function() load(p); dress(p) end) end
Players.PlayerRemoving:Connect(function(p) save(p); looks[p] = nil end)
game:BindToClose(function() for _, p in ipairs(Players:GetPlayers()) do save(p) end end)

Remotes.SetAvatar.OnServerEvent:Connect(function(p, d)
	if (saveAt[p] or 0) > os.clock() - .2 then return end -- no spamming
	saveAt[p] = os.clock()
	looks[p] = Look.sanitize(d)
	p:SetAttribute("JohnLook", game:GetService("HttpService"):JSONEncode(looks[p]))
	dress(p)
	task.delay(4, function() if saveAt[p] and os.clock() - saveAt[p] >= 3.9 then save(p) end end)
end)

-- game zones: each 3D game has a folder in Workspace.Zones with a part called Spawn
Remotes.GoZone.OnServerEvent:Connect(function(p, zone)
	local ch = p.Character; if not ch or typeof(zone) ~= "string" then return end
	local zones = workspace:FindFirstChild("Zones")
	local z = zones and zones:FindFirstChild(zone)
	local spawn = z and z:FindFirstChild("Spawn")
	if zone == "Menu" then spawn = workspace:FindFirstChild("MenuSpot") end
	if z and z:GetAttribute("Private") then p:SetAttribute("Zone", zone); return end -- built on the player's own computer, they move themselves
	if spawn and ch.PrimaryPart then
		ch:PivotTo(spawn.CFrame + Vector3.new(math.random(-3, 3), 4, math.random(-3, 3)))
		p:SetAttribute("Zone", zone)
	end
end)

-- each player gets their own slot so private games don't overlap
local slots = {}
local function giveSlot(p) for i = 0, 50 do if not slots[i] then slots[i] = p; p:SetAttribute("ZoneSlot", i); return end end end
Players.PlayerAdded:Connect(giveSlot)
for _, p in ipairs(Players:GetPlayers()) do if not p:GetAttribute("ZoneSlot") then giveSlot(p) end end
Players.PlayerRemoving:Connect(function(p) for i, q in pairs(slots) do if q == p then slots[i] = nil end end end)

-- best scores for every game
local bestStore = nil
pcall(function() bestStore = DSS:GetDataStore("BigJohnBest_v1") end)
local bests = {}
local function loadBest(p)
	local d = {}
	if bestStore then local ok, r = pcall(function() return bestStore:GetAsync("u" .. p.UserId) end) if ok and type(r) == "table" then d = r end end
	bests[p] = d
	for k, v in pairs(d) do if type(v) == "number" then p:SetAttribute("Best_" .. k, v) end end
end
Players.PlayerAdded:Connect(loadBest)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(loadBest, p) end
Remotes.Best.OnServerEvent:Connect(function(p, g, v, lower)
	if type(g) ~= "string" or #g > 20 or type(v) ~= "number" or v ~= v then return end
	local d = bests[p]; if not d then return end
	local cur = d[g]
	if cur == nil or (lower and v < cur) or (not lower and v > cur) then
		d[g] = v; p:SetAttribute("Best_" .. g, v)
		if bestStore then task.spawn(function() pcall(function() bestStore:SetAsync("u" .. p.UserId, d) end) end) end
	end
end)

-- general saved data for the games (the website keeps this in localStorage)
local dataStore = nil
pcall(function() dataStore = DSS:GetDataStore("BigJohnData_v1") end)
local data, dirty = {}, {}
local HS = game:GetService("HttpService")
local function loadData(p)
	if data[p] then return data[p] end
	local d = {}
	if dataStore then local ok, r = pcall(function() return dataStore:GetAsync("u" .. p.UserId) end) if ok and type(r) == "table" then d = r end end
	data[p] = d; return d
end
local function saveData(p)
	if not dataStore or not data[p] or not dirty[p] then return end
	dirty[p] = nil
	local d = data[p]
	pcall(function() dataStore:SetAsync("u" .. p.UserId, d) end)
end
Remotes.GetData.OnServerInvoke = function(p) return loadData(p) end
Remotes.SetData.OnServerEvent:Connect(function(p, k, v)
	if type(k) ~= "string" or #k > 60 then return end
	local ok, enc = pcall(function() return HS:JSONEncode(v) end)
	if not ok or #enc > 20000 then return end
	local d = loadData(p); d[k] = v
	if not dirty[p] then dirty[p] = true; task.delay(8, function() saveData(p) end) end
end)
Players.PlayerRemoving:Connect(function(p) dirty[p] = true; saveData(p); data[p] = nil end)
game:BindToClose(function() for _, p in ipairs(Players:GetPlayers()) do dirty[p] = true; saveData(p) end end)
