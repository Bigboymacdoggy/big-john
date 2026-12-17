-- Relay for John Ragdoll Engine online (the website uses a public MQTT server; here the Roblox server passes the messages on).
-- Each player sends their John 10 times a second; everyone else who is playing online gets it. Pushes go to one player.
local Players = game:GetService("Players")
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local Remotes = BJ:WaitForChild("Remotes")
local R = Remotes:FindFirstChild("Rag") or Instance.new("RemoteEvent")
R.Name = "Rag"; R.Parent = Remotes
local on = {}
local last = {}
R.OnServerEvent:Connect(function(p, m)
	if type(m) ~= "table" then return end
	local now = os.clock()
	if m.t == "join" then on[p] = true return end
	if m.t == "leave" then on[p] = nil; for q in pairs(on) do R:FireClient(q, p.UserId, p.DisplayName, { t = "leave" }) end return end
	if not on[p] then return end
	if m.t == "s" then
		if now - (last[p] or 0) < .07 then return end
		last[p] = now
		local out = { t = "s", r = m.r == 1 and 1 or 0, a = type(m.a) == "table" and { tostring(m.a[1] or ""):sub(1, 7), tostring(m.a[2] or ""):sub(1, 12), tostring(m.a[3] or ""):sub(1, 12) } or nil }
		if out.r == 1 and type(m.p) == "table" and #m.p == 36 then
			local p2 = {} for i = 1, 36 do local v = tonumber(m.p[i]) or 0; p2[i] = math.clamp(v, -500, 500) end out.p = p2
		elseif type(m.s) == "table" and #m.s == 8 then
			local s2 = {} for i = 1, 8 do local v = tonumber(m.s[i]) or 0; s2[i] = math.clamp(v, -500, 500) end out.s = s2
		else return end
		for q in pairs(on) do if q ~= p then R:FireClient(q, p.UserId, p.DisplayName, out) end end
	elseif m.t == "push" and type(m.v) == "table" then
		local to = Players:GetPlayerByUserId(tonumber(m.to) or 0)
		if to and on[to] then
			local v = {} for i = 1, 3 do v[i] = math.clamp(tonumber(m.v[i]) or 0, -20, 20) end
			R:FireClient(to, p.UserId, p.DisplayName, { t = "push", v = v })
		end
	end
end)
Players.PlayerRemoving:Connect(function(p) if on[p] then on[p] = nil; for q in pairs(on) do R:FireClient(q, p.UserId, p.DisplayName, { t = "leave" }) end end last[p] = nil end)
