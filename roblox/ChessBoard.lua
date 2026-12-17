-- The chess board, drawn like the website's (Chessground, brown theme, cburnett pieces): drag or tap to move, move dots,
-- last-move and check highlights, hint arrows, coordinates, and Big John's face on his king.
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local PIECES = { wbishop = 83135139989297, wking = 126376519717046, wknight = 92392073461721, wpawn = 96227805548645, wqueen = 85649517750674, wrook = 116956438650117,
	bbishop = 121890863929125, bking = 125139827900085, bknight = 104702645832212, bpawn = 138267972664621, bqueen = 117945378265558, brook = 84051691445002 }
local NAME = { p = "pawn", n = "knight", b = "bishop", r = "rook", q = "queen", k = "king" }
local LIGHT, DARK = Color3.fromRGB(240, 217, 181), Color3.fromRGB(192, 174, 145)
local B = {}
B.PIECES = PIECES
function B.pieceImage(color, t) return "rbxassetid://" .. PIECES[color .. NAME[t]] end

function B.new(parent, UI, opts)
	opts = opts or {}
	local Art = UI.Art
	local api = { orientation = "white", movable = nil, dests = {}, onMove = nil, selected = nil }
	local frame = UI.new("Frame", { BackgroundColor3 = LIGHT, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ClipsDescendants = false }, parent)
	UI.new("UIAspectRatioConstraint", { AspectRatio = 1 }, frame)
	local squares, hl, pieces, dots = {}, {}, {}, {}
	local shapeLayer = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6 }, frame)
	local pieceLayer = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3 }, frame)
	local function name(f, r) return string.char(97 + f) .. tostring(r + 1) end
	local function pos(sq)
		local f, r = sq:byte(1) - 97, tonumber(sq:sub(2, 2)) - 1
		if api.orientation == "white" then return f, 7 - r end
		return 7 - f, r
	end
	for f = 0, 7 do for r = 0, 7 do
		local sq = name(f, r)
		local s = UI.new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = ((f + r) % 2 == 0) and DARK or LIGHT, BorderSizePixel = 0, Size = UDim2.fromScale(.125, .125), ZIndex = 1, Selectable = true }, frame)
		UI.ring(s, 0)
		local h = UI.new("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, s)
		local dot = UI.new("Frame", { BackgroundColor3 = Color3.fromRGB(20, 85, 30), BackgroundTransparency = .5, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(.26, .26), Visible = false, ZIndex = 5 }, s)
		UI.corner(dot, 999)
		local ring = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 5 }, s); UI.corner(ring, 999)
		UI.new("UIStroke", { Color = Color3.fromRGB(20, 85, 0), Transparency = .7, Thickness = 5 }, ring)
		squares[sq] = s; hl[sq] = h; dots[sq] = { dot = dot, ring = ring }
	end end
	-- coordinates: ranks on the right edge, files along the bottom, like Chessground
	local coords = {}
	local function drawCoords()
		for _, c in ipairs(coords) do c:Destroy() end coords = {}
		for i = 0, 7 do
			local rankSq = api.orientation == "white" and name(7, i) or name(0, i)
			local fileSq = api.orientation == "white" and name(i, 0) or name(i, 7)
			local rl = UI.label(squares[rankSq], tostring(i + 1), 11, { FontFace = UI.TB, TextColor3 = squares[rankSq].BackgroundColor3 == LIGHT and Color3.fromRGB(150, 130, 105) or Color3.fromRGB(250, 245, 235), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 1), Size = UDim2.fromOffset(12, 12), ZIndex = 2, TextXAlignment = Enum.TextXAlignment.Right })
			local fl = UI.label(squares[fileSq], string.char(65 + i), 11, { FontFace = UI.TB, TextColor3 = squares[fileSq].BackgroundColor3 == LIGHT and Color3.fromRGB(150, 130, 105) or Color3.fromRGB(250, 245, 235), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 2, 1, -1), Size = UDim2.fromOffset(12, 12), ZIndex = 2, TextXAlignment = Enum.TextXAlignment.Left })
			coords[#coords + 1] = rl; coords[#coords + 1] = fl
		end
	end
	local function layoutSquares()
		for sq, s in pairs(squares) do local x, y = pos(sq); s.Position = UDim2.fromScale(x * .125, y * .125) end
		drawCoords()
	end
	layoutSquares()
	local state = { board = {}, last = nil, check = nil, bj = nil, myLook = nil }
	local function kingFace(img, color)
		img:ClearAllChildren()
		local who = (state.bj == color) and "bj" or ((state.myLook and state.myLook.c ~= "#c8102e" or (state.myLook and state.myLook.h ~= "none")) and "me" or nil)
		if who then
			img.ImageTransparency = 1
			local look = who == "bj" and { c = "#c8102e", h = "none" } or state.myLook
			local size = who == "bj" and .84 or .96
			local hf = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 1), Position = UDim2.fromScale(.5, who == "bj" and .93 or 1), Size = UDim2.fromScale(size / .64, size / .64), ZIndex = img.ZIndex }, img)
			Art.head(hf, look, 0, { Size = UDim2.fromScale(1, 1), ZIndex = img.ZIndex })
			for _, d in ipairs(hf:GetDescendants()) do if d:IsA("ImageLabel") then d.ZIndex = img.ZIndex end end
		else img.ImageTransparency = 0 end
	end
	local function placePiece(sq, p)
		local img = pieces[sq]
		if not p then if img then img:Destroy(); pieces[sq] = nil end return end
		local key = p.color .. p.type
		if img and img:GetAttribute("k") ~= key then img:Destroy(); img = nil end
		if not img then
			img = UI.new("ImageLabel", { BackgroundTransparency = 1, Image = B.pieceImage(p.color, p.type), Size = UDim2.fromScale(.125, .125), ZIndex = 3 }, pieceLayer)
			img:SetAttribute("k", key)
			pieces[sq] = img
		end
		if p.type == "k" then kingFace(img, p.color == "w" and "white" or "black") end
		local x, y = pos(sq); img.Position = UDim2.fromScale(x * .125, y * .125)
	end
	local function paintHighlights()
		for sq, h in pairs(hl) do
			local c, tr = nil, 1
			if state.last and (sq == state.last[1] or sq == state.last[2]) then c, tr = Color3.fromRGB(155, 199, 0), .59 end
			if api.selected == sq then c, tr = Color3.fromRGB(20, 85, 30), .5 end
			h.BackgroundColor3 = c or Color3.new(); h.BackgroundTransparency = tr
			h:ClearAllChildren()
		end
		if state.check then
			for sq, p in pairs(state.board) do
				if p and p.type == "k" and ((p.color == "w") == (state.check == "white")) then
					local g = UI.new("Frame", { BackgroundColor3 = Color3.fromRGB(255, 0, 0), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(1.1, 1.1), ZIndex = 2 }, hl[sq]); UI.corner(g, 999)
					UI.new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.5, .3), NumberSequenceKeypoint.new(1, 1) }), Rotation = 0 }, g)
				end
			end
		end
		for sq, d in pairs(dots) do
			local on = api.selected and api.dests[api.selected] and table.find(api.dests[api.selected], sq) ~= nil
			d.dot.Visible = on and not state.board[sq]; d.ring.Visible = on and state.board[sq] ~= nil
		end
	end
	-- set the position. game is a ChessCore game; animates the last move
	function api.set(o)
		if o.orientation and o.orientation ~= api.orientation then api.orientation = o.orientation; layoutSquares() end
		if o.bj ~= nil then state.bj = o.bj end
		if o.myLook then state.myLook = o.myLook end
		local board = {}
		if o.game then for _, row in ipairs(o.game:board()) do for _, p in ipairs(row) do if p then board[p.square] = p end end end end
		local anim = o.lastMove and (not state.last or state.last[1] ~= o.lastMove[1] or state.last[2] ~= o.lastMove[2]) and o.animate ~= false
		state.board = board; state.last = o.lastMove; state.check = o.check
		for sq, img in pairs(pieces) do if not board[sq] then img:Destroy(); pieces[sq] = nil end end
		for sq, p in pairs(board) do placePiece(sq, p) end
		if anim and pieces[o.lastMove[2]] then
			local img = pieces[o.lastMove[2]]; local x, y = pos(o.lastMove[1]); local tx, ty = pos(o.lastMove[2])
			img.Position = UDim2.fromScale(x * .125, y * .125); img.ZIndex = 8
			for _, d in ipairs(img:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 8 end end
			local tw = TweenService:Create(img, TweenInfo.new(.22, Enum.EasingStyle.Quad), { Position = UDim2.fromScale(tx * .125, ty * .125) }); tw:Play()
			tw.Completed:Connect(function() img.ZIndex = 3; for _, d in ipairs(img:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 3 end end end)
		end
		api.movable = o.movable; api.dests = o.dests or {}
		if api.selected and not (api.dests[api.selected]) then api.selected = nil end
		paintHighlights()
	end
	function api.toggleOrientation() api.orientation = api.orientation == "white" and "black" or "white"; layoutSquares(); for sq, p in pairs(state.board) do placePiece(sq, p) end paintHighlights() end
	-- hint arrows: {orig, dest, brush}
	function api.setShapes(list)
		shapeLayer:ClearAllChildren()
		for _, s in ipairs(list or {}) do
			local ax, ay = pos(s.orig)
			if not s.dest then -- a circle on one square (lesson targets)
				local ring = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromScale(ax * .125 + .006, ay * .125 + .006), Size = UDim2.fromScale(.113, .113), ZIndex = 6 }, shapeLayer)
				UI.corner(ring, 999); UI.new("UIStroke", { Color = Color3.fromRGB(21, 120, 27), Transparency = .3, Thickness = 4 }, ring)
				continue
			end
			local bx, by = pos(s.dest)
			local x1, y1, x2, y2 = (ax + .5) * .125, (ay + .5) * .125, (bx + .5) * .125, (by + .5) * .125
			local col = s.brush == "green" and Color3.fromRGB(21, 120, 27) or s.brush == "blue" and Color3.fromRGB(0, 48, 136) or Color3.fromRGB(136, 32, 32)
			local holder = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6 }, shapeLayer)
			local function draw()
				local W = frame.AbsoluteSize.X; if W <= 0 then return end
				holder:ClearAllChildren()
				local px1, py1, px2, py2 = x1 * W, y1 * W, x2 * W, y2 * W
				local len = math.sqrt((px2 - px1) ^ 2 + (py2 - py1) ^ 2) - W * .04
				local ang = math.deg(math.atan2(py2 - py1, px2 - px1))
				local ca, sa = math.cos(math.rad(ang)), math.sin(math.rad(ang))
				UI.new("Frame", { BackgroundColor3 = col, BackgroundTransparency = .35, BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(px1 + ca * len / 2, py1 + sa * len / 2), Size = UDim2.fromOffset(len, W * .019), Rotation = ang, ZIndex = 6 }, holder)
				local head = UI.new("Frame", { BackgroundColor3 = col, BackgroundTransparency = .35, BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(px2 - math.cos(math.rad(ang)) * W * .03, py2 - math.sin(math.rad(ang)) * W * .03), Size = UDim2.fromOffset(W * .045, W * .045), Rotation = ang + 45, ZIndex = 6 }, holder)
			end
			draw(); holder:SetAttribute("draw", true)
			frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if holder.Parent then draw() end end)
		end
	end
	-- input: tap a piece then a square, or drag it there
	local drag = nil
	local function canMove(sq) local p = state.board[sq] return api.movable and p and ((p.color == "w") == (api.movable == "white")) and api.dests[sq] ~= nil end
	local function tryMove(from, to)
		if api.dests[from] and table.find(api.dests[from], to) then api.selected = nil; paintHighlights(); if api.onMove then api.onMove(from, to) end return true end
		return false
	end
	local function squareAt(p)
		local a, s = frame.AbsolutePosition, frame.AbsoluteSize
		local x, y = math.floor((p.X - a.X) / s.X * 8), math.floor((p.Y - a.Y) / s.Y * 8)
		if x < 0 or x > 7 or y < 0 or y > 7 then return nil end
		if api.orientation == "white" then return name(x, 7 - y) end
		return name(7 - x, y)
	end
	for sq, s in pairs(squares) do
		s.Activated:Connect(function()
			if drag or os.clock() - (api._dragEnd or 0) < .15 then return end
			if api.selected and api.selected ~= sq and tryMove(api.selected, sq) then return end
			if canMove(sq) then api.selected = (api.selected == sq) and nil or sq else api.selected = nil end
			paintHighlights()
		end)
		s.InputBegan:Connect(function(io)
			if io.UserInputType ~= Enum.UserInputType.MouseButton1 and io.UserInputType ~= Enum.UserInputType.Touch then return end
			if not canMove(sq) then return end
			local img = pieces[sq]; if not img then return end
			drag = { from = sq, img = img, start = io.Position, moved = false }
			api.selected = sq; paintHighlights()
		end)
	end
	local inputConn = UIS.InputChanged:Connect(function(io)
		if not drag then return end
		if io.UserInputType ~= Enum.UserInputType.MouseMovement and io.UserInputType ~= Enum.UserInputType.Touch then return end
		local p = io.Position
		if (Vector2.new(p.X, p.Y) - Vector2.new(drag.start.X, drag.start.Y)).Magnitude > 6 then drag.moved = true end
		if drag.moved then
			local a, s = frame.AbsolutePosition, frame.AbsoluteSize
			drag.img.ZIndex = 11; for _, d in ipairs(drag.img:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 11 end end
			drag.img.Position = UDim2.fromScale((p.X - a.X) / s.X - .0625, (p.Y - a.Y) / s.Y - .0625)
		end
	end)
	local endConn = UIS.InputEnded:Connect(function(io)
		if not drag then return end
		if io.UserInputType ~= Enum.UserInputType.MouseButton1 and io.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = drag; drag = nil
		d.img.ZIndex = 3; for _, x in ipairs(d.img:GetDescendants()) do if x:IsA("GuiObject") then x.ZIndex = 3 end end
		local x, y = pos(d.from); d.img.Position = UDim2.fromScale(x * .125, y * .125)
		if d.moved then api._dragEnd = os.clock() end
		if d.moved then local to = squareAt(io.Position); if to and to ~= d.from then tryMove(d.from, to) end end
	end)
	function api.destroy() inputConn:Disconnect(); endConn:Disconnect(); frame:Destroy() end
	api.frame = frame
	api.squares = squares
	return api
end
return B
