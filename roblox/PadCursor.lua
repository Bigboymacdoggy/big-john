-- A computer-style mouse pointer for controllers. On menus, cards, dialogs and the board games, the left stick moves
-- an arrow around the screen like a mouse; it turns into a pointing hand over anything you can press, and A clicks it
-- with a proper mouse click sound (a click going down and a softer one coming back up). The right stick scrolls.
-- R3 (pressing the right stick in) turns the pointer off and back to normal controller selection.
-- It works by highlighting whatever is under the pointer, so A presses it exactly as it would with normal selection.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local CAS = game:GetService("ContextActionService")
local GamepadService = game:GetService("GamepadService")
local BJ = game:GetService("ReplicatedStorage"):WaitForChild("BJ")
local Snd = require(BJ:WaitForChild("Snd"))

local PC = { want = function() return false end, enabled = true }
local ARROW, HAND = "rbxassetid://82156462897110", "rbxassetid://136249237414050"
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local sg = Instance.new("ScreenGui"); sg.Name = "BJCursor"; sg.IgnoreGuiInset = true; sg.ResetOnSpawn = false; sg.DisplayOrder = 1000; sg.Parent = pg
local img = Instance.new("ImageLabel"); img.BackgroundTransparency = 1; img.Image = ARROW; img.Size = UDim2.fromOffset(40, 40); img.Visible = false; img.ZIndex = 1000; img.Parent = sg
local scale = Instance.new("UIScale"); scale.Parent = img

-- a real mouse click: a sharp tick when the button goes down, a softer, higher one when it comes back up
local function clickDown() Snd.noise(.012, .5, 2600, 6, 0, "highpass"); Snd.tone(3300, 2500, .018, "triangle", .06); Snd.tone(180, 120, .02, "sine", .12) end
local function clickUp() Snd.noise(.01, .28, 3400, 6, 0, "highpass"); Snd.tone(3900, 3200, .012, "triangle", .035) end
local function hoverTick() Snd.noise(.006, .08, 4500, 6, 0, "highpass") end

local pos = nil
local stick = Vector2.zero
local scrollStick = 0
local hovered = nil
local active = false

-- controller mode stays on until a real mouse click, key press or touch (Roblox's own virtual cursor fakes mouse
-- movement, so mouse movement alone doesn't count)
local padMode = UIS:GetLastInputType().Name:find("Gamepad") ~= nil
UIS.InputBegan:Connect(function(io)
	local t = io.UserInputType
	if t.Name:find("Gamepad") then padMode = true
	elseif t == Enum.UserInputType.Keyboard or t == Enum.UserInputType.Touch then padMode = false
	elseif t == Enum.UserInputType.MouseButton1 and not GamepadService.GamepadCursorEnabled then padMode = false end
end)
local function usingPad() return padMode and UIS.GamepadEnabled end
-- Roblox's own virtual cursor (on Xbox it comes on with the View button) would take over from ours, so it gets
-- switched off whenever our pointer is meant to be showing
local function killVirtual()
	pcall(function() if GamepadService.GamepadCursorEnabled then GamepadService:DisableGamepadCursor() end end)
end
pcall(function()
	GamepadService:GetPropertyChangedSignal("GamepadCursorEnabled"):Connect(function()
		if PC.enabled and usingPad() and PC.want() then task.defer(killVirtual) end
	end)
end)
local function onScreen(o)
	local p = o
	while p and p ~= pg do
		if p:IsA("GuiObject") and not p.Visible then return false end
		if p:IsA("LayerCollector") and not p.Enabled then return false end
		p = p.Parent
	end
	return p == pg
end
-- the topmost thing you could press under the pointer
local function pressableAt(x, y)
	local best, bestKey = nil, -1
	for _, gui in ipairs(pg:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled and gui ~= sg then
			for _, o in ipairs(gui:GetDescendants()) do
				if (o:IsA("GuiButton") or o:IsA("TextBox")) and o.Active ~= false then
					local a, s = o.AbsolutePosition, o.AbsoluteSize
					if x >= a.X and y >= a.Y and x <= a.X + s.X and y <= a.Y + s.Y and s.X > 2 and onScreen(o) then
						local key = gui.DisplayOrder * 100000 + o.ZIndex * 100 + (o:IsA("TextBox") and 1 or 0)
						if key >= bestKey then best, bestKey = o, key end
					end
				end
			end
		end
	end
	return best
end
local function scrollerAt(x, y)
	local best
	for _, gui in ipairs(pg:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled and gui ~= sg then
			for _, o in ipairs(gui:GetDescendants()) do
				if o:IsA("ScrollingFrame") then
					local a, s = o.AbsolutePosition, o.AbsoluteSize
					if x >= a.X and y >= a.Y and x <= a.X + s.X and y <= a.Y + s.Y and onScreen(o) then best = o end
				end
			end
		end
	end
	return best
end

-- while the pointer is up, the left stick moves it instead of jumping between buttons
local function bindSticks(on)
	if on then
		CAS:BindActionAtPriority("BJCursorStick", function(_, state, io)
			if state == Enum.UserInputState.Cancel then stick = Vector2.zero else stick = Vector2.new(io.Position.X, io.Position.Y) end
			return Enum.ContextActionResult.Sink
		end, false, 4000, Enum.KeyCode.Thumbstick1)
		CAS:BindActionAtPriority("BJCursorScroll", function(_, state, io)
			scrollStick = state == Enum.UserInputState.Cancel and 0 or io.Position.Y
			return Enum.ContextActionResult.Pass
		end, false, 4000, Enum.KeyCode.Thumbstick2)
	else
		CAS:UnbindAction("BJCursorStick"); CAS:UnbindAction("BJCursorScroll"); stick = Vector2.zero; scrollStick = 0
	end
end

UIS.InputBegan:Connect(function(io)
	if io.KeyCode == Enum.KeyCode.ButtonR3 then
		PC.enabled = not PC.enabled
		Snd.tone(PC.enabled and 900 or 600, PC.enabled and 1300 or 400, .06, "triangle", .05)
	elseif io.KeyCode == Enum.KeyCode.ButtonA and active then
		clickDown(); scale.Scale = .85
	end
end)
UIS.InputEnded:Connect(function(io)
	if io.KeyCode == Enum.KeyCode.ButtonA and active then clickUp(); scale.Scale = 1 end
end)

RunService.RenderStepped:Connect(function(dt)
	local want = PC.enabled and usingPad() and PC.want()
	if want ~= active then
		active = want; img.Visible = want; bindSticks(want)
		if want then
			local cam = workspace.CurrentCamera
			local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
			-- start where the current selection is, or in the middle
			local sel = GuiService.SelectedObject
			pos = pos or (sel and (sel.AbsolutePosition + sel.AbsoluteSize / 2)) or v / 2
		else hovered = nil end
	end
	if not active then return end
	killVirtual()
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
	-- move like a mouse: gentle near the middle of the stick for precision, fast at the edge
	local m = stick.Magnitude
	if m > .12 then
		local k = (m - .12) / .88
		local speed = (250 + 1150 * k * k) * (v.Y / 1080 + .35)
		pos += Vector2.new(stick.X, -stick.Y) / m * speed * k * dt
	end
	pos = Vector2.new(math.clamp(pos.X, 0, v.X - 2), math.clamp(pos.Y, 0, v.Y - 2))
	-- scroll whatever list is under the pointer
	if math.abs(scrollStick) > .15 then
		local sf = scrollerAt(pos.X, pos.Y)
		if sf then sf.CanvasPosition = Vector2.new(sf.CanvasPosition.X, math.max(0, sf.CanvasPosition.Y - scrollStick * 900 * dt)) end
	end
	-- the arrow's tip, and the hand's fingertip, sit exactly on the pointer
	img.Position = hovered and UDim2.fromOffset(pos.X - 13, pos.Y - 2) or UDim2.fromOffset(pos.X - 3, pos.Y - 3)
	PC.scanT = (PC.scanT or 0) - dt
	if pos == PC.lastPos and PC.scanT > 0 then return end
	PC.lastPos = pos; PC.scanT = .25
	local o = pressableAt(pos.X, pos.Y)
	if o ~= hovered then
		hovered = o
		if o then
			if not o.Selectable then o.Selectable = true end
			pcall(function() GuiService.SelectedObject = o end)
			hoverTick()
		else pcall(function() GuiService.SelectedObject = nil end) end
	end
	img.Image = hovered and HAND or ARROW
	if hovered and not hovered.Parent then hovered = nil end
end)
return PC
