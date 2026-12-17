-- Flappy John: tap, click, Space or Ⓐ to flap Big John through the pipes.
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local W, H = 288, 512
local G, FLAP, SPEED, GAP, EVERY = 1300, -390, 130, 120, 1.45

return function(root, ctx)
	local UI = ctx.UI
	local conns = {}
	local scale = math.max(.6, math.min((root.AbsoluteSize.Y - 80) / H, (root.AbsoluteSize.X - 40) / W))
	local field = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, .5, 20), Size = UDim2.fromOffset(W * scale, H * scale), BackgroundColor3 = Color3.fromRGB(112, 197, 238), ClipsDescendants = true, BorderSizePixel = 0 }, root)
	UI.corner(field, 14)
	UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(90, 180, 240), Color3.fromRGB(190, 235, 255)) }, field)
	local S = function(x) return x * scale end
	-- city skyline and ground
	for i = 0, 8 do local h = 40 + (i * 37 % 60) UI.new("Frame", { Position = UDim2.fromOffset(S(i * 34), S(H - 80 - h)), Size = UDim2.fromOffset(S(30), S(h)), BackgroundColor3 = Color3.fromRGB(150, 215, 170), BorderSizePixel = 0 }, field) end
	local ground = UI.new("Frame", { Position = UDim2.fromOffset(0, S(H - 80)), Size = UDim2.fromOffset(S(W), S(80)), BackgroundColor3 = Color3.fromRGB(222, 216, 149), BorderSizePixel = 0, ZIndex = 3 }, field)
	UI.new("Frame", { Size = UDim2.new(1, 0, 0, S(14)), BackgroundColor3 = Color3.fromRGB(115, 191, 46), BorderSizePixel = 0, ZIndex = 3 }, ground)
	local look = ctx.look()
	local bird = UI.head(field, require(game:GetService("ReplicatedStorage").BJ.JohnLook).hex(look.c), S(34)); bird.ZIndex = 4; bird.AnchorPoint = Vector2.new(.5, .5)
	for _, d in ipairs(bird:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 4 end end
	local scoreL = UI.label(field, "0", S(44), { Position = UDim2.fromOffset(0, S(40)), Size = UDim2.new(1, 0, 0, S(50)), ZIndex = 5, TextStrokeTransparency = 0 })
	local msg = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .45), Size = UDim2.fromOffset(S(230), S(150)), BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = .35, ZIndex = 6 }, field)
	UI.corner(msg, 14); UI.list(msg, Enum.FillDirection.Vertical, 6)
	local msgT = UI.label(msg, "FLAPPY JOHN", S(28), { ZIndex = 7 })
	local msgS = UI.label(msg, "Tap, click, Space or Ⓐ to flap", S(14), { ZIndex = 7, Font = UI.BODY })
	local best, y, vy, pipes, score, mode, spawnT, t = 0, H / 2, 0, {}, 0, "ready", 0, 0
	local function pipe(gapY)
		local p = { x = W + 30, gy = gapY, scored = false }
		p.top = UI.new("Frame", { Size = UDim2.fromOffset(S(52), S(gapY - GAP / 2)), BackgroundColor3 = Color3.fromRGB(200, 16, 46), BorderSizePixel = 0, ZIndex = 2 }, field)
		p.bot = UI.new("Frame", { Size = UDim2.fromOffset(S(52), S(H - 80 - (gapY + GAP / 2))), BackgroundColor3 = Color3.fromRGB(200, 16, 46), BorderSizePixel = 0, ZIndex = 2 }, field)
		for _, f in ipairs({ p.top, p.bot }) do UI.stroke(f, Color3.fromRGB(90, 8, 21), 3) end
		table.insert(pipes, p)
	end
	local function reset()
		for _, p in ipairs(pipes) do p.top:Destroy(); p.bot:Destroy() end
		pipes, y, vy, score, spawnT, mode = {}, H / 2, 0, 0, .3, "ready"; scoreL.Text = "0"
		msg.Visible = true; msgT.Text = "FLAPPY JOHN"; msgS.Text = "Tap, click, Space or Ⓐ to flap" .. (best > 0 and ("\nBest " .. best) or "")
	end
	local function flap()
		if mode == "dead" then if t > .6 then reset() end return end
		if mode == "ready" then mode = "play"; msg.Visible = false end
		vy = FLAP
	end
	local function die()
		mode = "dead"; t = 0; best = math.max(best, score)
		msg.Visible = true; msgT.Text = "GAME OVER"
		local medal = score >= 40 and "Platinum John" or score >= 30 and "Gold John" or score >= 20 and "Silver John" or score >= 10 and "Bronze John" or "No medal. Not my fault."
		msgS.Text = ("Score %d · Best %d\n%s\nFlap to try again"):format(score, best, medal)
	end
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		if io.KeyCode == Enum.KeyCode.Space or io.KeyCode == Enum.KeyCode.ButtonA or io.KeyCode == Enum.KeyCode.Up or io.KeyCode == Enum.KeyCode.W or io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			if gp and io.UserInputType ~= Enum.UserInputType.Touch and io.UserInputType ~= Enum.UserInputType.MouseButton1 and io.KeyCode ~= Enum.KeyCode.ButtonA then return end
			flap()
		end
	end))
	table.insert(conns, RunService.RenderStepped:Connect(function(dt)
		dt = math.min(dt, 1 / 30); t += dt
		if mode == "ready" then y = H / 2 + math.sin(t * 4) * 8
		else
			vy += G * dt; y += vy * dt
			if mode == "play" then
				spawnT -= dt; if spawnT <= 0 then spawnT = EVERY; pipe(math.random(130, H - 80 - 110)) end
				for i = #pipes, 1, -1 do local p = pipes[i]; p.x -= SPEED * dt
					if p.x < -60 then p.top:Destroy(); p.bot:Destroy(); table.remove(pipes, i)
					else
						if not p.scored and p.x + 52 < W * .3 then p.scored = true; score += 1; scoreL.Text = tostring(score) end
						local bx, r = W * .3, 13
						if bx + r > p.x and bx - r < p.x + 52 and (y - r < p.gy - GAP / 2 or y + r > p.gy + GAP / 2) then die() end
					end
				end
				if y > H - 80 - 14 or y < -40 then die() end
			end
			if y > H - 80 - 14 then y = H - 80 - 14; vy = 0 end
		end
		for _, p in ipairs(pipes) do p.top.Position = UDim2.fromOffset(S(p.x), 0); p.bot.Position = UDim2.fromOffset(S(p.x), S(p.gy + GAP / 2)) end
		bird.Position = UDim2.fromOffset(S(W * .3), S(y)); bird.Rotation = math.clamp(vy / 12, -25, 80)
	end))
	reset()
	return function() for _, c in ipairs(conns) do c:Disconnect() end end
end
