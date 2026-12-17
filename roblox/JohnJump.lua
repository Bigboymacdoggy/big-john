-- John Jump: bounce up an endless tower. Springs launch you, cracked platforms break, stomp the crew.
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local W, H = 360, 600
local G, BOUNCE, SPRING, MOVE = 1500, -760, -1250, 330

return function(root, ctx)
	local UI = ctx.UI
	local Look = require(game:GetService("ReplicatedStorage").BJ.JohnLook)
	local conns = {}
	local sc = math.min((root.AbsoluteSize.Y - 80) / H, (root.AbsoluteSize.X - 40) / W)
	local S = function(v) return v * sc end
	local field = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, .5, 24), Size = UDim2.fromOffset(S(W), S(H)), BackgroundColor3 = Color3.fromRGB(255, 250, 235), ClipsDescendants = true }, root)
	UI.corner(field, 14)
	for i = 1, 24 do UI.new("Frame", { Position = UDim2.fromOffset(0, S(i * 25)), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.fromRGB(220, 225, 240), BorderSizePixel = 0 }, field) end
	local me = UI.head(field, Look.hex(ctx.look().c), S(40)); me.AnchorPoint = Vector2.new(.5, 1); me.ZIndex = 5
	for _, d in ipairs(me:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 5 end end
	local scoreL = UI.label(field, "0", S(26), { Position = UDim2.fromOffset(S(10), S(6)), Size = UDim2.fromOffset(S(200), S(30)), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(40, 40, 40), ZIndex = 6 })
	local msg = UI.label(field, "", S(22), { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .45), Size = UDim2.fromOffset(S(300), S(140)), BackgroundTransparency = .2, BackgroundColor3 = Color3.fromRGB(40, 20, 50), ZIndex = 8 }); UI.corner(msg, 14)
	local plats, foes = {}, {}
	local x, y, vy, camY, best, state, hi, input = W / 2, H - 60, 0, 0, 0, "ready", 0, 0
	local function addPlat(py)
		local kind = math.random() < math.min(.25, camY / -20000 + .08) and "break" or math.random() < .12 and "move" or "normal"
		local p = { x = math.random(30, W - 30), y = py, kind = kind, vx = kind == "move" and (math.random() < .5 and 70 or -70) or 0, spring = kind == "normal" and math.random() < .08 }
		p.f = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Size = UDim2.fromOffset(S(62), S(12)), BackgroundColor3 = kind == "break" and Color3.fromRGB(150, 110, 70) or kind == "move" and Color3.fromRGB(53, 150, 240) or Color3.fromRGB(80, 190, 80), ZIndex = 3 }, field); UI.corner(p.f, 6)
		if p.spring then p.s = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 1), Size = UDim2.fromOffset(S(16), S(10)), BackgroundColor3 = Color3.fromRGB(150, 150, 160), ZIndex = 3 }, field) end
		table.insert(plats, p)
		if math.random() < .06 and py < -600 then local f = { x = math.random(40, W - 40), y = py - 40, vx = 60 }; f.f = UI.head(field, Color3.fromRGB(255, 61, 127), S(38)); f.f.AnchorPoint = Vector2.new(.5, 1); table.insert(foes, f) end
	end
	local function reset()
		for _, p in ipairs(plats) do p.f:Destroy(); if p.s then p.s:Destroy() end end
		for _, f in ipairs(foes) do f.f:Destroy() end
		plats, foes = {}, {}; x, y, vy, camY, hi = W / 2, H - 60, 0, 0, 0
		local py = H - 20
		while py > -H do addPlat(py); py -= math.random(55, 85) end
		plats[1].x = W / 2; plats[1].kind = "normal"
		state = "ready"; msg.Visible = true; msg.Text = "JOHN JUMP\nLeft and right to move\nTap or Ⓐ to start" .. (best > 0 and ("\nBest " .. best) or "")
	end
	local held = {}
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		local k = io.KeyCode.Name
		if k == "Left" or k == "A" or k == "DPadLeft" then held.L = true elseif k == "Right" or k == "D" or k == "DPadRight" then held.R = true end
		if k == "Space" or k == "ButtonA" or io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
			if state == "ready" then state = "play"; msg.Visible = false; vy = BOUNCE elseif state == "over" then reset() end
		end
		if io.UserInputType == Enum.UserInputType.Touch then held.T = io end
	end))
	table.insert(conns, UIS.InputEnded:Connect(function(io)
		local k = io.KeyCode.Name
		if k == "Left" or k == "A" or k == "DPadLeft" then held.L = nil elseif k == "Right" or k == "D" or k == "DPadRight" then held.R = nil end
		if held.T == io then held.T = nil end
	end))
	local stick = 0
	table.insert(conns, UIS.InputChanged:Connect(function(io) if io.KeyCode == Enum.KeyCode.Thumbstick1 then stick = math.abs(io.Position.X) > .2 and io.Position.X or 0 end end))
	table.insert(conns, RunService.RenderStepped:Connect(function(dt)
		dt = math.min(dt, 1 / 30)
		if state == "play" then
			input = (held.R and 1 or 0) - (held.L and 1 or 0) + stick
			if held.T then local p = held.T.Position.X; local fx = field.AbsolutePosition.X + field.AbsoluteSize.X / 2; input = p > fx and 1 or -1 end
			x += math.clamp(input, -1, 1) * MOVE * dt; if x < -10 then x = W + 10 elseif x > W + 10 then x = -10 end
			local was = y; vy += G * dt; y += vy * dt
			if vy > 0 then
				for _, p in ipairs(plats) do
					if not p.gone and was <= p.y and y >= p.y and math.abs(x - p.x) < 40 then
						if p.kind == "break" then p.gone = true; p.f.BackgroundTransparency = .7
						else y = p.y; vy = p.spring and SPRING or BOUNCE; if p.spring then ctx.toast("Boing!") end break end
					end
				end
				for _, f in ipairs(foes) do if not f.dead and math.abs(x - f.x) < 30 and was <= f.y - 30 and y >= f.y - 34 then f.dead = true; vy = BOUNCE; f.f.Visible = false; ctx.toast("Stomped " .. "Jumbo Janice!") end end
			end
			for _, f in ipairs(foes) do if not f.dead and math.abs(x - f.x) < 26 and math.abs(y - f.y) < 30 and vy <= 0 then state = "over" end end
			for _, p in ipairs(plats) do if p.vx ~= 0 then p.x += p.vx * dt; if p.x < 30 or p.x > W - 30 then p.vx = -p.vx end end end
			for _, f in ipairs(foes) do f.x += f.vx * dt; if f.x < 30 or f.x > W - 30 then f.vx = -f.vx end end
			if y - camY < H * .4 then camY = y - H * .4 end
			hi = math.max(hi, math.floor(-camY / 10)); scoreL.Text = tostring(hi)
			local top = math.huge for _, p in ipairs(plats) do top = math.min(top, p.y) end
			while top > camY - 80 do top -= math.random(55, math.min(120, 85 + hi // 40)); addPlat(top) end
			for i = #plats, 1, -1 do local p = plats[i] if p.y > camY + H + 40 then p.f:Destroy(); if p.s then p.s:Destroy() end table.remove(plats, i) end end
			if y > camY + H + 40 then state = "over" end
			if state == "over" then best = math.max(best, hi); msg.Visible = true; msg.Text = ("YOU FELL\nScore %d · Best %d\nTap or Ⓐ to try again"):format(hi, best) end
		elseif state == "ready" then y = H - 60 + math.sin(os.clock() * 5) * 6 end
		for _, p in ipairs(plats) do p.f.Position = UDim2.fromOffset(S(p.x), S(p.y - camY)); if p.s then p.s.Position = UDim2.fromOffset(S(p.x), S(p.y - camY)) end end
		for _, f in ipairs(foes) do f.f.Position = UDim2.fromOffset(S(f.x), S(f.y - camY)) end
		me.Position = UDim2.fromOffset(S(x), S(y - camY)); me.Rotation = input * 8
	end))
	reset()
	return function() for _, c in ipairs(conns) do c:Disconnect() end end
end
