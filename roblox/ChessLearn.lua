-- Big John Chess: Teach me chess. The website's 19 lessons, from how each piece moves to forks and pins.
local L = {
	{ t = "The board", type = "text", fen = "start", text = "Chess is played on an 8 by 8 board. White always moves first, then you take turns.\n\nColumns are called <b>files</b> (a to h) and rows are called <b>ranks</b> (1 to 8), so every square has a name like <b>e4</b>.\n\nThe aim: <b>checkmate</b> the other king, so it is attacked and has no way to escape. You never actually take the king.\n\nBig John’s king has his face on it. Obviously.", task = "Have a look at the starting position, then press Next." },
	{ t = "The rook", type = "targets", fen = "k7/8/8/8/8/8/8/R6K w - - 0 1", text = "The <b>rook</b> moves in straight lines: up, down, left or right, as many squares as it likes. It can’t jump over pieces.\n\nIt’s worth about <b>5 points</b>.", task = "Move the rook to each green circle.", targets = { "a6", "f6", "f2" } },
	{ t = "The bishop", type = "targets", fen = "k7/8/8/8/8/8/8/2B4K w - - 0 1", text = "The <b>bishop</b> moves diagonally, any number of squares. Each bishop stays on one colour for the whole game.\n\nWorth about <b>3 points</b>.", task = "Move the bishop to each green circle.", targets = { "f4", "c7", "a5" } },
	{ t = "The queen", type = "targets", fen = "k7/8/8/8/8/8/8/3QK3 w - - 0 1", text = "The <b>queen</b> is a rook and a bishop combined: straight lines and diagonals. She is the strongest piece.\n\nWorth about <b>9 points</b>, so don’t give her away.", task = "Move the queen to each green circle.", targets = { "d5", "h1", "b7" } },
	{ t = "The knight", type = "targets", fen = "k7/8/8/8/8/8/8/6NK w - - 0 1", text = "The <b>knight</b> moves in an <b>L shape</b>: two squares one way, then one square to the side. It is the only piece that can <b>jump</b> over others.\n\nWorth about <b>3 points</b>.", task = "Hop the knight to each green circle.", targets = { "f3", "e5", "d7", "b6" } },
	{ t = "The king", type = "targets", fen = "k7/8/8/8/8/8/8/4K3 w - - 0 1", text = "The <b>king</b> moves one square in any direction. He can never move into check (a square that an enemy piece attacks).\n\nHe is priceless: lose him and you lose the game.", task = "Walk the king to each green circle.", targets = { "e2", "f3", "g4" } },
	{ t = "The pawn", type = "moves", fen = "4k3/8/8/3p4/8/8/4P3/4K3 w - - 0 1", text = "<b>Pawns</b> move forward one square, or <b>two squares on their first move</b>. They can’t move backwards.\n\nPawns <b>capture diagonally</b>, one square forward. Worth <b>1 point</b>.", task = "Push the e-pawn two squares, then capture the black pawn.", moves = { "e4", "Kd7", "exd5" } },
	{ t = "Capturing", type = "moves", fen = "4k3/8/8/2q5/8/8/8/2R1K3 w - - 0 1", text = "You <b>capture</b> by moving onto a square with an enemy piece. It is removed from the board.\n\nLook for pieces that are <b>undefended</b>: free points.", task = "Big John left his queen hanging. Take it.", moves = { "Rxc5" } },
	{ t = "Check", type = "check", fen = "4k3/8/8/8/8/8/8/R3K3 w - - 0 1", text = "When a king is attacked it is in <b>check</b>. The player in check must get out of it straight away by moving the king, blocking, or capturing the attacker.", task = "Put Big John’s king in check." },
	{ t = "Checkmate", type = "mate", fen = "6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1", text = "<b>Checkmate</b> is check with no escape. Game over.\n\nHere Big John’s own pawns trap his king on the back row. This is called a <b>back-rank mate</b>.", task = "Checkmate Big John in one move.", hint = "Your rook can reach the 8th rank." },
	{ t = "Queen and king mate", type = "mate", fen = "7k/Q7/6K1/8/8/8/8/8 w - - 0 1", text = "A queen with her king’s help can checkmate a lone king. The king guards the queen so she can sit right next to the enemy king.", task = "Find a checkmate in one.", hint = "Put the queen where your king protects her, or use the back rank." },
	{ t = "Stalemate", type = "mate", fen = "7k/5Q2/6K1/8/8/8/8/8 w - - 0 1", text = "If the player to move is <b>not</b> in check but has <b>no legal moves</b>, it’s <b>stalemate</b>: a draw. Careful when you’re winning.\n\nHere, a careless queen move leaves Big John with no moves and only a draw. Find the checkmate instead.", task = "Checkmate in one. Don’t stalemate him.", hint = "Qg7 is protected by your king." },
	{ t = "Castling", type = "any", fen = "r3k2r/pppppppp/8/8/8/8/PPPPPPPP/R3K2R w KQkq - 0 1", text = "<b>Castling</b> is a special move: the king moves two squares towards a rook, and the rook jumps to the other side of him. It keeps your king safe and brings your rook into play.\n\nYou can only castle if the king and that rook haven’t moved, the squares between are empty, and the king is not in check, passing through check or landing in check.", task = "Castle. Drag your king two squares towards a rook.", any = { "O-O", "O-O-O" } },
	{ t = "En passant", type = "moves", fen = "4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1", text = "<b>En passant</b> (French for “in passing”): if an enemy pawn moves two squares and lands right beside your pawn, you can capture it as if it had moved one square. You must do it on the very next move.\n\nBlack has just played d7 to d5.", task = "Capture the d5 pawn en passant.", moves = { "exd6" } },
	{ t = "Promotion", type = "moves", fen = "4k3/P7/8/8/8/8/8/4K3 w - - 0 1", text = "When a pawn reaches the far end of the board it <b>promotes</b>: it turns into a queen, rook, bishop or knight. Almost everyone picks a queen.", task = "Promote your pawn.", moves = { "a8=Q+" } },
	{ t = "Tactic: the fork", type = "moves", fen = "q3k3/8/8/1N6/8/8/8/4K3 w - - 0 1", text = "A <b>fork</b> is one piece attacking two at once. Knights are brilliant at it.", task = "Fork Big John’s king and queen with your knight, then take the queen.", moves = { "Nc7+", "Kd8", "Nxa8" }, hint = "Find the square where the knight attacks both e8 and a8." },
	{ t = "Tactic: the pin", type = "moves", fen = "4k3/8/8/4n3/8/8/8/R5K1 w - - 0 1", text = "A <b>pin</b> is when a piece can’t move because it would expose a more valuable piece behind it. If the piece behind is the king, the pinned piece can’t legally move at all.", task = "Pin the knight to Big John’s king.", moves = { "Re1" }, hint = "Line your rook up on the e-file." },
	{ t = "Opening tips", type = "any", fen = "start", text = "In the opening, try to:\n\n1. <b>Control the centre</b> with pawns (e4, d4).\n2. <b>Develop</b> knights and bishops early.\n3. <b>Castle</b> to keep your king safe.\n4. Don’t bring your queen out too early or move the same piece twice without a reason.", task = "Play a good first move.", any = { "e4", "d4", "Nf3", "c4" } },
	{ t = "Ready to play", type = "text", fen = "start", text = "That’s the basics. The best way to get better is to play lots of games and learn from your mistakes.\n\nStart against <b>Noob John (400)</b> and work your way up. Big John will tell you when you blunder.\n\nPlay Big John now", task = "You’ve finished the course." },
}
local OK = { "Nice.", "Correct.", "Good.", "There it is.", "Easy." }
local NO = { "Try again.", "Nope.", "Not that one.", "Have another look." }
local START = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
local function pick(a) return a[math.random(#a)] end

return function(pg, ctx, lib)
	local UI, LS = ctx.UI, ctx.LS
	local C, Board = lib.C, lib.Board
	local alive = true
	local i = math.min(LS.get("bj_learn_i", 0), #L - 1)
	local done = {}
	for _, j in ipairs(LS.get("bj_learn_done", {})) do done[j] = true end
	local g, step, solved = nil, 0, false

	local boardBox = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(560, 560), LayoutOrder = 1 }, pg.left)
	pg.setBoardHolder(boardBox)
	local board = Board.new(boardBox, UI)
	local lesson = UI.panel(pg.right, { LayoutOrder = 1 })
	local stepL = UI.text(lesson, "", 14)
	local titleL = UI.h(lesson, "", 26, { Size = UDim2.new(1, 0, 0, 32) })
	local textL = UI.text(lesson, "", 16, { TextColor3 = UI.INK })
	local taskL = UI.label(lesson, "", 16, { TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 0, BackgroundColor3 = UI.PANEL, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	UI.corner(taskL, 12); UI.stroke(taskL, UI.LINE2, 2); UI.pad(taskL, 10, 12)
	local sayRow = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48) }, lesson)
	UI.head(sayRow, "#c8102e", 44).Position = UDim2.fromOffset(0, 2)
	local sayL = UI.label(sayRow, "", 16, { TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(54, 0), Size = UDim2.new(1, -54, 1, 0) })
	local nav = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) }, lesson)
	UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalFlex = Enum.UIFlexAlignment.Fill, SortOrder = Enum.SortOrder.LayoutOrder }, nav)
	local prevB = UI.ghost(nav, "Back", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 1 })
	local resetB = UI.ghost(nav, "Reset", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 2 })
	local hintB = UI.ghost(nav, "Hint", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 3 })
	local nextB = UI.button(nav, "Next", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 4 })
	local tocP = UI.panel(pg.right, { LayoutOrder = 2 })
	UI.h(tocP, "Lessons", 20, { Size = UDim2.new(1, 0, 0, 26) })
	local bar = UI.new("Frame", { BackgroundColor3 = UI.LINE, Size = UDim2.new(1, 0, 0, 8) }, tocP); UI.corner(bar, 99)
	local barI = UI.new("Frame", { BackgroundColor3 = UI.ONLINE, Size = UDim2.fromScale(0, 1) }, bar); UI.corner(barI, 99)
	local toc = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, tocP)
	UI.list(toc, Enum.FillDirection.Vertical, 2, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local function setDisabled(b, d) b.Active = not d; b.AutoButtonColor = not d; b.TextTransparency = d and .5 or 0 end

	local function say(t, c) sayL.Text = t; sayL.TextColor3 = c == "ok" and UI.ONLINE or c == "no" and UI.RED or UI.INK end
	local function dests()
		local d = {}
		if solved then return d end
		for _, m in ipairs(g:legal()) do local f, t = C.sqName(m.f), C.sqName(m.t); d[f] = d[f] or {}; table.insert(d[f], t) end
		return d
	end
	local function fenOf(l) return l.fen == "start" and START or l.fen end
	local function sync()
		local m = g.moveList[#g.moveList]
		local l = L[i + 1]
		board.set({ game = g, lastMove = m and { m.from, m.to } or nil, check = g:inCheck() and (g:turn() == "w" and "white" or "black") or false, movable = (solved or l.type == "text") and nil or "white", dests = dests(), bj = "black" })
		if l.type == "targets" and not solved and l.targets[step + 1] then board.setShapes({ { orig = l.targets[step + 1], brush = "green" } }) else board.setShapes({}) end
	end
	local load
	local function drawToc()
		toc:ClearAllChildren(); UI.list(toc, Enum.FillDirection.Vertical, 2, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
		local n = 0
		for j, l in ipairs(L) do
			if done[j - 1] then n += 1 end
			local b = UI.new("TextButton", { Text = ("%d. %s"):format(j, l.t), FontFace = (j - 1 == i) and UI.B or UI.T, TextSize = 15, TextColor3 = done[j - 1] and UI.ONLINE or UI.INK, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = j, Selectable = true }, toc)
			UI.ring(b, 4)
			b.Activated:Connect(function() i = j - 1; load() end)
		end
		barI.Size = UDim2.fromScale(n / #L, 1)
	end
	local function finishLesson(quiet)
		solved = true; done[i] = true
		local list = {} for j in pairs(done) do table.insert(list, j) end LS.set("bj_learn_done", list)
		if not quiet then say(pick(OK) .. " Press Next.", "ok") end
		drawToc(); sync()
	end
	function load()
		local l = L[i + 1]
		g = C.new(fenOf(l)); step = 0; solved = false
		stepL.Text = ("Lesson %d of %d"):format(i + 1, #L); titleL.Text = l.t; textL.Text = l.text; taskL.Text = l.task
		say(""); setDisabled(prevB, i == 0); nextB.Text = i == #L - 1 and "Play Big John" or "Next"
		setDisabled(hintB, not (l.hint or l.type == "moves" or l.type == "targets" or l.type == "mate"))
		board.set({ orientation = "white", game = g })
		if l.type == "text" then finishLesson(true) end
		sync(); drawToc(); LS.set("bj_learn_i", i)
	end
	local function undoWrong() task.delay(.5, function() if alive then g:undo(); sync() end end) end
	board.onMove = function(from, to)
		local l = L[i + 1]
		local res = g:move({ from = from, to = to, promotion = "q" })
		if not res then sync() return end
		sync()
		if l.type == "targets" then
			if to == l.targets[step + 1] then
				step += 1
				local f = string.split(g:fen(), " "); f[2] = "w"; f[4] = "-"; g = C.new(table.concat(f, " "))
				if step >= #l.targets then finishLesson() else say(pick({ "Good.", "Next one.", "Keep going." }), "ok"); sync() end
			else say("Aim for the green circle.", "no"); undoWrong() end
			return
		end
		if l.type == "check" then if g:inCheck() then finishLesson() else say(pick(NO), "no"); undoWrong() end return end
		if l.type == "mate" then
			if g:isCheckmate() then finishLesson() elseif g:isStalemate() then say("Stalemate. That’s only a draw. Try again.", "no"); undoWrong() else say(pick(NO), "no"); undoWrong() end
			return
		end
		if l.type == "any" then
			if table.find(l.any, res.san) then finishLesson() else say(l.t == "Castling" and "That’s not castling. Move the king two squares." or "Legal, but not the best. Try a centre pawn or a knight.", "no"); undoWrong() end
			return
		end
		if l.type == "moves" then
			local want = l.moves[step + 1]
			if res.san == want or res.san:gsub("[+#]", "") == want:gsub("[+#]", "") then
				step += 1
				if step >= #l.moves then finishLesson() return end
				local reply = l.moves[step + 1]; say(pick({ "Good.", "Yes.", "Right." }), "ok")
				task.delay(.55, function() if not alive then return end g:move(reply); step += 1; sync(); if step >= #l.moves then finishLesson() end end)
			else say(pick(NO), "no"); undoWrong() end
		end
	end
	prevB.Activated:Connect(function() if i > 0 then i -= 1; load() end end)
	nextB.Activated:Connect(function() if i < #L - 1 then i += 1; load() else lib.openTab("play") end end)
	resetB.Activated:Connect(function() load() end)
	hintB.Activated:Connect(function()
		local l = L[i + 1]
		if l.type == "targets" then say("Move to " .. l.targets[step + 1] .. ".") return end
		if l.type == "moves" then local c = C.new(g:fen()); local m = c:move(l.moves[step + 1]); if m then board.setShapes({ { orig = m.from, dest = m.to, brush = "blue" } }) end say("Like this.") return end
		if l.hint then say(l.hint) end
	end)
	load()
	return function() alive = false; board.destroy() end
end
