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
	if spawn and ch.PrimaryPart then
		ch:PivotTo(spawn.CFrame + Vector3.new(math.random(-3, 3), 4, math.random(-3, 3)))
		p:SetAttribute("Zone", zone)
	end
end)
