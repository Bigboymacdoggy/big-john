-- Big John Chess: Find someone. Rated games against other players in the server: Find someone (quick match),
-- a code for a specific friend, or challenge someone from the online list. Quick messages, draw offers, rematches.
local Players = game:GetService("Players")
local QUICK = { "Good luck", "Nice move", "Oops", "Hurry up", "Good game", "Rematch?" }

return function(pg, ctx, lib)
	local UI, LS, Art = ctx.UI, ctx.LS, ctx.UI.Art
	local C, Board, select = lib.C, lib.Board, lib.select
	local Online = ctx.online()
	local alive = true
	local prof = LS.get("bj_profile", { elo = 800, games = 0, w = 0, l = 0, d = 0 })
	local visible = LS.get("bj_chess_visible", true)
	local myName = Players.LocalPlayer.DisplayName
	local game, me, over, sess, opp, rated, want = C.new(), "white", false, nil, { name = "Opponent", elo = 800 }, false, { me = false, them = false }
	local searching, t0 = false, 0
	Online.hello("chess", { elo = prof.elo, hidden = not visible })

	-- left: names and the board
	local function whoRow(order)
		local r = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = order }, pg.left)
		UI.list(r, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Left)
		local dot = UI.new("Frame", { BackgroundColor3 = UI.LINE2, Size = UDim2.fromOffset(10, 10), LayoutOrder = 1 }, r); UI.corner(dot, 5)
		local nm = UI.label(r, "", 16, { Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, TextWrapped = false })
		local extra = UI.label(r, "", 14, { FontFace = UI.T, TextColor3 = UI.MUT, Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 3, TextWrapped = false })
		return dot, nm, extra
	end
	local themDot, themName = whoRow(1)
	themName.Text = "Opponent"
	local boardBox = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(560, 560), LayoutOrder = 2 }, pg.left)
	pg.setBoardHolder(boardBox)
	local meDot, meName, myColL = whoRow(3)
	meDot.BackgroundColor3 = UI.ONLINE; meName.Text = "You"
	local board = Board.new(boardBox, UI)
	local promo = UI.new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .45, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20 }, boardBox)

	-- right: panels
	local prP = UI.panel(pg.right, { LayoutOrder = 1 })
	UI.h(prP, "Your player", 20, { Size = UDim2.new(1, 0, 0, 26) })
	local prName = UI.label(prP, myName, 20, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 28) })
	local prElo = UI.text(prP, "", 14)
	local function showProfile() prElo.Text = ("<b><font size=\"18\" color=\"#1d1416\">%d</font></b> Elo · %d won · %d lost · %d drawn"):format(prof.elo, prof.w, prof.l, prof.d) end
	showProfile()
	UI.text(prP, "Your Roblox display name is your chess name. Everyone starts at 800 Elo.", 13)

	local lobby = UI.panel(pg.right, { LayoutOrder = 2, ZIndex = 5 })
	UI.h(lobby, "Find someone", 22, { Size = UDim2.new(1, 0, 0, 28) })
	UI.text(lobby, "Big John looks for anyone in this server who’s also searching and pairs you up.", 14)
	local findB = UI.button(lobby, "Find someone", { Size = UDim2.new(1, 0, 0, 56), TextSize = 18 })
	local srch = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false }, lobby)
	UI.list(srch, Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local findStatus = UI.label(srch, "Searching…", 16, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 24) })
	local findCount = UI.text(srch, "", 14)
	local cancelB = UI.ghost(srch, "Stop searching", { Size = UDim2.fromOffset(170, 44) })
	-- a friend with a code
	UI.label(lobby, "Play a specific friend with a code", 15, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 30) })
	UI.text(lobby, "You play", 14)
	local _, colGet = select(UI, lobby, { { "random", "Random" }, { "white", "White" }, { "black", "Black" } }, "random", function() end)
	local createB = UI.ghost(lobby, "Create game", { Size = UDim2.new(1, 0, 0, 44) })
	local hosting = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false }, lobby)
	UI.list(hosting, Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	UI.label(hosting, "Tell your friend this code:", 15, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 22) })
	local codeL = UI.label(hosting, "······", 34, { FontFace = UI.H, BackgroundTransparency = 0, BackgroundColor3 = UI.PANEL, Size = UDim2.new(1, 0, 0, 56) })
	UI.corner(codeL, 12); UI.stroke(codeL, UI.LINE2, 2)
	local hostStatus = UI.text(hosting, "Waiting for your friend to join… They need to be in this Roblox server.", 14)
	UI.text(lobby, "Got a code?", 14)
	local jrow = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) }, lobby)
	local joinBox = UI.new("TextBox", { Text = "", PlaceholderText = "e.g. K7Q2MX", FontFace = UI.B, TextSize = 16, TextColor3 = UI.INK, BackgroundColor3 = UI.PANEL, Size = UDim2.new(1, -96, 1, 0), ClearTextOnFocus = false }, jrow)
	UI.corner(joinBox, 12); UI.stroke(joinBox, UI.LINE2, 2)
	local joinB = UI.button(jrow, "Join", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(88, 44) })
	local joinStatus = UI.text(lobby, "", 14)

	local onP = UI.panel(pg.right, { LayoutOrder = 3 })
	UI.h(onP, "Players online", 20, { Size = UDim2.new(1, 0, 0, 26) })
	UI.text(onP, "Anyone in this server playing Big John Chess right now. Challenge someone and they get a pop-up to accept.", 14)
	local plist = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, onP)
	UI.list(plist, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local chalStatus = UI.label(onP, "", 15, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false })
	local chalCancel = UI.ghost(onP, "Cancel challenge", { Size = UDim2.fromOffset(170, 44), Visible = false })
	local showRow = UI.new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), Selectable = true }, onP)
	local box = UI.new("Frame", { BackgroundColor3 = UI.PANEL, Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(0, 4) }, showRow); UI.corner(box, 5); UI.stroke(box, UI.LINE2, 2)
	local tick = UI.label(box, "✓", 15, { TextColor3 = UI.RED, Size = UDim2.fromScale(1, 1) })
	UI.label(showRow, "Show me as online so people can challenge me", 14, { FontFace = UI.T, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -28, 1, 0) })
	local function drawTick() tick.Visible = visible end
	drawTick()
	showRow.Activated:Connect(function() visible = not visible; LS.set("bj_chess_visible", visible); drawTick(); Online.hello("chess", { elo = prof.elo, hidden = not visible }) end)

	local gp = UI.panel(pg.right, { LayoutOrder = 0, Visible = false })
	local status = UI.label(gp, "", 16, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	local toastL = UI.text(gp, "", 14, { TextColor3 = UI.INK })
	local msgs = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, gp)
	UI.new("UIGridLayout", { CellSize = UDim2.new(.333, -6, 0, 34), CellPadding = UDim2.fromOffset(6, 6) }, msgs)
	local r1 = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) }, gp)
	UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalFlex = Enum.UIFlexAlignment.Fill, SortOrder = Enum.SortOrder.LayoutOrder }, r1)
	local drawB = UI.ghost(r1, "Offer draw", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 1 })
	local resignB = UI.ghost(r1, "Resign", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 2 })
	local flipB = UI.ghost(r1, "Flip", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 3 })
	local drawAsk = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44), Visible = false }, gp)
	UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalFlex = Enum.UIFlexAlignment.Fill }, drawAsk)
	local drawYes = UI.button(drawAsk, "Accept draw", { Size = UDim2.new(0, 10, 1, 0) })
	local drawNo = UI.ghost(drawAsk, "Decline", { Size = UDim2.new(0, 10, 1, 0) })
	local again = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44), Visible = false }, gp)
	UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalFlex = Enum.UIFlexAlignment.Fill }, again)
	local rematchB = UI.button(again, "Rematch", { Size = UDim2.new(0, 10, 1, 0) })
	local newOppB = UI.ghost(again, "Find someone new", { Size = UDim2.new(0, 10, 1, 0) })
	local movesL = UI.text(gp, "", 14, { FontFace = Font.new("rbxasset://fonts/families/RobotoMono.json"), TextColor3 = UI.INK })
	UI.text(pg.right, "Matchmaking and moves go through the Roblox server. Your name, rating and online status are visible to other players in this server, and moves are shared with your opponent; nothing else.", 13, { LayoutOrder = 5 })

	------------------------------------------------------------ playing
	local function colour() return game:turn() == "w" and "white" or "black" end
	local function dests()
		local d = {}
		if over or not sess or colour() ~= me then return d end
		for _, m in ipairs(game:legal()) do local f, t = C.sqName(m.f), C.sqName(m.t); d[f] = d[f] or {}; table.insert(d[f], t) end
		return d
	end
	local function toast(t) toastL.Text = t end
	local function render()
		local m = game.moveList[#game.moveList]
		board.set({ game = game, lastMove = m and { m.from, m.to } or nil, check = game:inCheck() and colour() or false, movable = me, dests = dests(), myLook = ctx.look() })
		local h = game:history(); local lines = {}
		for i = 1, #h, 2 do lines[#lines + 1] = ("%d. %s %s"):format((i + 1) // 2, h[i], h[i + 1] or "") end
		movesL.Text = table.concat(lines, "   ")
		if not over then status.Text = not sess and "Friend disconnected" or (colour() == me and "Your move" or "Their move") end
	end
	local function eloUpdate(score)
		local exp = 1 / (1 + 10 ^ ((opp.elo - prof.elo) / 400)); local K = prof.games < 20 and 40 or 24
		local before = prof.elo; prof.elo = math.max(100, math.floor(prof.elo + K * (score - exp) + .5)); prof.games += 1
		if score == 1 then prof.w += 1 elseif score == 0 then prof.l += 1 else prof.d += 1 end
		LS.set("bj_profile", prof); showProfile(); return prof.elo - before
	end
	local function finish(text, score)
		over = true; Online.send({ t = "status", status = "free" })
		local t = text
		if rated and score ~= nil then local d = eloUpdate(score); t ..= (" Your rating: %d (%s%d)."):format(prof.elo, d >= 0 and "+" or "", d); rated = false end
		status.Text = t; again.Visible = true; drawAsk.Visible = false; render()
	end
	local function checkEnd()
		if not game:isGameOver() then return end
		if game:isCheckmate() then finish(colour() == me and "Checkmate. You lost. Good game." or "Checkmate! You win.", colour() == me and 0 or 1)
		else finish("Draw (" .. (game:isStalemate() and "stalemate" or game:isThreefold() and "repetition" or game:isInsufficient() and "not enough pieces" or "fifty-move rule") .. ").", .5) end
	end
	local function send(o) if sess then sess.send(o) end end
	local function startGame(myColour)
		Online.send({ t = "status", status = "playing" })
		me = myColour; game = C.new(); over = false; want = { me = false, them = false }; rated = true
		prP.Visible = false; lobby.Visible = false; onP.Visible = false; gp.Visible = true; again.Visible = false; drawAsk.Visible = false; toast("")
		themName.Text = ("%s (%d)"):format(opp.name, opp.elo); meName.Text = ("%s (%d)"):format(myName, prof.elo); myColL.Text = "(" .. me .. ")"
		meDot.BackgroundColor3 = UI.ONLINE; themDot.BackgroundColor3 = UI.ONLINE
		board.set({ orientation = me, game = game }); render()
		task.defer(function() for _, s in pairs(board.squares) do ctx.select(s) break end end)
	end
	local function onMsg(d)
		if type(d) ~= "table" or type(d.t) ~= "string" then return end
		if d.t == "move" then
			if d.ply == #game.moveList then game:move({ from = d.from_, to = d.to_, promotion = d.promotion }); toast(""); render(); checkEnd()
			elseif type(d.moves) == "table" and #d.moves > #game.moveList then local g = C.new() for _, s in ipairs(d.moves) do g:move(s) end game = g; render(); checkEnd() end
		elseif d.t == "resign" then finish("They resigned. You win!", 1)
		elseif d.t == "drawOffer" and not over then drawAsk.Visible = true; toast("Your opponent offers a draw.")
		elseif d.t == "drawYes" then finish("Draw agreed.", .5)
		elseif d.t == "drawNo" then toast("Draw declined.")
		elseif d.t == "msg" and table.find(QUICK, d.m) then toast(opp.name .. ": " .. d.m)
		elseif d.t == "rematch" then want.them = true; if want.me then startGame(me == "white" and "black" or "white") else toast("Your opponent wants a rematch.") end end
	end
	local function go(info)
		if sess and not over then return end
		if sess then sess.close() end
		searching = false; srch.Visible = false; findB.Active = true; findB.TextTransparency = 0
		opp = { name = info.opp.name, elo = info.opp.elo or 800 }
		sess = Online.session(info, { onMsg = onMsg, onLeft = function() themDot.BackgroundColor3 = UI.LINE2; toast("Your opponent left the game."); if not over then finish("Your opponent left.", #game.moveList >= 2 and 1 or nil) end sess = nil; render() end })
		Online.pending = nil
		startGame(info.iFirst and "white" or "black")
		toast(opp.name .. " is here. " .. (me == "white" and "Your move." or "They move first."))
	end
	Online.mounted = { kind = "chess", go = go }
	for i, q in ipairs(QUICK) do local b = UI.ghost(msgs, q, { TextSize = 13, LayoutOrder = i }); b.Activated:Connect(function() send({ t = "msg", m = q }); toast("You: " .. q) end) end
	local function play(from, to, promotion)
		local res = game:move({ from = from, to = to, promotion = promotion })
		if not res then render() return end
		send({ t = "move", from_ = from, to_ = to, promotion = promotion, ply = #game.moveList - 1, moves = game:history() })
		render(); checkEnd()
	end
	board.onMove = function(from, to)
		local p = game:get(from)
		if p and p.type == "p" and (to:sub(2) == "8" or to:sub(2) == "1") then
			promo:ClearAllChildren(); UI.list(promo, Enum.FillDirection.Horizontal, 8)
			for i, t in ipairs({ "q", "r", "b", "n" }) do
				local b = UI.new("ImageButton", { Image = Board.pieceImage(me:sub(1, 1), t), BackgroundColor3 = UI.WHITE, Size = UDim2.fromOffset(64, 64), LayoutOrder = i, ZIndex = 21 }, promo); UI.corner(b, 12)
				b.Activated:Connect(function() promo.Visible = false; play(from, to, t) end)
			end
			promo.Visible = true return
		end
		play(from, to)
	end
	drawB.Activated:Connect(function() if over or not sess then return end send({ t = "drawOffer" }); toast("Draw offered.") end)
	drawYes.Activated:Connect(function() send({ t = "drawYes" }); finish("Draw agreed.", .5) end)
	drawNo.Activated:Connect(function() send({ t = "drawNo" }); drawAsk.Visible = false end)
	resignB.Activated:Connect(function() if over or not sess then return end send({ t = "resign" }); finish("You resigned.", 0) end)
	flipB.Activated:Connect(function() board.toggleOrientation() end)
	rematchB.Activated:Connect(function() if not sess then return end want.me = true; send({ t = "rematch" }); if want.them then startGame(me == "white" and "black" or "white") else toast("Rematch asked. Waiting…") end end)
	newOppB.Activated:Connect(function()
		if sess then sess.close(); sess = nil end
		gp.Visible = false; prP.Visible = true; lobby.Visible = true; onP.Visible = true; game = C.new(); over = false; themName.Text = "Opponent"; meName.Text = "You"; render()
		Online.send({ t = "status", status = "free" })
	end)

	------------------------------------------------------------ lobby
	local function stopFind() searching = false; Online.send({ t = "stop" }); findB.Active = true; findB.TextTransparency = 0; srch.Visible = false end
	findB.Activated:Connect(function()
		if searching then return end
		searching = true; t0 = os.clock(); Online.send({ t = "find", kind = "chess" })
		findB.Active = false; findB.TextTransparency = .5; srch.Visible = true
		task.spawn(function()
			while searching and alive do
				local n = 0 for _, p in ipairs(Online.players) do if p.status == "searching" and p.game == "chess" then n += 1 end end
				findCount.Text = n > 0 and ("%d other player%s searching right now."):format(n, n > 1 and "s" or "") or "Nobody else is searching yet. Keep this open, or invite a friend to the game."
				findStatus.Text = ("Searching for an opponent… %ds"):format(math.floor(os.clock() - t0))
				task.wait(1)
			end
		end)
	end)
	cancelB.Activated:Connect(stopFind)
	createB.Activated:Connect(function() Online.send({ t = "host", kind = "chess", col = colGet() }); hosting.Visible = true; codeL.Text = "······" end)
	joinB.Activated:Connect(function()
		local c = joinBox.Text:upper():gsub("[^A-Z0-9]", "")
		if #c ~= 6 then joinStatus.Text = "Codes are 6 letters and numbers." return end
		joinStatus.Text = "Connecting…"; Online.send({ t = "joinCode", code = c })
	end)
	local chBtns = {}
	local function renderOnline()
		plist:ClearAllChildren(); UI.list(plist, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top); chBtns = {}
		local list = {}
		for _, p in ipairs(Online.players) do if p.game == "chess" then table.insert(list, p) end end
		local function empty(t) local e = UI.text(plist, t, 14, { BackgroundTransparency = 0, BackgroundColor3 = UI.PANEL }); UI.corner(e, 12); UI.pad(e, 9, 10); UI.stroke(e, UI.LINE2, 2) end
		if not visible then empty("You’re hidden. Tick the box below to see and challenge people.") return end
		if #list == 0 then empty("Nobody else is on Big John Chess right now.") return end
		for _, p in ipairs(list) do
			local li = UI.new("Frame", { BackgroundColor3 = UI.PANEL, Size = UDim2.new(1, 0, 0, 46) }, plist)
			UI.corner(li, 12); UI.stroke(li, UI.LINE2, 2)
			local dot = UI.new("Frame", { BackgroundColor3 = p.status == "playing" and Color3.fromRGB(217, 165, 32) or UI.ONLINE, Size = UDim2.fromOffset(9, 9), Position = UDim2.new(0, 10, .5, -4) }, li); UI.corner(dot, 5)
			UI.label(li, ('%s <font color="#6b5a5d">(%d)</font>'):format(p.name, p.elo or 800), 15, { RichText = true, FontFace = UI.TB, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -210, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
			UI.label(li, p.status == "playing" and "in a game" or p.status == "searching" and "searching" or "", 12, { FontFace = UI.T, TextColor3 = UI.MUT, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, p.status == "playing" and -10 or -112, .5, 0), Size = UDim2.fromOffset(90, 20), TextXAlignment = Enum.TextXAlignment.Right })
			if p.status ~= "playing" then
				local b = UI.ghost(li, "Challenge", { AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -6, .5, 0), Size = UDim2.fromOffset(96, 36), TextSize = 14 })
				b.Activated:Connect(function()
					if sess and not over then return end
					Online.send({ t = "challenge", to = p.id, kind = "chess" }); Online._chalName = p.name
					chalStatus.Visible = true; chalCancel.Visible = true; chalStatus.Text = "Challenge sent to " .. p.name .. ". Waiting for them to answer…"
				end)
			end
		end
	end
	chalCancel.Activated:Connect(function() Online.send({ t = "cancel" }) end)
	local unlisten = Online.listen(function(what, a)
		if not alive then return end
		if what == "list" then renderOnline()
		elseif what == "chal" then
			chalCancel.Visible = false; local nm = Online._chalName or "They"
			if a == "yes" then chalStatus.Visible = false else chalStatus.Text = a == "no" and (nm .. " said no this time.") or a == "busy" and (nm .. " is busy right now.") or a == "timeout" and (nm .. " didn’t answer.") or a == "cancelled" and "Challenge cancelled." or "Wait for your last challenge first." end
		elseif what == "hosted" then codeL.Text = a.code
		elseif what == "joinResult" then joinStatus.Text = a.r == "self" and "That’s your own code." or "Couldn’t find that game. Check the code, and make sure your friend is in this server."
		end
	end)
	renderOnline(); render()
	if Online.pending and Online.pending.kind == "chess" then task.defer(go, Online.pending) end
	return function()
		alive = false; unlisten(); board.destroy()
		if sess then sess.close() end
		if Online.mounted and Online.mounted.go == go then Online.mounted = nil end
		Online.send({ t = "unhost" }); Online.send({ t = "away" })
	end
end
