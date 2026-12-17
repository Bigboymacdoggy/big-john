-- John's Obby: 14 stages to the trophy. The course is shared, so you can see other players on it.
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local Z = require(script.Parent.Parent:WaitForChild("Zone"))

return function(gui, ctx)
	local F = workspace:WaitForChild("Zones"):WaitForChild("Obby")
	local j = Z.janitor()
	local total = F:GetAttribute("Total") or 14
	local S = 2.2
	ctx.setMove(20, 60)
	Z.sky(j, "obby", { color = Color3.fromRGB(191, 227, 255), start = 60 * S, ["end"] = 160 * S })
	Z.lighting(j, { Ambient = Color3.fromRGB(110, 120, 110), OutdoorAmbient = Color3.fromRGB(150, 165, 150), Brightness = 2.4, ClockTime = 13, GlobalShadows = false })

	-- fade a block and its stud texture together
	local function setAlpha(p, a) p.Transparency = a; for _, t in ipairs(p:GetChildren()) do if t:IsA("Texture") then t.Transparency = a end end end
	local movers, spinners, fades, pads, checks, lava = {}, {}, {}, {}, {}, {}
	for _, p in ipairs(F:GetChildren()) do
		local k = p:GetAttribute("Kind")
		if k == "move" then table.insert(movers, { p = p, o = p.Position, last = p.Position })
		elseif k == "spin" then table.insert(spinners, { p = p, o = p.CFrame, sp = p:GetAttribute("Speed") })
		elseif k == "fade" then fades[p] = { t = nil }
		elseif k == "pad" then table.insert(pads, p)
		elseif k == "check" then checks[p] = p:GetAttribute("N")
		elseif k == "lava" then lava[p] = true end
	end
	local start = F:FindFirstChild("Check0")
	local stageN, deaths, timeT, won, spawnCF = 0, 0, 0, false, nil
	local function spawnAt(n)
		local c = F:FindFirstChild("Check" .. n) or start
		return CFrame.new(c.Position + Vector3.new(0, c.Size.Y / 2 + 4, 0)) * CFrame.Angles(0, 0, 0)
	end
	local hudF, chip = Z.hud(gui); j:add(hudF)
	local flash, flashL = Z.flasher(gui); j:add(flashL)
	local resetBtn = ctx.UI.button(gui, "Back to checkpoint", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 60), Size = UDim2.fromOffset(200, 42), TextSize = 16, BackgroundColor3 = Color3.fromRGB(20, 20, 24), ZIndex = 40 }); j:add(resetBtn)
	local panel

	local function flagColour(n, on) local f = F:FindFirstChild("Flag" .. n) if f then f.Color = on and Color3.fromRGB(43, 220, 92) or Color3.fromRGB(255, 59, 92) end end
	local function respawn() Z.tp(spawnCF); workspace.CurrentCamera.CFrame = spawnCF * CFrame.new(0, 6, 14) end
	local function die(why) deaths += 1; flash(why); respawn() end
	resetBtn.Activated:Connect(function() if not won then die("Back to the checkpoint") end end)
	j:add(function() CAS:UnbindAction("ObbyReset") end)
	CAS:BindAction("ObbyReset", function(_, s) if s == Enum.UserInputState.Begin and not won then die("Back to the checkpoint") end return Enum.ContextActionResult.Pass end, false, Enum.KeyCode.R, Enum.KeyCode.ButtonY)

	local function begin()
		if panel then panel:Destroy(); panel = nil end
		won = false; stageN = 0; deaths = 0; timeT = 0
		for n = 0, total do flagColour(n, false) end
		spawnCF = spawnAt(0); respawn(); ctx.lock(false)
	end
	local function win()
		won = true; ctx.lock(true)
		local best = Z.best("Obby", timeT, true)
		panel = Z.panel(gui, "YOU WON!", string.format("Time <b>%s</b> · %d falls<br/>Best %s", Z.fmt(timeT), deaths, Z.fmt(best or timeT)), { { "Play again", begin, ctx.UI.GREEN }, { "Menu", ctx.back } }, ctx)
	end

	local ray = RaycastParams.new(); ray.FilterType = Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances = { F }
	j:add(RunService.Heartbeat:Connect(function(dt)
		local t = workspace:GetServerTimeNow()
		-- moving, spinning and fading parts (all done here, so everyone sees the same timing)
		for _, m in ipairs(movers) do
			local p = m.p; local v = math.sin(t * p:GetAttribute("Sp") + p:GetAttribute("Ph")) * p:GetAttribute("Amp")
			local np = m.o + (p:GetAttribute("Ax") == "x" and Vector3.new(v, 0, 0) or Vector3.new(0, v, 0))
			m.delta = np - p.Position; p.Position = np
		end
		for _, s in ipairs(spinners) do s.a = t * s.sp; s.p.CFrame = s.o * CFrame.Angles(0, s.a, 0) end
		for p, f in pairs(fades) do
			if f.t and not f.gone then f.t += dt; setAlpha(p, 1 - math.max(.2, 1 - f.t / .7)); if f.t > .7 then f.gone = true; f.back = 2.5; p.CanCollide = false; setAlpha(p, 1) end end
			if f.gone then f.back -= dt; if f.back <= 0 then f.gone = false; f.t = nil; p.CanCollide = true; setAlpha(p, 0) end end
		end
		local r = Z.hrp(); local h = Z.hum(); if not r or not h or not spawnCF then return end
		if not won then timeT += dt end
		chip("stage", ("Stage %d/%d"):format(stageN, total)); chip("time", Z.fmt(timeT)); chip("falls", deaths .. " falls")
		-- what am I standing on?
		local hit = workspace:Raycast(r.Position, Vector3.new(0, -5.2, 0), ray)
		local g = hit and hit.Instance
		if g then
			local k = g:GetAttribute("Kind")
			for _, m in ipairs(movers) do if m.p == g and m.delta then r.CFrame += m.delta end end
			if k == "fade" and fades[g].t == nil then fades[g].t = 0 end
			if k == "check" and checks[g] > stageN and not won then
				stageN = checks[g]; spawnCF = spawnAt(stageN); flagColour(stageN, true); flash(("Stage %d done!"):format(stageN))
			end
			if k == "pad" then local v = r.AssemblyLinearVelocity; r.AssemblyLinearVelocity = Vector3.new(v.X, 82, v.Z) end
			if k == "lava" then return die("Lava!") end
			if k == "end" and not won then win() end
		end
		-- spinners knock you off
		for _, s in ipairs(spinners) do
			local lp = s.p.CFrame:PointToObjectSpace(r.Position)
			if math.abs(lp.X) < s.p.Size.X / 2 + 1 and math.abs(lp.Z) < s.p.Size.Z / 2 + 1 and lp.Y > -3.2 and lp.Y < 1.5 then
				local push = s.p.CFrame.LookVector * (lp.Z > 0 and -1 or 1) * 46
				r.AssemblyLinearVelocity = Vector3.new(push.X, 38, push.Z)
			end
		end
		if r.Position.Y < spawnCF.Position.Y - 16 * S then die("You fell!") end
	end))

	-- start screen
	ctx.lock(true)
	spawnCF = spawnAt(0); respawn()
	panel = Z.panel(gui, "JOHN'S OBBY", "14 stages. Green pads save your place. Don't touch the lava or the red spinners.<br/>Best: " .. (Z.best("Obby") and Z.fmt(Z.best("Obby")) or "none yet"), { { "Play", begin, ctx.UI.GREEN } }, ctx)

	return {
		stop = function() if panel then panel:Destroy() end for p in pairs(fades) do setAlpha(p, 0); p.CanCollide = true end j:clean() end,
		onSpawn = function() if spawnCF then task.wait(.1); respawn() end end,
	}
end
