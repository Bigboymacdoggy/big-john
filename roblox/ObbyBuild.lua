-- Builds John's Obby in Workspace.Zones.Obby, the same 14 stages as the website, scaled up for Roblox.
local Tex = require(game.ReplicatedStorage.BJ.Tex3D)
return function()
	local zones = workspace:FindFirstChild("Zones") or Instance.new("Folder", workspace); zones.Name = "Zones"
	local old = zones:FindFirstChild("Obby"); if old then old:Destroy() end
	local F = Instance.new("Folder"); F.Name = "Obby"
	local S = 2.2
	local O = Vector3.new(0, 200, -600)
	local COLS = { Color3.fromRGB(47, 111, 214), Color3.fromRGB(61, 220, 132), Color3.fromRGB(245, 197, 24), Color3.fromRGB(255, 138, 42), Color3.fromRGB(176, 79, 224), Color3.fromRGB(53, 201, 240), Color3.fromRGB(224, 86, 155) }
	local ci = 0
	local rng = Random.new(7)
	local function P(x, y, z) return O + Vector3.new(x * S, y * S, -z * S) end -- website forward is -z, Roblox forward is -z too, so flip back
	local function box(x, y, z, w, h, d, opt)
		opt = opt or {}
		local p = Instance.new("Part")
		p.Anchored = true; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
		p.Size = Vector3.new(w * S, h * S, d * S); p.Position = O + Vector3.new(x * S, y * S, z * S)
		if opt.fade then opt.col = opt.col or Color3.fromRGB(240, 240, 240) end
		-- same colour order as the website: the next colour is used up only when a block has no colour of its own
		local col = opt.col
		if not col then ci += 1; col = COLS[(ci - 1) % #COLS + 1] end
		if opt.lava then
			p.Color = Color3.fromRGB(255, 59, 31); p.Material = Enum.Material.Neon; p:SetAttribute("Kind", "lava")
		else
			p.Color = col; p.Material = Enum.Material.SmoothPlastic
			-- the website's stud texture: one stud every 2 website units, tinted by the block colour
			Tex.tex(p, "obby_stud", 2 * S, nil, { Color3 = p.Color })
		end
		if opt.fade then p:SetAttribute("Kind", "fade") end
		if opt.move then p:SetAttribute("Kind", "move"); p:SetAttribute("Ax", opt.move.ax); p:SetAttribute("Amp", opt.move.amp * S); p:SetAttribute("Sp", opt.move.sp); p:SetAttribute("Ph", opt.move.ph) end
		p.Name = p:GetAttribute("Kind") or "Block"
		p.Parent = F
		return p
	end
	local function spinner(x, y, z, len, speed)
		local bar = Instance.new("Part")
		bar.Anchored = true; bar.CanCollide = false; bar.Size = Vector3.new(len * S, .5 * S, .5 * S); bar.Position = O + Vector3.new(x * S, y * S, z * S)
		bar.Color = Color3.fromRGB(255, 59, 31); bar.Material = Enum.Material.Neon; bar.Name = "spin"
		bar:SetAttribute("Kind", "spin"); bar:SetAttribute("Speed", speed); bar.Parent = F
		local hub = Instance.new("Part"); hub.Shape = Enum.PartType.Cylinder; hub.Anchored = true; hub.Size = Vector3.new(1.2 * S, .7 * S, .7 * S)
		hub.CFrame = CFrame.new(bar.Position - Vector3.new(0, .4 * S, 0)) * CFrame.Angles(0, 0, math.pi / 2); hub.Color = Color3.fromRGB(68, 68, 68); hub.Name = "Hub"; hub.Parent = F
	end
	local function pad(x, y, z)
		local p = Instance.new("Part"); p.Shape = Enum.PartType.Cylinder; p.Anchored = true
		p.Size = Vector3.new(.25 * S, 1.8 * S, 1.8 * S); p.CFrame = CFrame.new(O + Vector3.new(x * S, (y + .12) * S, z * S)) * CFrame.Angles(0, 0, math.pi / 2)
		p.Color = Color3.fromRGB(255, 225, 74); p.Material = Enum.Material.Neon; p.Name = "pad"; p:SetAttribute("Kind", "pad"); p.Parent = F
	end
	local nCheck = 0
	local function checkpoint(x, y, z, n)
		local b = box(x, y, z, 5, 1, 5, { col = Color3.fromRGB(43, 178, 76) })
		b.Name = "Check" .. n; b:SetAttribute("Kind", "check"); b:SetAttribute("N", n)
		local pole = Instance.new("Part"); pole.Anchored = true; pole.CanCollide = false; pole.Size = Vector3.new(.25, 3 * S, .25); pole.Color = Color3.fromRGB(221, 221, 221)
		pole.Position = b.Position + Vector3.new(1.8 * S, .5 * S + 1.5 * S, -1.8 * S); pole.Name = "Pole"; pole.Parent = F
		local flag = Instance.new("Part"); flag.Anchored = true; flag.CanCollide = false; flag.Size = Vector3.new(1.2 * S, .8 * S, .1); flag.Color = Color3.fromRGB(255, 59, 92)
		flag.Position = pole.Position + Vector3.new(.6 * S, 1.1 * S, 0); flag.Name = "Flag" .. n; flag.Parent = F
		if n == 0 then
			local sp = Instance.new("Part"); sp.Name = "Spawn"; sp.Anchored = true; sp.CanCollide = false; sp.Transparency = 1; sp.Size = Vector3.new(1, 1, 1)
			sp.CFrame = CFrame.new(b.Position + Vector3.new(0, .5 * S + 3, 0)); sp.Parent = F
		end
	end
	local Zc, Y = 0, 0
	checkpoint(0, 0, 0, 0); Zc = -5
	local function stage(n, build) build(); checkpoint(0, Y, Zc - 3, n); Zc -= 6 end
	stage(1, function() for i = 1, 4 do Zc -= 4; box(0, Y, Zc, 3, 1, 3) end Zc -= 2 end)
	stage(2, function() for _, g in ipairs({ 4.5, 5, 5.5, 6 }) do Zc -= g; box((rng:NextNumber() - .5) * 2, Y, Zc, 2.6, 1, 2.6) end Zc -= 2 end)
	stage(3, function() Zc -= 3; box(0, Y - .4, Zc - 9, 8, .4, 20, { lava = true }); for i = 0, 5 do Zc -= 3; box(((i % 2) * 2 - 1) * 1.6, Y, Zc, 2, 1, 2) end Zc -= 4 end)
	stage(4, function() for i = 0, 2 do Zc -= 5.5; box(0, Y, Zc, 3, 1, 3, { move = { ax = "x", amp = 3, sp = .9 + i * .25, ph = i } }) end Zc -= 3 end)
	stage(5, function() Zc -= 4; box(0, Y, Zc - 6, 6, 1, 14); spinner(0, Y + 1.1, Zc - 3, 6, 1.6); spinner(0, Y + 1.1, Zc - 9, 6, -2); Zc -= 13 end)
	stage(6, function() Zc -= 4; box(0, Y, Zc, 4, 1, 4); pad(0, Y + .5, Zc); Y += 5; Zc -= 5; box(0, Y, Zc, 4, 1, 4); pad(0, Y + .5, Zc); Y += 5; Zc -= 5; box(0, Y, Zc, 4, 1, 4); Zc -= 2 end)
	stage(7, function() Zc -= 3; box(0, Y, Zc - 5, .8, 1, 10); Zc -= 10.4; box(2, Y, Zc, 4.8, 1, .8); box(4, Y, Zc - 5, .8, 1, 10); Zc -= 10.4; box(2, Y, Zc, 4.8, 1, .8); box(0, Y, Zc - 4, .8, 1, 8); Zc -= 9 end)
	stage(8, function() for i = 0, 5 do Zc -= 3.6; box(((i % 3) - 1) * 1.8, Y, Zc, 2.4, 1, 2.4, { fade = true }) end Zc -= 2 end)
	stage(9, function() for i = 0, 6 do Zc -= 3; Y += 1.4; box(i % 2 == 1 and 2 or -2, Y, Zc, 2.4, 1, 2.4) end Zc -= 2 end)
	stage(10, function() Zc -= 4; box(0, Y, Zc - 8, 7, 1, 18); spinner(0, Y + 1.1, Zc - 3, 7, 2); spinner(0, Y + 1.1, Zc - 8, 7, -2.4); spinner(0, Y + 1.1, Zc - 13, 7, 2.8); Zc -= 17 end)
	stage(11, function() for i = 0, 3 do Zc -= 4.6; box(0, Y + .6, Zc, 3.4, 1, 3.4, { move = { ax = "y", amp = 1.2, sp = 1, ph = -i * .9 } }) end Zc -= 3 end)
	stage(12, function() Zc -= 3; box(0, Y - .4, Zc - 10, 9, .4, 22, { lava = true }); for i = 0, 2 do Zc -= 6.5; box(0, Y, Zc, 2.8, 1, 2.8, { move = { ax = "x", amp = 2.8, sp = 1.3, ph = i * 2 } }) end Zc -= 5 end)
	stage(13, function() Zc -= 4; box(0, Y, Zc, 3, 1, 3); pad(0, Y + .5, Zc); Y += 5; Zc -= 4.5; box(0, Y, Zc, 2.4, 1, 2.4, { fade = true }); Zc -= 4; box(-2, Y + 1, Zc, 2.4, 1, 2.4); Y += 1; pad(-2, Y + .5, Zc); Y += 5; Zc -= 4.5; box(0, Y, Zc, 3, 1, 3); Zc -= 2 end)
	stage(14, function() for _, g in ipairs({ 5.2, 6, 6.6 }) do Zc -= g; box(0, Y, Zc, 2.4, 1, 2.4) end Zc -= 2 end)
	Zc -= 4; box(0, Y, Zc, 2.2, 1, 2.2, { fade = true }); Zc -= 4; box(0, Y, Zc - 4, 7, 1, 10); spinner(0, Y + 1.1, Zc - 4, 7, 3); Zc -= 12
	local endP = box(0, Y, Zc, 8, 1, 8, { col = Color3.fromRGB(245, 197, 24) }); endP.Name = "End"; endP:SetAttribute("Kind", "end")
	-- trophy
	local cup = Instance.new("Part"); cup.Shape = Enum.PartType.Cylinder; cup.Anchored = true; cup.Size = Vector3.new(1.1 * S, 1.4 * S, 1.4 * S); cup.CanCollide = false
	cup.CFrame = CFrame.new(endP.Position + Vector3.new(0, (.5 + 1.6) * S, 0)) * CFrame.Angles(0, 0, math.pi / 2); cup.Color = Color3.fromRGB(255, 216, 74); cup.Material = Enum.Material.Metal; cup.Name = "Trophy"; cup.Parent = F
	local st = Instance.new("Part"); st.Anchored = true; st.Size = Vector3.new(.8, .8, .8) * S; st.Position = endP.Position + Vector3.new(0, (.5 + .4) * S, 0); st.Color = Color3.fromRGB(138, 90, 52); st.Name = "Stand"; st.Parent = F
	-- clouds
	local C = Instance.new("Folder"); C.Name = "Clouds"; C.Parent = F
	for i = 1, 36 do
		local base = O + Vector3.new((rng:NextNumber() < .5 and -1 or 1) * (18 + rng:NextNumber() * 60) * S, (-10 + rng:NextNumber() * 40) * S, (20 - rng:NextNumber() * (math.abs(Zc) + 60)) * S)
		for k = 0, 2 do
			local b = Instance.new("Part"); b.Shape = Enum.PartType.Ball; b.Anchored = true; b.CanCollide = false; b.CastShadow = false
			local r = (2 + rng:NextNumber() * 2) * S * 2; b.Size = Vector3.new(r, r, r); b.Position = base + Vector3.new(k * 3 * S, rng:NextNumber() * S, rng:NextNumber() * S)
			b.Color = Color3.new(1, 1, 1); b.Material = Enum.Material.SmoothPlastic; b.Parent = C
		end
	end
	F:SetAttribute("Total", 14)
	F.Parent = zones
	return F
end
