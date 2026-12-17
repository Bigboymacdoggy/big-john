local Snd = require(game:GetService("ReplicatedStorage"):WaitForChild("BJ"):WaitForChild("Snd"))
-- Johnnetry Dash, ported from the website: same engine numbers and 3 levels, the level cards with Normal and Practice
-- progress, attempts, pause card, practice checkpoints every 2.5s, the trail, cube spin and ship mode.
-- Roblox can't make music on the fly like the website, so there's no soundtrack.
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LEVELS = require(script.Parent.Parent:WaitForChild("JDLevels"))
local P = { SPEED = 9.6, G = 92, V0 = 20.6, PAD = 27.5, ORB = 20.6, SHIP_UP = 46, SHIP_G = 46, SHIP_MAX = 11.5, DT = 1 / 240 }
local IDS = { "start", "pizza", "rush" }
local FACE = { "#c8102e", "#f26b1d", "#2f6fd6" }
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
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function scale(col, k, add) return rgb(math.clamp(math.floor(col[1] * k + (add or 0) + .5), 0, 255), math.clamp(math.floor(col[2] * k + (add or 0) + .5), 0, 255), math.clamp(math.floor(col[3] * k + (add or 0) + .5), 0, 255)) end

return function(root, ctx)
	local UI, LS, Art = ctx.UI, ctx.LS, ctx.UI.Art
	LS.ready()
	root.BackgroundColor3 = rgb(10, 6, 16)
	local conns = {}
	local look = ctx.look()
	local save = LS.get("bj_jd", { best = {}, prac = {}, att = {} })
	-- the website's music, made on the fly: same seeds, same random numbers, same notes
	local MUS = { start = { 128, 3 }, pizza = { 140, 11 }, rush = { 156, 29 } }
	local MASTER = Snd.gain(.5)
	local function env(g, t, a, d, v) g.gain:setValueAtTime(.0001, t); g.gain:exponentialRampToValueAtTime(v, t + a); g.gain:exponentialRampToValueAtTime(.0001, t + a + d) end
	local function osc(type, f, t, dur, v, f2) local o, g = Snd.osc(type), Snd.gain(0); o.frequency:setValueAtTime(f, t); if f2 then o.frequency:exponentialRampToValueAtTime(f2, t + dur) end env(g, t, .005, dur, v); Snd.connect(o, g, MASTER); o:start(t); o:stop(t + dur + .05) end
	local function hat(t, v) local n, f, g = Snd.buffer(.05), Snd.filter("highpass", 7000), Snd.gain(0); env(g, t, .001, .05, v); Snd.connect(n, f, g, MASTER); n:start(t) end
	local rng = 1
	local function R() rng = bit32.band((rng * 1103515245 + 12345) % 4294967296, 0x7fffffff); return rng / 0x7fffffff end
	local song, lv, nextT, beat, mTok = nil, nil, 0, 0, 0
	local function makeSong(seed)
		rng = seed * 7919
		local scale = { 0, 3, 5, 7, 10, 12, 15, 17 }
		local roots = ({ { 0, -4, -2, -7 }, { 0, -5, -3, -7 }, { 0, 3, -2, 5 } })[seed % 3 + 1]
		local lead = {}
		for i = 1, 32 do if R() < .7 then lead[i] = scale[math.floor(R() * #scale) + 1] else lead[i] = false end end
		return { roots = roots, lead = lead, base = seed % 2 == 1 and 55 or 49 }
	end
	local function schedule()
		if not lv or not song then return end
		local spb = 60 / lv.bpm / 2
		while nextT < Snd.now() + .15 do
			local t, b = nextT, beat
			local bar = math.floor(b / 8) % 4
			local root = song.base * 2 ^ (song.roots[bar + 1] / 12)
			if save.music ~= false then
				if b % 2 == 0 then osc("sine", 150, t, .18, .9, 40) end
				hat(t, b % 2 == 1 and .12 or .05)
				if b % 4 == 2 then hat(t, .2) end
				osc("sawtooth", root, t, spb * .9, .09); osc("square", root * 2, t, spb * .5, .03)
				local n = song.lead[b % 32 + 1]
				if n and (math.floor(b / 32) % 2 == 1 or b % 3 == 0) then osc("triangle", root * 4 * 2 ^ (n / 12), t, spb * 1.6, .07) end
			end
			nextT += spb; beat += 1
		end
	end
	local function runTimer() mTok += 1; local my = mTok; task.spawn(function() while my == mTok do schedule(); task.wait(.04) end end) end
	local function startMusic() nextT = Snd.now() + .05; beat = 0; runTimer() end
	local function stopMusic() mTok += 1 end
	local sfx = { die = function() local t = Snd.now(); osc("sawtooth", 300, t, .35, .25, 40); hat(t, .4) end, win = function() local t = Snd.now(); for i, f in ipairs({ 523, 659, 784, 1047 }) do osc("triangle", f, t + (i - 1) * .12, .4, .15) end end }
	save.best = save.best or {}; save.prac = save.prac or {}; save.att = save.att or {}

	------------------------------------------------------------ the 16:9 stage
	local wrap = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -40) }, root)
	local stage = UI.new("Frame", { AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, 0), BackgroundColor3 = Color3.new(0, 0, 0), ClipsDescendants = true }, wrap)
	UI.corner(stage, 14)
	UI.label(root, "Practice mode drops checkpoints as you go, so you can learn a level bit by bit.", 13, { FontFace = UI.T, TextColor3 = rgb(170, 153, 153), AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -6), Size = UDim2.new(1, -24, 0, 20) })
	local SW, SH, TS = 960, 540, 49
	local bg = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) }, stage)
	local bgGrad = UI.new("UIGradient", { Rotation = 90 }, bg)
	local squares = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, stage)
	local sq = {}
	for i = 0, 13 do sq[i] = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = .88, BorderSizePixel = 0 }, squares) end
	local ceilF = UI.new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .65, BorderSizePixel = 0, Visible = false }, stage)
	local ceilLine = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = .3, BorderSizePixel = 0, Visible = false }, stage)
	local world = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, stage)
	local groundF = UI.new("Frame", { BorderSizePixel = 0, ZIndex = 2, ClipsDescendants = true }, stage)
	local groundLine = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = .15, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 2), ZIndex = 3 }, groundF)
	local gLines = {}
	for i = 0, 40 do gLines[i] = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = .88, BorderSizePixel = 0, ZIndex = 2 }, groundF) end
	local fx = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, stage)
	local attemptL = UI.label(fx, "", 40, { FontFace = UI.H, TextColor3 = UI.WHITE, TextTransparency = .15, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, Size = UDim2.fromOffset(600, 60), ZIndex = 3, TextWrapped = false })
	-- the player
	local cube = UI.new("Frame", { BackgroundColor3 = UI.WHITE, AnchorPoint = Vector2.new(.5, .5), ZIndex = 6 }, fx)
	local cubeStroke = UI.stroke(cube, rgb(17, 17, 17), 2)
	local cubeHead
	local ship = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), ZIndex = 6, Visible = false }, fx)
	local shipImg = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.JD and Art.id(Art.JD.ship) or "", ZIndex = 6 }, ship)
	local flame = UI.new("Frame", { BackgroundColor3 = UI.HI, BorderSizePixel = 0, ZIndex = 6, Rotation = 0 }, ship)
	local shipHead
	-- HUD
	local hud = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20 }, stage)
	local prog = UI.new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .55, Position = UDim2.fromScale(.3, .03), Size = UDim2.new(.4, 0, 0, 14), ZIndex = 20 }, hud)
	UI.corner(prog, 99); UI.stroke(prog, UI.WHITE, 2).Transparency = .4
	local progI = UI.new("Frame", { BackgroundColor3 = UI.WHITE, Size = UDim2.fromScale(0, 1), ZIndex = 21 }, prog); UI.corner(progI, 99)
	UI.new("UIGradient", { Color = ColorSequence.new(rgb(61, 220, 132), rgb(182, 255, 92)) }, progI)
	local pctL = UI.label(hud, "0%", 18, { FontFace = UI.H, TextColor3 = UI.WHITE, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromScale(.71, .025), Size = UDim2.fromOffset(80, 22), ZIndex = 20, TextStrokeTransparency = .2 })
	local pracL = UI.label(hud, "PRACTICE", 15, { TextColor3 = rgb(127, 217, 255), TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromScale(.02, .03), Size = UDim2.fromOffset(120, 20), ZIndex = 20, TextStrokeTransparency = .2 })
	local pauseBtn = UI.new("TextButton", { Text = "II", FontFace = UI.B, TextSize = 18, TextColor3 = UI.WHITE, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .6, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(.98, .025), Size = UDim2.fromOffset(46, 46), ZIndex = 21, Selectable = true }, hud)
	UI.corner(pauseBtn, 10); UI.stroke(pauseBtn, UI.WHITE, 2).Transparency = .4; UI.ring(pauseBtn, 10)
	local bubbleL = UI.label(stage, "", 20, { BackgroundTransparency = 0, BackgroundColor3 = UI.WHITE, TextColor3 = rgb(17, 17, 17), AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, .22), Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 22, Visible = false, TextWrapped = false })
	UI.corner(bubbleL, 12); UI.new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, bubbleL)
	-- buttons in the website's .pbtn style
	local function pbtn(parent, text, go)
		local b = UI.button(parent, text, { BackgroundColor3 = go and UI.RED or Color3.new(0, 0, 0), BackgroundTransparency = go and 0 or .5, TextSize = 17, Size = UDim2.fromOffset(0, 42), AutomaticSize = Enum.AutomaticSize.X, ZIndex = parent.ZIndex + 1 })
		b.Border.Color = go and rgb(255, 106, 127) or UI.WHITE; b.Border.Transparency = go and 0 or .65
		UI.new("UIPadding", { PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) }, b)
		return b
	end
	-- menu
	local menu = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 30 }, stage)
	local glow = UI.new("Frame", { BackgroundColor3 = rgb(255, 60, 100), BackgroundTransparency = .75, AnchorPoint = Vector2.new(.5, .3), Position = UDim2.fromScale(.5, .3), Size = UDim2.fromScale(1.2, 1.2), ZIndex = 30 }, menu)
	UI.new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.6, 1), NumberSequenceKeypoint.new(1, 1) }) }, glow); UI.corner(glow, 2000)
	local logo = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromScale(0, .03), Size = UDim2.new(1, 0, .16, 0), ZIndex = 31 }, menu)
	local function logoText(dy, col, stroke, z)
		local l = UI.label(logo, '<font color="#%s">JOHNNETRY</font> <font color="#%s">DASH</font>', 60, { RichText = true, FontFace = UI.H, TextScaled = true, Position = UDim2.new(0, 0, 0, dy), Size = UDim2.fromScale(1, 1), ZIndex = z, TextStrokeColor3 = rgb(26, 10, 32), TextStrokeTransparency = stroke and 0 or 1 })
		local a = col or "ffffff"; local b = col or "ffe14a"
		l.Text = ('<font color="#%s">JOHNNETRY</font> <font color="#%s">DASH</font>'):format(a, b)
		return l
	end
	logoText(10, "5a0815", false, 31); logoText(5, "c8102e", false, 32); logoText(0, nil, true, 33)
	local levels = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, .22), Size = UDim2.fromScale(.92, .56), ZIndex = 31 }, menu)
	UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(.02, 0), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, levels)
	local mbtns = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, .81), Size = UDim2.fromScale(1, .09), ZIndex = 31 }, menu)
	UI.list(mbtns, Enum.FillDirection.Horizontal, 12)
	local homeB = pbtn(mbtns, "Big John home"); homeB.Activated:Connect(function() ctx.back() end)
	UI.label(menu, UIS.TouchEnabled and "Tap or hold to jump. In flying parts, hold to go up." or "Tap, click or hold space (or Ⓐ) to jump. In flying parts, hold to go up.", 14, { FontFace = UI.TB, TextColor3 = UI.WHITE, TextTransparency = .25, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, .97), Size = UDim2.new(1, 0, 0, 18), ZIndex = 31 })
	local function card(name)
		local f = UI.new("Frame", { BackgroundColor3 = rgb(5, 2, 10), BackgroundTransparency = .22, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 40 }, stage)
		local col = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.new(1, -40, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 41 }, f)
		UI.list(col, Enum.FillDirection.Vertical, 14)
		local h2 = UI.label(col, name, 54, { FontFace = UI.H, TextColor3 = UI.WHITE, TextStrokeColor3 = rgb(26, 10, 32), TextStrokeTransparency = 0, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 62), ZIndex = 42 })
		local shadow = UI.label(h2, name, 54, { FontFace = UI.H, TextColor3 = UI.RED, Position = UDim2.fromOffset(0, 4), Size = UDim2.fromScale(1, 1), ZIndex = 41 })
		local p = UI.label(col, "", 20, { RichText = true, TextColor3 = UI.WHITE, LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 42 })
		local row = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3, ZIndex = 41 }, col)
		UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, Wraps = true, SortOrder = Enum.SortOrder.LayoutOrder }, row)
		return f, p, row
	end
	local pauseF, pInfo, pRow = card("Paused")
	local doneF, dInfo, dRow = card("LEVEL COMPLETE!")
	local function fit()
		local aw, ah = wrap.AbsoluteSize.X, wrap.AbsoluteSize.Y
		SW = math.min(aw, ah * 1.78, 1400); SH = SW * 9 / 16
		stage.Size = UDim2.fromOffset(SW, SH); TS = SH / 11
	end
	table.insert(conns, wrap:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)); fit()

	------------------------------------------------------------ game state
	local mode, L, S, hold, acc, attempt, jumps, practice, checkpoints, deadT, parts, rot, trail, paused, startedAt, cpTimer = "menu", nil, nil, false, 0, 1, 0, false, {}, 0, {}, 0, {}, false, 0, 0
	local objF, cpF, trailF, partF = {}, {}, {}, {}
	local function pct() return math.clamp(math.floor(S.x / L.endX * 100), 0, 100) end
	local bubbleN = 0
	local function bubble(t) bubbleL.Text = t; bubbleL.Visible = true; bubbleN += 1; local n = bubbleN; task.delay(1.4, function() if bubbleN == n then bubbleL.Visible = false end end) end
	local function newState() return { x = 0, y = 0, vy = 0, mode = "cube", ceil = 10, ground = true, dead = false, done = false, used = {}, padT = 0, t = 0 } end
	local function clone(s) local c = table.clone(s); c.used = table.clone(s.used) return c end
	local near = {}
	local function updateNear(x) near = {} for _, o in ipairs(L.objs) do if o.x + ((o.w and o.w > 0) and o.w or 1) > x - 2 and o.x < x + 3 then near[#near + 1] = o end end end
	local function step(s, h)
		if s.dead or s.done then return end
		local dt = P.DT; s.t += dt
		local px0, py0 = s.x, s.y
		for _, o in ipairs(near) do
			if o.t == "p" and ov(s.x + .1, s.x + .9, o.x + .1, o.x + .9) and ov(s.y, s.y + .5, o.y, o.y + .35) and s.padT <= 0 then s.vy = P.PAD; s.ground = false; s.padT = .1 end
			if o.t == "o" and h and not s.used[o.id] and ov(s.x, s.x + 1, o.x - .15, o.x + 1.15) and ov(s.y, s.y + 1, o.y - .15, o.y + 1.15) then s.used[o.id] = 1; s.vy = P.ORB; s.ground = false end
			if o.t == "portal" and s.x + 1 > o.x + .4 and px0 + 1 <= o.x + .4 + P.SPEED * dt + 1e-9 then s.mode = o.mode; s.ceil = (o.ceil and o.ceil > 0) and o.ceil or 10; if o.mode == "ship" then s.vy = math.min(s.vy, 4) end end
		end
		s.padT -= dt
		if s.mode == "cube" then if s.ground and h then s.vy = P.V0; s.ground = false end s.vy -= P.G * dt; if s.vy < -30 then s.vy = -30 end
		else s.vy += (h and P.SHIP_UP or -P.SHIP_G) * dt; s.vy = math.clamp(s.vy, -P.SHIP_MAX, P.SHIP_MAX) end
		s.x += P.SPEED * dt; s.y += s.vy * dt; s.ground = false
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
	local function heads()
		if cubeHead then cubeHead:Destroy() end
		if shipHead then shipHead:Destroy() end
		local d = TS * .9 / .64
		cubeHead = Art.head(cube, look, d, { Position = UDim2.fromOffset(TS / 2 - d / 2, TS / 2 - d * .636), ZIndex = 7 })
		local d2 = TS * .62 / .64
		shipHead = Art.head(ship, look, d2, { Position = UDim2.fromOffset(TS * 1.0 - TS * .05 - d2 / 2, TS * .5 - TS * .22 - d2 * .636), ZIndex = 7 })
	end
	local function buildWorld()
		world:ClearAllChildren(); objF = {}
		for _, o in ipairs(L.objs) do
			local f
			if o.t == "b" then
				f = UI.new("Frame", { BackgroundColor3 = rgb(10, 6, 16), BackgroundTransparency = .08, BorderSizePixel = 0, ZIndex = 3 }, world)
				UI.new("UIStroke", { Color = UI.WHITE, Transparency = .1, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
				for i = 1, o.w - 1 do UI.new("Frame", { Name = "V" .. i, BackgroundColor3 = UI.WHITE, BackgroundTransparency = .82, BorderSizePixel = 0, ZIndex = 3 }, f) end
				for j = 1, math.ceil(o.h) - 1 do UI.new("Frame", { Name = "H" .. j, BackgroundColor3 = UI.WHITE, BackgroundTransparency = .82, BorderSizePixel = 0, ZIndex = 3 }, f) end
			elseif o.t == "s" or o.t == "d" then
				f = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.JD and Art.id(Art.JD.spike) or "", Rotation = o.t == "d" and 180 or 0, ZIndex = 3 }, world)
				if not Art.JD then UI.label(f, o.t == "s" and "▲" or "▼", 30, { TextScaled = true, TextColor3 = UI.WHITE, Size = UDim2.fromScale(1, 1), ZIndex = 3 }) end
			elseif o.t == "p" then
				f = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Art.JD and Art.id(Art.JD.pad) or "", BackgroundColor3 = UI.HI, ZIndex = 3 }, world)
			elseif o.t == "o" then
				f = UI.new("Frame", { BackgroundTransparency = 1, ZIndex = 3 }, world)
				local ring = UI.new("Frame", { Name = "Ring", BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), ZIndex = 3 }, f); UI.corner(ring, 999)
				UI.new("UIStroke", { Color = UI.HI, Thickness = 4 }, ring)
				local fill = UI.new("Frame", { Name = "Fill", BackgroundColor3 = UI.HI, BackgroundTransparency = .45, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), ZIndex = 3 }, f); UI.corner(fill, 999)
			elseif o.t == "portal" then
				f = UI.new("Frame", { BackgroundTransparency = 1, ZIndex = 3 }, world); UI.corner(f, 999)
				UI.new("UIStroke", { Color = o.mode == "ship" and rgb(255, 79, 216) or rgb(61, 220, 132), Thickness = 6 }, f)
			elseif o.t == "end" then
				f = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = .75, BorderSizePixel = 0, ZIndex = 2 }, world)
			end
			if f then objF[o] = f end
		end
	end
	local function reset()
		S = newState(); rot = 0; deadT = 0; cpTimer = 0
		for _, q in ipairs(partF) do q:Destroy() end partF = {}; parts = {}; trail = {}
		if practice and #checkpoints > 0 then S = clone(checkpoints[#checkpoints].s) end
		updateNear(S.x)
	end
	local function play(i, prac)
		L = LEVELS[i]; L.i = i; L.id = IDS[i]; parse(L); practice = prac; attempt = 1; checkpoints = {}; jumps = 0; startedAt = os.clock()
		for _, c in ipairs(cpF) do c:Destroy() end cpF = {}
		menu.Visible = false; pauseF.Visible = false; doneF.Visible = false; hud.Visible = true; pracL.Visible = practice
		local m = MUS[L.id] or { 128, 3 }; lv = { bpm = m[1] }; song = makeSong(m[2])
		mode = "play"; paused = false; heads(); buildWorld(); reset(); startMusic()
	end
	local function die()
		S.dead = true; deadT = 0; sfx.die()
		save.att[L.id] = (save.att[L.id] or 0) + 1
		local p = pct()
		if practice then if p > (save.prac[L.id] or 0) then save.prac[L.id] = p end
		elseif p > (save.best[L.id] or 0) then save.best[L.id] = p; bubble("New best: " .. p .. "%")
		elseif math.random() < .3 then bubble(({ "Again.", "So close.", "Unlucky.", "Spikes are sharp.", "Big John believes in you. Kind of." })[math.random(5)]) end
		LS.set("bj_jd", save)
		for i = 1, 26 do table.insert(parts, { x = S.x + .5, y = S.y + .5, vx = (math.random() - .5) * 14, vy = (math.random() - .2) * 14, l = 1, c = math.random() < .5 and rgb(255, 61, 90) or UI.HI }) end
	end
	local menuUI
	local function win()
		mode = "done"; stopMusic(); sfx.win(); save.att[L.id] = (save.att[L.id] or 0) + 1
		if practice then save.prac[L.id] = 100 else save.best[L.id] = 100 end
		LS.set("bj_jd", save)
		doneF.Visible = true
		dInfo.Text = ("%s%s<br/>Attempts: %d · Jumps: %d · Time: %ds"):format(L.name, practice and " (practice)" or "", attempt, jumps, math.floor(os.clock() - startedAt))
	end
	local function toMenu() stopMusic(); mode = "menu"; hud.Visible = false; pauseF.Visible = false; doneF.Visible = false; menu.Visible = true; L = nil; world:ClearAllChildren(); menuUI() end
	local function togglePause()
		if mode ~= "play" then return end
		paused = not paused; pauseF.Visible = paused
		if paused then stopMusic() else nextT = Snd.now() + .05; runTimer() end
		pInfo.Text = ("%s · %d%% · Attempt %d"):format(L.name, pct(), attempt)
		if paused then ctx.select(pRow:FindFirstChildWhichIsA("TextButton")) end
	end
	local resume = pbtn(pRow, "Resume", true); resume.Activated:Connect(togglePause)
	pbtn(pRow, "Restart").Activated:Connect(function() play(L.i, practice) end)
	local pPrac = pbtn(pRow, "Practice mode"); pPrac.Activated:Connect(function() play(L.i, not practice) end)
	pbtn(pRow, "Menu").Activated:Connect(toMenu)
	pbtn(pRow, "Big John home").Activated:Connect(function() ctx.back() end)
	pbtn(dRow, "Play again", true).Activated:Connect(function() play(L.i, practice) end)
	pbtn(dRow, "Menu").Activated:Connect(toMenu)
	pbtn(dRow, "Big John home").Activated:Connect(function() ctx.back() end)
	pauseBtn.Activated:Connect(togglePause)
	table.insert(conns, pauseF:GetPropertyChangedSignal("Visible"):Connect(function() pPrac.Text = practice and "Normal mode" or "Practice mode" end))

	function menuUI()
		levels:ClearAllChildren()
		UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(.02, 0), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, levels)
		local first
		for i, l in ipairs(LEVELS) do
			local id = IDS[i]; local b, p = save.best[id] or 0, save.prac[id] or 0
			local c = UI.new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = UI.WHITE, Size = UDim2.fromScale(.3, 1), LayoutOrder = i, ZIndex = 31, Selectable = true }, levels)
			UI.corner(c, 16); local st = UI.stroke(c, UI.WHITE, 3); st.Transparency = .75; UI.ring(c, 16)
			UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(scale(l.col, .55), Color3.new(0, 0, 0)), Transparency = NumberSequence.new(.2, .45) }, c)
			c.MouseEnter:Connect(function() st.Transparency = 0 end); c.MouseLeave:Connect(function() st.Transparency = .75 end)
			c.SelectionGained:Connect(function() st.Transparency = 0 end); c.SelectionLost:Connect(function() st.Transparency = .75 end)
			local inner = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 32 }, c)
			UI.new("UIPadding", { PaddingTop = UDim.new(.06, 0), PaddingLeft = UDim.new(.06, 0), PaddingRight = UDim.new(.06, 0) }, inner)
			UI.list(inner, Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
			UI.label(inner, l.name, 24, { FontFace = UI.H, TextColor3 = UI.WHITE, LayoutOrder = 1, ZIndex = 33, TextScaled = true, Size = UDim2.new(1, 0, .12, 0) })
			UI.label(inner, l.diff .. (b >= 100 and " · done" or ""), 15, { TextColor3 = UI.WHITE, LayoutOrder = 2, ZIndex = 33, Size = UDim2.new(1, 0, .08, 0), TextScaled = true })
			local hf = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(.38, .3), LayoutOrder = 3, ZIndex = 33 }, inner)
			UI.new("UIAspectRatioConstraint", { AspectRatio = 1 }, hf)
			task.defer(function() local s = hf.AbsoluteSize.X; Art.icon(hf, { c = FACE[i] }, s, { ZIndex = 34 }) end)
			local function bar(order, val, label, a, z)
				local bf = UI.new("Frame", { BackgroundColor3 = UI.WHITE, BackgroundTransparency = .85, Size = UDim2.new(1, 0, .07, 0), LayoutOrder = order, ZIndex = 33 }, inner); UI.corner(bf, 99)
				local fi = UI.new("Frame", { BackgroundColor3 = UI.WHITE, Size = UDim2.fromScale(val / 100, 1), ZIndex = 34 }, bf); UI.corner(fi, 99)
				UI.new("UIGradient", { Color = ColorSequence.new(a, z) }, fi)
				UI.label(bf, label .. " " .. val .. "%", 12, { TextColor3 = UI.WHITE, TextStrokeTransparency = .5, Size = UDim2.fromScale(1, 1), ZIndex = 35, TextScaled = true })
			end
			bar(4, b, "Normal", rgb(61, 220, 132), rgb(182, 255, 92)); bar(5, p, "Practice", rgb(79, 195, 255), rgb(160, 228, 255))
			UI.label(inner, (save.att[id] or 0) .. " attempts", 12, { FontFace = UI.TB, TextColor3 = UI.WHITE, TextTransparency = .3, LayoutOrder = 6, ZIndex = 33, Size = UDim2.new(1, 0, .06, 0), TextScaled = true })
			c.Activated:Connect(function() play(i, false) end)
			first = first or c
		end
		ctx.select(first)
	end

	------------------------------------------------------------ loop
	local camY, tt = 0, 0
	local function stepParts(dt) for i = #parts, 1, -1 do local q = parts[i]; q.x += q.vx * dt; q.y += q.vy * dt; q.vy -= 30 * dt; q.l -= dt * 1.4; if q.l <= 0 then table.remove(parts, i) end end end
	local function update(dt)
		if mode ~= "play" or paused then return end
		if S.dead then deadT += dt; if deadT > .75 then attempt += 1; reset(); if not practice then startMusic() end end stepParts(dt) return end
		acc += dt; local n = 0
		while acc >= P.DT and n < 40 do
			local vy0 = S.vy; updateNear(S.x); step(S, hold); acc -= P.DT; n += 1
			if S.vy > vy0 + 5 and S.mode == "cube" then jumps += 1 end
			if S.dead then die() break end
			if S.done then win() break end
		end
		if acc > P.DT * 40 then acc = 0 end
		if practice and not S.dead then cpTimer += dt; if cpTimer > 2.5 and S.ground and S.mode == "cube" then cpTimer = 0; table.insert(checkpoints, { s = clone(S), x = S.x, y = S.y }) end end
		if S.mode == "cube" then
			if S.ground then local q = math.floor(rot / (math.pi / 2) + .5) * (math.pi / 2); rot += (q - rot) * math.min(1, dt * 20) else rot += dt * 7.2 end
		else rot = math.atan2(S.vy, P.SPEED) * .7 * -1 end
		table.insert(trail, { x = S.x + .5, y = S.y + .5 }); if #trail > 14 then table.remove(trail, 1) end
		stepParts(dt)
		progI.Size = UDim2.fromScale(pct() / 100, 1); pctL.Text = pct() .. "%"
	end
	local function draw(t)
		local col = L and L.col or { 200, 16, 46 }
		bgGrad.Color = ColorSequence.new(scale(col, .45), scale(col, .15))
		local camX = (S and L) and (S.x - 6) or t * P.SPEED * .5
		for i = 0, 13 do
			local size = TS * (1.2 + (i % 4) * .7)
			local px = ((i * 173 - camX * TS * .3) % (SW + 300) + SW + 300) % (SW + 300) - 150
			local py = SH * .1 + ((i * 97) % (SH * .55))
			sq[i].Position = UDim2.fromOffset(px, py); sq[i].Size = UDim2.fromOffset(size, size)
		end
		local target = 0
		if S and L then if S.mode == "ship" then target = math.max(0, (S.ceil - 10.2) / 2) else target = math.max(0, S.y - 5) end end
		camY += (target - camY) * .08
		local gy = SH - TS * 1.3 + camY * TS
		local function sx(x) return (x - camX) * TS end
		local function sy(y) return gy - y * TS end
		groundF.Position = UDim2.fromOffset(0, gy); groundF.Size = UDim2.new(1, 0, 0, math.max(0, SH - gy)); groundF.BackgroundColor3 = scale(col, .25)
		local gx0 = math.floor(camX)
		for i = 0, 40 do local x = gx0 + i * 2 gLines[i].Position = UDim2.fromOffset(sx(x), 0); gLines[i].Size = UDim2.new(0, 1, 1, 0) end
		if not L or not S then cube.Visible = false; ship.Visible = false; attemptL.Visible = false return end
		ceilF.Visible = S.mode == "ship"; ceilLine.Visible = S.mode == "ship"
		if S.mode == "ship" then ceilF.Size = UDim2.new(1, 0, 0, math.max(0, sy(S.ceil))); ceilLine.Position = UDim2.fromOffset(0, sy(S.ceil) - 2); ceilLine.Size = UDim2.new(1, 0, 0, 2) end
		for o, f in pairs(objF) do
			local vis = not (o.x > camX + SW / TS + 2 or o.x + ((o.w and o.w > 0) and o.w or 1) < camX - 1)
			f.Visible = vis
			if vis then
				if o.t == "b" then
					f.Position = UDim2.fromOffset(sx(o.x), sy(o.y + o.h)); f.Size = UDim2.fromOffset(o.w * TS, o.h * TS)
					for _, l in ipairs(f:GetChildren()) do
						local v = l.Name:match("^V(%d+)"); local hh = l.Name:match("^H(%d+)")
						if v then l.Position = UDim2.fromOffset(tonumber(v) * TS, 0); l.Size = UDim2.new(0, 1, 1, 0) end
						if hh then l.Position = UDim2.fromOffset(0, tonumber(hh) * TS); l.Size = UDim2.new(1, 0, 0, 1) end
					end
				elseif o.t == "s" then f.Position = UDim2.fromOffset(sx(o.x), sy(o.y) - TS); f.Size = UDim2.fromOffset(TS, TS)
				elseif o.t == "d" then f.Position = UDim2.fromOffset(sx(o.x), sy(o.y + 1)); f.Size = UDim2.fromOffset(TS, TS)
				elseif o.t == "p" then f.Position = UDim2.fromOffset(sx(o.x), sy(o.y) - TS * .5); f.Size = UDim2.fromOffset(TS, TS * .5)
				elseif o.t == "o" then
					local r = TS * (.36 + math.sin(t * 8) * .04); local used = S.used[o.id]
					f.Position = UDim2.fromOffset(sx(o.x + .5) - TS, sy(o.y + .5) - TS); f.Size = UDim2.fromOffset(TS * 2, TS * 2)
					f.Ring.Size = UDim2.fromOffset(r * 2, r * 2); f.Ring.UIStroke.Thickness = TS * .1; f.Ring.UIStroke.Transparency = used and .7 or 0
					f.Fill.Size = UDim2.fromOffset(r * 1.1, r * 1.1); f.Fill.BackgroundTransparency = used and .85 or .45
				elseif o.t == "portal" then
					local cy = sy(o.mode == "ship" and (o.ceil or 10) / 2 or 1.6); local ry = TS * (o.mode == "ship" and ((o.ceil or 10) / 2 - .3) or 1.6)
					f.Position = UDim2.fromOffset(sx(o.x + .5) - TS * .4, cy - ry); f.Size = UDim2.fromOffset(TS * .8, ry * 2); f.UIStroke.Thickness = TS * .16
				elseif o.t == "end" then f.Position = UDim2.fromOffset(sx(o.x), 0); f.Size = UDim2.fromOffset(4, gy) end
			end
		end
		for i, cp in ipairs(checkpoints) do
			local d = cpF[i] or UI.new("Frame", { BackgroundColor3 = rgb(61, 220, 132), BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), Rotation = 45, ZIndex = 4 }, fx)
			cpF[i] = d; d.Position = UDim2.fromOffset(sx(cp.x + .5), sy(cp.y + .5)); d.Size = UDim2.fromOffset(TS * .29, TS * .42)
		end
		for i = 1, 14 do
			local p = trail[i]; local f = trailF[i] or UI.new("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), BackgroundTransparency = .65, ZIndex = 5 }, fx); trailF[i] = f
			if p and not S.dead then local s = TS * .5 * i / #trail; f.Visible = true; f.BackgroundColor3 = rgb(col[1], col[2], col[3]); f.Position = UDim2.fromOffset(sx(p.x), sy(p.y)); f.Size = UDim2.fromOffset(s, s) else f.Visible = false end
		end
		local px, py = sx(S.x + .5), sy(S.y + .5)
		cube.Visible = not S.dead and S.mode == "cube"; ship.Visible = not S.dead and S.mode == "ship"
		cube.Position = UDim2.fromOffset(px, py); cube.Size = UDim2.fromOffset(TS, TS); cube.Rotation = math.deg(rot)
		ship.Position = UDim2.fromOffset(px, py); ship.Size = UDim2.fromOffset(TS * 2, TS); ship.Rotation = math.deg(rot)
		shipImg.Size = UDim2.fromOffset(TS * 2, TS); shipImg.Position = UDim2.fromOffset(0, -TS * .15)
		local fl = TS * (1.05 + math.random() * .25)
		flame.Position = UDim2.fromOffset(TS - fl, TS * .5 + TS * .3); flame.Size = UDim2.fromOffset(fl - TS * .75, TS * .16)
		for i = 1, 26 do
			local q = parts[i]; local f = partF[i] or UI.new("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), ZIndex = 6 }, fx); partF[i] = f
			if q then f.Visible = true; f.BackgroundColor3 = q.c; f.BackgroundTransparency = 1 - math.max(0, q.l); f.Position = UDim2.fromOffset(sx(q.x), sy(q.y)); f.Size = UDim2.fromOffset(TS * .24, TS * .24) else f.Visible = false end
		end
		attemptL.Visible = true; attemptL.Text = "Attempt " .. attempt; attemptL.TextSize = TS * .8; attemptL.Position = UDim2.fromOffset(sx(3), sy(4.6) - 60)
	end
	local lastTS = TS
	table.insert(conns, RunService.RenderStepped:Connect(function(dt)
		dt = math.min(.05, dt); tt += dt
		if TS ~= lastTS and L then lastTS = TS; heads() end
		update(dt); draw(tt)
	end))

	------------------------------------------------------------ input
	local function isJump(io) local k = io.KeyCode return k == Enum.KeyCode.Space or k == Enum.KeyCode.Up or k == Enum.KeyCode.W or k == Enum.KeyCode.ButtonA or k == Enum.KeyCode.ButtonR2 end
	table.insert(conns, UIS.InputBegan:Connect(function(io, gp)
		if io.KeyCode == Enum.KeyCode.Escape or io.KeyCode == Enum.KeyCode.P or io.KeyCode == Enum.KeyCode.ButtonStart then togglePause() return end
		if mode == "play" and not paused and isJump(io) then hold = true end
	end))
	table.insert(conns, UIS.InputEnded:Connect(function(io) if isJump(io) or io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then hold = false end end))
	stage.InputBegan:Connect(function(io) if (io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1) and mode == "play" and not paused then hold = true end end)
	menuUI()
	return function() stopMusic(); for _, c in ipairs(conns) do c:Disconnect() end end
end
