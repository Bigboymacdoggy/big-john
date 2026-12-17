-- Johnnetry Dash: the same 3 levels and physics as the website. Tap, Space or Ⓐ to jump; hold in ship parts to fly.
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LEVELS = require(script.Parent.Parent:WaitForChild("JDLevels"))
local SPEED, G, V0, PAD, ORB, SHIP_UP, SHIP_G, SHIP_MAX, DT = 9.6, 92, 20.6, 27.5, 20.6, 46, 46, 11.5, 1 / 240
local function ov(a1, a2, b1, b2) return a1 < b2 and a2 > b1 end
local function parse(L)
	if L.objs then return end
	L.objs = {}
	for item in L.data:gmatch("[^;]+") do
		local t, x, y, w, h, ex, ceil = item:match("([^,]*),([^,]*),([^,]*),([^,]*),([^,]*),([^,]*),([^,]*)")
		table.insert(L.objs, { t = t, x = tonumber(x), y = tonumber(y), w = tonumber(w), h = tonumber(h), mode = ex, id = tonumber(ex), ceil = tonumber(ceil) })
	end
	table.sort(L.objs, function(a, b) return a.x < b.x end)
end

return function(root, ctx)
	local UI = ctx.UI
	local conns = {}
	local TS = math.floor((root.AbsoluteSize.Y - 70) / 11)
	local view = UI.new("Frame", { Position = UDim2.fromOffset(0, 60), Size = UDim2.new(1, 0, 0, TS * 11), BackgroundColor3 = Color3.fromRGB(40, 10, 30), ClipsDescendants = true, BorderSizePixel = 0 }, root)
	local bgGrad = UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(120, 20, 60), Color3.fromRGB(20, 5, 20)) }, view)
	local world = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, view)
	local groundF = UI.new("Frame", { Position = UDim2.new(0, 0, 0, TS * 9), Size = UDim2.new(1, 0, 0, TS * 2), BackgroundColor3 = Color3.fromRGB(20, 5, 15), BorderSizePixel = 0, ZIndex = 2 }, view)
	UI.new("Frame", { Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2 }, groundF)
	local Look = require(game:GetService("ReplicatedStorage").BJ.JohnLook)
	local me = UI.head(view, Look.hex(ctx.look().c), TS); me.AnchorPoint = Vector2.new(.5, .5); me.ZIndex = 5
	for _, d in ipairs(me:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 5 end end
	local prog = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 8), Size = UDim2.new(.5, 0, 0, 10), BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = .3, ZIndex = 6 }, view); UI.corner(prog, 5)
	local progF = UI.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = UI.GREEN, ZIndex = 6 }, prog); UI.corner(progF, 5)
	local pctL = UI.label(view, "0%", 16, { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 20), Size = UDim2.fromOffset(200, 22), ZIndex = 6 })
	local menu = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(30, 8, 24), ZIndex = 10 }, root)
	UI.label(menu, "JOHNNETRY DASH", 44, { Position = UDim2.fromOffset(0, 60), Size = UDim2.new(1, 0, 0, 52), ZIndex = 11 })
	local cards = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 130), Size = UDim2.new(1, -40, 0, 220), BackgroundTransparency = 1, ZIndex = 11 }, menu)
	UI.list(cards, Enum.FillDirection.Horizontal, 16)
	local practice = false
	local practiceBtn = UI.button(menu, "Practice mode: off", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 370), Size = UDim2.fromOffset(240, 46), BackgroundColor3 = Color3.fromRGB(60, 30, 70), ZIndex = 11 })
	UI.label(menu, "Tap, Space or Ⓐ to jump. In flying parts, hold to go up. Practice mode drops checkpoints as you go.", 16, { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 430), Size = UDim2.new(.8, 0, 0, 44), Font = UI.BODY, ZIndex = 11 })
	practiceBtn.Activated:Connect(function() practice = not practice; practiceBtn.Text = "Practice mode: " .. (practice and "on" or "off") end)

	local L, s, frames, hold, attempts, checkpoint, deadT, bestPct = nil, nil, {}, false, 0, nil, 0, {}
	local function newState() return { x = 0, y = 0, vy = 0, mode = "cube", ceil = 10, ground = true, dead = false, done = false, used = {}, padT = 0 } end
	local function build()
		world:ClearAllChildren(); frames = {}
		local col = Color3.fromRGB(L.col[1], L.col[2], L.col[3])
		for _, o in ipairs(L.objs) do
			local f
			if o.t == "b" then f = UI.new("Frame", { Position = UDim2.fromOffset(o.x * TS, (9 - o.y - o.h) * TS), Size = UDim2.fromOffset(o.w * TS, o.h * TS), BackgroundColor3 = col:Lerp(Color3.new(0, 0, 0), .5), ZIndex = 3 }, world); UI.stroke(f, Color3.new(1, 1, 1), 2)
			elseif o.t == "s" or o.t == "d" then f = UI.label(world, o.t == "s" and "▲" or "▼", TS, { Position = UDim2.fromOffset(o.x * TS, (9 - o.y - 1) * TS), Size = UDim2.fromOffset(TS, TS), TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0, ZIndex = 3 })
			elseif o.t == "p" then f = UI.new("Frame", { Position = UDim2.fromOffset((o.x + .1) * TS, (9 - o.y - .3) * TS), Size = UDim2.fromOffset(TS * .8, TS * .3), BackgroundColor3 = UI.YELLOW, ZIndex = 3 }, world); UI.corner(f, 6)
			elseif o.t == "o" then f = UI.new("Frame", { Position = UDim2.fromOffset((o.x + .1) * TS, (9 - o.y - .9) * TS), Size = UDim2.fromOffset(TS * .8, TS * .8), BackgroundColor3 = UI.YELLOW, BackgroundTransparency = .2, ZIndex = 3 }, world); UI.corner(f, TS); UI.stroke(f, Color3.new(1, 1, 1), 3)
			elseif o.t == "portal" then f = UI.new("Frame", { Position = UDim2.fromOffset(o.x * TS, 0), Size = UDim2.fromOffset(TS * .5, TS * 9), BackgroundColor3 = o.mode == "ship" and Color3.fromRGB(255, 80, 200) or Color3.fromRGB(80, 220, 255), BackgroundTransparency = .4, ZIndex = 2 }, world)
			elseif o.t == "end" then f = UI.new("Frame", { Position = UDim2.fromOffset(o.x * TS, 0), Size = UDim2.fromOffset(TS * .6, TS * 9), BackgroundColor3 = UI.GREEN, ZIndex = 2 }, world) end
		end
	end
	local function respawn()
		attempts += 1
		if practice and checkpoint then s = table.clone(checkpoint); s.used = table.clone(checkpoint.used) else s = newState() end
		s.dead = false; deadT = 0
	end
	local function startLevel(i)
		L = LEVELS[i]; L.i = i; parse(L); build(); attempts = 0; checkpoint = nil; menu.Visible = false; respawn()
	end
	for i, lv in ipairs(LEVELS) do
		local c = UI.button(cards, "", { Size = UDim2.fromOffset(200, 200), BackgroundColor3 = Color3.fromRGB(lv.col[1], lv.col[2], lv.col[3]), ZIndex = 11 })
		UI.label(c, lv.name, 24, { Position = UDim2.fromOffset(0, 18), ZIndex = 12 })
		UI.label(c, lv.diff, 18, { Position = UDim2.fromOffset(0, 52), Font = UI.BODY, ZIndex = 12 })
		local h = UI.head(c, Color3.fromRGB(lv.col[1], lv.col[2], lv.col[3]):Lerp(Color3.new(1, 1, 1), .3), 60); h.Position = UDim2.fromOffset(70, 100); h.ZIndex = 12
		for _, d in ipairs(h:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 12 end end
		c.Activated:Connect(function() startLevel(i) end)
		if i == 1 then ctx.select(c) end
	end
	local near = {}
	local function updateNear(x) near = {} for _, o in ipairs(L.objs) do if o.x + (o.w > 0 and o.w or 1) > x - 2 and o.x < x + 3 then near[#near + 1] = o end end end
	local function step()
		local dt = DT
		local px0, py0 = s.x, s.y
		for _, o in ipairs(near) do
			if o.t == "p" and ov(s.x + .1, s.x + .9, o.x + .1, o.x + .9) and ov(s.y, s.y + .5, o.y, o.y + .35) and s.padT <= 0 then s.vy = PAD; s.ground = false; s.padT = .1 end
			if o.t == "o" and hold and not s.used[o.id] and ov(s.x, s.x + 1, o.x - .15, o.x + 1.15) and ov(s.y, s.y + 1, o.y - .15, o.y + 1.15) then s.used[o.id] = true; s.vy = ORB; s.ground = false end
			if o.t == "portal" and s.x + 1 > o.x + .4 and px0 + 1 <= o.x + .4 + SPEED * dt + 1e-9 then s.mode = o.mode; s.ceil = (o.ceil and o.ceil > 0) and o.ceil or 10; if o.mode == "ship" then s.vy = math.min(s.vy, 4) end end
		end
		s.padT -= dt
		if s.mode == "cube" then if s.ground and hold then s.vy = V0; s.ground = false end s.vy -= G * dt; if s.vy < -30 then s.vy = -30 end
		else s.vy += (hold and SHIP_UP or -SHIP_G) * dt; s.vy = math.clamp(s.vy, -SHIP_MAX, SHIP_MAX) end
		s.x += SPEED * dt; s.y += s.vy * dt; s.ground = false
		if s.y <= 0 then s.y = 0; if s.vy < 0 then s.vy = 0 end s.ground = true end
		if s.mode == "ship" and s.y + 1 >= s.ceil then s.y = s.ceil - 1; if s.vy > 0 then s.vy = 0 end end
		for _, o in ipairs(near) do
			if o.t == "b" and ov(s.x + .02, s.x + .98, o.x, o.x + o.w) and ov(s.y, s.y + 1, o.y, o.y + o.h) then
				local top = o.y + o.h
				if py0 >= top - .26 and s.vy <= 0 then s.y = top; s.vy = 0; s.ground = true
				elseif s.mode == "ship" and py0 + 1 <= o.y + .26 and s.vy >= 0 then s.y = o.y - 1; s.vy = 0
				else s.dead = true return end
			end
		end
		for _, o in ipairs(near) do
			if o.t == "s" and ov(s.x + .24, s.x + .76, o.x + .4, o.x + .6) and ov(s.y + .1, s.y + .86, o.y, o.y + .4) then s.dead = true return end
			if o.t == "d" and ov(s.x + .24, s.x + .76, o.x + .4, o.x + .6) and ov(s.y + .14, s.y + .9, o.y + .6, o.y + 1) then s.dead = true return end
		end
		if s.x >= L.endX then s.done = true end
	end
	local acc, lastCP = 0, 0
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		if io.KeyCode == Enum.KeyCode.Space or io.KeyCode == Enum.KeyCode.Up or io.KeyCode == Enum.KeyCode.W or io.KeyCode == Enum.KeyCode.ButtonA or ((io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1) and not gp) then hold = true end
	end))
	table.insert(conns, UIS.InputEnded:Connect(function(io)
		if io.KeyCode == Enum.KeyCode.Space or io.KeyCode == Enum.KeyCode.Up or io.KeyCode == Enum.KeyCode.W or io.KeyCode == Enum.KeyCode.ButtonA or io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then hold = false end
	end))
	table.insert(conns, RunService.RenderStepped:Connect(function(dt)
		if not L or menu.Visible then return end
		if s.dead then deadT += dt; me.BackgroundTransparency = .6; if deadT > .7 then me.BackgroundTransparency = 0; respawn() end
		elseif s.done then
			ctx.toast(L.name .. " complete! Attempts: " .. attempts); menu.Visible = true; L = nil; return
		else
			acc += math.min(dt, .05)
			while acc >= DT and not s.dead and not s.done do acc -= DT; updateNear(s.x); step() end
			if practice and s.ground and s.x - lastCP > 6 then lastCP = s.x; checkpoint = table.clone(s); checkpoint.used = table.clone(s.used) end
		end
		local camX = s.x - 5
		world.Position = UDim2.fromOffset(-camX * TS, 0)
		me.Position = UDim2.fromOffset((s.x - camX + .5) * TS, (9 - s.y - .5) * TS)
		me.Rotation = s.mode == "ship" and -s.vy * 2 or (s.ground and math.floor((me.Rotation + 45) / 90) * 90 or me.Rotation + dt * 400)
		local pct = math.floor(math.clamp(s.x / L.endX, 0, 1) * 100)
		progF.Size = UDim2.fromScale(pct / 100, 1); bestPct[L.i] = math.max(bestPct[L.i] or 0, pct)
		pctL.Text = ("%d%% · Attempt %d%s"):format(pct, attempts, practice and " · PRACTICE" or "")
	end))
	return function() for _, c in ipairs(conns) do c:Disconnect() end end
end
