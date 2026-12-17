-- Shared helpers for the 3D games: where your private copy of a game sits, building parts, the HUD and pop-up panels.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local BJ = RS:WaitForChild("BJ")
local UI = require(BJ:WaitForChild("UI"))
local Z = {}

-- private games are built on your own computer only, each player gets their own patch of the world
local BASES = { JohnRun = Vector3.new(0, 500, 20000), Bowling = Vector3.new(0, 500, 30000), JohnKart = Vector3.new(0, 500, 40000),
	FiveNights = Vector3.new(0, 500, 50000), Backrooms = Vector3.new(0, 500, 60000), JTA = Vector3.new(0, 500, 70000),
	Doors = Vector3.new(0, 500, 80000), Ragdoll = Vector3.new(0, 500, 90000) }
function Z.origin(id) return BASES[id] + Vector3.new((player:GetAttribute("ZoneSlot") or 0) * 3000, 0, 0) end

function Z.char() return player.Character end
function Z.hrp() local c = player.Character return c and c:FindFirstChild("HumanoidRootPart") end
function Z.hum() local c = player.Character return c and c:FindFirstChildOfClass("Humanoid") end
function Z.tp(cf)
	local c = player.Character; local r = Z.hrp()
	if c and r then r.AssemblyLinearVelocity = Vector3.zero; c:PivotTo(cf) end
end

function Z.part(parent, props)
	local p = Instance.new(props.Shape and "Part" or "Part")
	p.Anchored = true; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for k, v in pairs(props) do p[k] = v end
	p.Parent = parent
	return p
end
function Z.wedge(parent, props) local p = Instance.new("WedgePart"); p.Anchored = true; for k, v in pairs(props) do p[k] = v end p.Parent = parent; return p end

-- a row of HUD chips across the top of the screen
function Z.hud(gui)
	local f = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 58), Size = UDim2.fromOffset(0, 40), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, ZIndex = 30 }, gui)
	UI.list(f, Enum.FillDirection.Horizontal, 8)
	local chips = {}
	local function chip(name, text)
		local c = chips[name]
		if not c then
			c = UI.label(f, "", 18, { Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .35, LayoutOrder = #f:GetChildren(), ZIndex = 30, TextWrapped = false })
			UI.corner(c, 18); UI.new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, c)
			chips[name] = c
		end
		c.Text = text; return c
	end
	return f, chip
end

-- a big message in the middle of the screen that fades out
function Z.flasher(gui)
	local l = UI.label(gui, "", 40, { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .32), Size = UDim2.new(1, 0, 0, 60), TextStrokeTransparency = .4, Visible = false, ZIndex = 35 })
	local n = 0
	return function(t, secs) n += 1; local my = n; l.Text = t; l.Visible = true; task.delay(secs or 1.4, function() if n == my then l.Visible = false end end) end, l
end

-- a centred card with a title, some lines and buttons; returns the frame
function Z.panel(gui, title, text, buttons, ctx)
	local p = UI.new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(440, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = UI.CARD, ZIndex = 40 }, gui)
	UI.corner(p, 20); UI.stroke(p, UI.WHITE, 3); UI.pad(p, 20); UI.list(p, Enum.FillDirection.Vertical, 10)
	UI.label(p, title, 34, { LayoutOrder = 1, ZIndex = 41 })
	if text and text ~= "" then UI.label(p, text, 18, { LayoutOrder = 2, Font = UI.BODY, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 41, RichText = true }) end
	local first
	for i, b in ipairs(buttons or {}) do
		local btn = UI.button(p, b[1], { LayoutOrder = 10 + i, Size = UDim2.fromOffset(300, 48), BackgroundColor3 = b[3] or UI.RED, ZIndex = 41 })
		btn.Activated:Connect(function() b[2]() end)
		first = first or btn
	end
	if first and ctx then task.defer(function() ctx.select(first) end) end
	return p
end

-- keep track of connections and instances so a game can tidy up after itself
function Z.janitor()
	local j = { list = {} }
	function j:add(x) table.insert(self.list, x) return x end
	function j:clean()
		for i = #self.list, 1, -1 do
			local x = self.list[i]
			if typeof(x) == "RBXScriptConnection" then x:Disconnect()
			elseif typeof(x) == "Instance" then x:Destroy()
			elseif type(x) == "function" then pcall(x) end
		end
		self.list = {}
	end
	return j
end

-- change lighting for a game and put it back afterwards
function Z.lighting(j, props)
	local old = {}
	for k, v in pairs(props) do old[k] = Lighting[k]; Lighting[k] = v end
	j:add(function() for k, v in pairs(old) do Lighting[k] = v end end)
end

-- the website's sky for a game: swaps in its skybox (and fog) and puts the old sky back afterwards
function Z.sky(j, name, fog)
	local T = require(script.Parent:WaitForChild("Tex3D"))
	local hidden = {}
	for _, o in ipairs(Lighting:GetChildren()) do
		if o:IsA("Sky") or o:IsA("Atmosphere") or o:IsA("Clouds") then table.insert(hidden, o); o.Parent = nil end
	end
	local sk = T.sky(name, Lighting)
	j:add(function() if sk then sk:Destroy() end for _, o in ipairs(hidden) do o.Parent = Lighting end end)
	if fog then Z.lighting(j, { FogColor = fog.color, FogStart = fog.start, FogEnd = fog["end"] }) end
	return sk
end

-- movement input as a 2D vector (keyboard, thumbstick or touch) from the default controls
function Z.moveVector()
	local h = Z.hum()
	return h and h.MoveDirection or Vector3.zero
end
function Z.pad() return UIS:GetLastInputType().Name:find("Gamepad") ~= nil end

-- best scores, saved on the server
function Z.best(game, value, lowerIsBetter)
	local key = "Best_" .. game
	local cur = player:GetAttribute(key)
	if value ~= nil then
		if cur == nil or (lowerIsBetter and value < cur) or (not lowerIsBetter and value > cur) then
			BJ.Remotes.Best:FireServer(game, value, lowerIsBetter); cur = value
		end
	end
	return cur
end

function Z.fmt(t) local m = math.floor(t / 60) return string.format("%d:%04.1f", m, t - m * 60) end
return Z
