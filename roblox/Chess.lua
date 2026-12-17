-- Big John Chess, ported from the website: Play Big John (5 levels, trash talk that judges every move, hints,
-- take-backs, ratings), Find someone (online), and Teach me chess (lessons). Big John thinks with his own engine
-- here (the website uses Stockfish, which can't run in Roblox).
local UIS = game:GetService("UserInputService")
local BJ = script.Parent.Parent
local C = require(BJ:WaitForChild("ChessCore"))
local Board = require(BJ:WaitForChild("ChessBoard"))
local function pick(a) return a[math.random(#a)] end

local LEVELS = {
	{ elo = 400, name = "Noob John", blurb = "Still learning how the horsey moves.", rand = .45, greedy = .30, depth = 1, movetime = 200 },
	{ elo = 800, name = "Casual John", blurb = "Knows the rules, hangs a piece now and then.", rand = .14, greedy = .18, depth = 2, movetime = 300 },
	{ elo = 1200, name = "Club John", blurb = "Like a decent club player.", rand = .05, greedy = 0, depth = 3, movetime = 300, noise = 60 },
	{ elo = 1600, name = "Serious John", blurb = "Plays properly. Don’t leave things hanging.", rand = 0, greedy = 0, depth = 4, movetime = 500, noise = 20 },
	{ elo = 2000, name = "Big Boss John", blurb = "Expert level. Good luck, you’ll need it.", rand = 0, greedy = 0, movetime = 900 },
}
local SAY = {
	start = { "Right, let’s have it. Your move.", "I’ve been practising. Sort of.", "Chess? With me? Bold.", "Let’s go. No crying if I win." },
	startBj = { "I’ll go first then. Watch and learn.", "My move. Try to keep up." },
	bjCapture = { "Yoink! Your {p} is mine.", "Thanks for the {p}!", "Nom nom, {p}.", "That {p} looked lonely." },
	youCapture = { "Oi! I needed that {p}.", "Rude. That was my favourite {p}.", "Fine, have the {p}. I’ve got plenty.", "Lucky. Enjoy my {p}." },
	bjCheck = { "Check! Where you going?", "Check. Feeling the pressure?", "Knock knock. Check." },
	calm = { "Your move.", "Over to you.", "Go on then.", "Your turn, champ.", "Let’s see what you’ve got.", "Make it a good one." },
	bjWin = { "Checkmate! Big John wins. Good game though!", "Checkmate. Better luck next time, legend.", "GG! Want a rematch?" },
	youWin = { "Checkmate… you beat me! Respect.", "No way! You got me. Well played.", "I’ll get you next time. GG!" },
	resign = { "You resigned? I’ll take the win. Rematch?" },
	undo = { "Take-backs? Fine, just this once.", "Rewinding time… go on then." },
	hint = { "Psst… try this move.", "If I were you, I’d go here." },
}
local PN = { p = "pawn", n = "knight", b = "bishop", r = "rook", q = "queen", k = "king" }
local VAL = C.VAL
local T = {
	blunder = { cheeky = { "{san}?? Oh no. Oh no no no. Thanks very much!", "{san}?? Did you mean to do that? Because I’m not giving it back.", "{san}?? I’ve seen pigeons play better. Cheers for the gift.", "{san}?? Bold strategy: give Big John everything." },
		savage = { "{san}?? That’s the worst move on the board and you found it. Impressive.", "{san}?? Did you close your eyes before playing that?", "{san}?? Are you even trying, or is your cat walking on the screen?", "{san}?? Unreal. Shall I just set the board up again?" },
		polite = { "{san} is a blunder, unfortunately. {best} was much stronger.", "Careful: {san} loses material. Look at {best} instead next time." } },
	mistake = { cheeky = { "{san}? Hmm, not your finest. {best} was better.", "{san}? I’ll take that, thank you.", "{san}? You’re making this easy for me." },
		savage = { "{san}? Woof. {best} was right there, mate.", "{san}? I’d say “nice try” but it wasn’t.", "{san}? Keep playing like that and this will be quick." },
		polite = { "{san} is a mistake. {best} would have kept you in a better position." } },
	inacc = { cheeky = { "{san}?! Meh. {best} was a bit sharper.", "{san}?! Not terrible, not great either.", "{san}?! I’d have played {best}, but you do you." },
		savage = { "{san}?! Lukewarm. Like your chess.", "{san}?! Okay… {best} was better, but sure." },
		polite = { "{san} is fine, but {best} was slightly more accurate." } },
	good = { cheeky = { "{san}. Okay, decent move. Don’t let it go to your head.", "{san}. Fine. I was expecting that.", "{san}. Solid. Boring, but solid.", "{san}. Hmm. Annoyingly reasonable." },
		savage = { "{san}. Even a broken clock is right twice a day.", "{san}. Lucky. Won’t last.", "{san}. Wow, a normal move. Proud of you." },
		polite = { "{san} is a good move.", "Nice, {san} is a sensible choice." } },
	best = { cheeky = { "{san}! That’s exactly what I’d have played. Stop copying me.", "{san}! Okay, that was the best move. Who’s helping you?", "{san}! Annoying. Very annoying." },
		savage = { "{san}! The engine’s top move. Are you cheating?", "{san}! Fine, you’re not completely hopeless." },
		polite = { "{san}! That’s the best move here. Well spotted." } },
	brill = { cheeky = { "{san}!! A sacrifice?! Who taught you that?", "{san}!! Wait… that’s actually brilliant. I’m scared." },
		savage = { "{san}!! Okay, I didn’t see that. Don’t tell anyone." }, polite = { "{san}!! A brilliant sacrifice. Excellent chess." } },
	hang = { cheeky = { "And your {piece} on {sq} is just hanging there. Yum.", "Your {piece} on {sq} looks very lonely…" },
		savage = { "Your {piece} on {sq} is free real estate.", "You left your {piece} on {sq} undefended. Free {piece}!" }, polite = { "Watch out: your {piece} on {sq} can be taken." } },
	allowMate = { cheeky = { "{san}?? You’ve just allowed checkmate. Can you see it? Because I can." }, savage = { "{san}?? Checkmate incoming. Say goodbye to your king." }, polite = { "{san} allows a forced checkmate. Try to spot it next time." } },
	bjOops = { cheeky = { "Wait… I definitely meant to do that. It’s a trap. Probably.", "Oops. My hand slipped. Totally not a blunder.", "Hmm. Pretend you didn’t see that." }, savage = { "Okay, that was a bad move. You’ll still mess it up though.", "I let you off there. Don’t get used to it." }, polite = { "I made a mistake there. See if you can punish it!" } },
	bjWinning = { cheeky = { "I’m miles ahead. Fancy resigning?", "This is going brilliantly. For me.", "Getting nervous yet?" }, savage = { "I’m winning by a mile. Resign button’s on the right.", "This is painful to watch, honestly." }, polite = { "I’m ahead now. Look for active moves to fight back." } },
	bjLosing = { cheeky = { "This is fine. Everything is fine.", "Hmm. You’re actually winning. I don’t like this." }, savage = { "Alright, you’re winning. Don’t choke it." }, polite = { "You’re ahead! Keep it simple and trade pieces." } },
	mateSoon = { cheeky = { "I smell checkmate…", "I see mate in {n}. Do you?" }, savage = { "Mate in {n}. Start saying your goodbyes." }, polite = { "There’s a forced mate in {n} for me. Can you defend?" } },
}
local CREEPY = {
	start = { "Fight me.", "Sit down, peasant.", "Prepare.", "Ready, bozo?", "Kneel." }, startBj = { "Watch.", "Me first, baby.", "Bow." },
	blunder = { "BOZO.", "Skill issue.", "LOL.", "Cooked.", "Yoink.", "Clown.", "Thanks, idiot.", "Free real estate.", "Nom." },
	allowMate = { "Cooked.", "Bye bye.", "RIP.", "It’s joever." },
	mistake = { "Oof.", "Yikes.", "Bruh.", "Cringe.", "Goofy.", "Mid." }, inacc = { "Sus.", "Hmm.", "Shaky.", "Nervous?", "Eh." },
	good = { "Mid.", "Okay.", "Lucky.", "Fine.", "Meh.", "Whatever.", "…Sure." }, best = { "Who told you?", "Cheater?", "Hmph.", "Nerd." }, brill = { "WHAT.", "Hacker.", "No way." },
	castle = { "Coward.", "Hiding?", "Scaredy-cat.", "Wimp." }, retreat = { "Coward.", "Wimp.", "Run, baby.", "Chicken.", "Bye then." }, kingWalk = { "King’s on holiday?", "Brave. Stupid.", "Lost?" },
	earlyQueen = { "Tryhard.", "Show-off.", "Sweaty." }, check = { "Cute.", "Ow.", "Rude.", "That’s it?" }, fork = { "Fork?! Rude.", "Ugh.", "Hacker." }, trade = { "Scared?", "Wimp.", "Boring." },
	ep = { "Holy hell.", "Nerd." }, promo = { "Big deal.", "Show-off." }, opening = { "Basic.", "Typical.", "NPC move." }, rookPawn = { "…Why?", "Huh?", "Bold. Weird." }, f3 = { "Yikes.", "LOL." },
	youCapture = { "Thief!", "Hey!", "Give it back.", "Rude." }, bjCapture = { "Yoink.", "Mine.", "Nom.", "Gone.", "Delicious." }, bjCheck = { "Check, bozo.", "Peekaboo.", "Knock knock.", "Found you." },
	bjMove = { "Your move, peasant.", "Tick tock.", "I’m waiting.", "I see you.", "Go on then.", "Scared?", "Think harder." }, bjOops = { "…On purpose.", "Trap. Totally.", "Shh." },
	bjWinning = { "Cooked.", "Just resign.", "Ratio.", "GG go next." }, bjLosing = { "Hacks.", "…Lag.", "Impossible." }, mateSoon = { "Mate in {n}.", "Cooked soon.", "Say goodbye." },
	idle = { "Asleep?", "Tick tock.", "Hello??", "Scared?", "Still there?" },
	undo = { "Coward.", "Cheater.", "Baby." }, hint = { "Cheater.", "Need help?", "Weak." }, resign = { "Coward.", "Rage quit?" },
	bjWin = { "GG EZ.", "Checkmate, bozo.", "Skill issue." }, youWin = { "…Lag.", "Hacks!", "Best of 3?" },
}
local SPECIAL = {
	retreat = { cheeky = { "Running away already?", "Backwards? Scared of me?" }, savage = { "Retreating. Coward.", "Back you go. Wimp." }, polite = { "A retreating move to regroup." } },
	castle = { cheeky = { "Castling. Hiding your king won’t save him.", "Tucking your king away. Smart. Still losing though." }, savage = { "Castling? Your king’s scared of me. Good." }, polite = { "Castling: good for king safety." } },
	ep = { cheeky = { "En passant! Holy hell. You know your rules." }, savage = { "En passant?! Okay, nerd." }, polite = { "En passant: nicely spotted special rule." } },
	promo = { cheeky = { "A new {piece}. Fine. I’ll just take that one too." }, savage = { "Promotion? You’d better not waste it." }, polite = { "Promotion to a {piece}. Excellent." } },
	earlyQueen = { cheeky = { "Queen out already? I’m going to chase her round the board.", "Early queen. Classic beginner energy." }, savage = { "Bringing the queen out on move {n}? Bless." }, polite = { "Bringing the queen out early can let me attack her with tempo." } },
	kingWalk = { cheeky = { "Taking the king for a walk? He’s not on holiday." }, savage = { "Your king’s wandering about like he’s lost in Tesco." }, polite = { "Moving the king early can leave it exposed." } },
	fork = { cheeky = { "A fork on my {a} and {b}?! Rude.", "Ugh, a fork. That’s annoying." }, savage = { "Fine, a fork. Even you get lucky." }, polite = { "A fork attacking my {a} and {b}. Great tactic!" } },
	trade = { cheeky = { "Trading {piece}s? Scared of a complicated game?", "Swap swap. Simplifying, are we?" }, savage = { "Trading pieces because you can’t handle the pressure." }, polite = { "An equal trade of {piece}s." } },
	check = { cheeky = { "Check? I’ve had worse.", "Check. Cute." }, savage = { "Check? That’s all you’ve got?" }, polite = { "Check! Good, forcing move." } },
	rookPawn = { cheeky = { "{san} on move one? Brave. Or confused." }, savage = { "{san} as your first move? Who taught you chess, a goldfish?" }, polite = { "{san} is an unusual first move. Central pawns usually work better." } },
	f3 = { cheeky = { "f3?! Opening the door for my queen, cheers." }, savage = { "f3. Your king is crying already." }, polite = { "f3 weakens your king. Be careful." } },
	opening = { cheeky = { "{san}, the classic. Let’s dance.", "{san}. Straight out of the textbook." }, savage = { "{san}. Predictable." }, polite = { "{san} is a strong, classic opening move." } },
}
local TONES = { { "creepy", "One-word roasts" }, { "cheeky", "Cheeky" }, { "savage", "Savage" }, { "polite", "Polite coach" } }
local function fill(t, o) return (t:gsub("{(%w+)}", function(k) return o[k] ~= nil and tostring(o[k]) or "{" .. k .. "}" end)) end

------------------------------------------------------------------ a dropdown in the website's <select> style
local function select(UI, parent, options, value, onChange, props)
	local b = UI.ghost(parent, "", UI.merge({ Size = UDim2.new(1, 0, 0, 44), TextXAlignment = Enum.TextXAlignment.Left, FontFace = UI.T }, props))
	UI.new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, b)
	-- the little down arrow, drawn with two short bars (Roblox fonts don't have ▾)
	local arrow = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, 0, .5, 0), Size = UDim2.fromOffset(14, 10) }, b)
	UI.new("Frame", { BackgroundColor3 = UI.INK, BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(9, 2), Rotation = 45 }, arrow)
	UI.new("Frame", { BackgroundColor3 = UI.INK, BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(10, 4), Size = UDim2.fromOffset(9, 2), Rotation = -45 }, arrow)
	local function label() for _, o in ipairs(options) do if o[1] == value then b.Text = o[2] end end end
	label()
	local list
	b.Activated:Connect(function()
		if list then list:Destroy(); list = nil return end
		list = UI.new("Frame", { BackgroundColor3 = UI.PANEL, Position = UDim2.new(0, -10, 1, 4), Size = UDim2.new(1, 20, 0, #options * 40 + 8), ZIndex = 60 }, b)
		UI.corner(list, 12); UI.stroke(list, UI.LINE2, 2); UI.pad(list, 4); UI.list(list, Enum.FillDirection.Vertical, 0, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
		for i, o in ipairs(options) do
			local it = UI.new("TextButton", { Text = "  " .. o[2], FontFace = o[1] == value and UI.B or UI.T, TextSize = 16, TextColor3 = UI.INK, TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = UI.CARD, BackgroundTransparency = o[1] == value and 0 or 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = i, ZIndex = 61, Selectable = true }, list)
			UI.corner(it, 8); UI.ring(it, 8)
			it.Activated:Connect(function() value = o[1]; label(); list:Destroy(); list = nil; onChange(value) end)
		end
	end)
	return b, function() return value end, function(v) value = v; label() end
end

return function(root, ctx)
	local UI, LS, Art = ctx.UI, ctx.LS, ctx.UI.Art
	LS.ready()
	local conns, stopTab = {}, nil
	ctx.myName = game:GetService("Players").LocalPlayer.DisplayName
	-- the red tab strip under the header ("Play Big John / Find someone / Teach me chess")
	local tabs = UI.new("Frame", { BackgroundColor3 = UI.RED, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 56) }, root)
	local tin = UI.new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .82, Position = UDim2.fromOffset(16, 4), Size = UDim2.fromOffset(0, 42), AutomaticSize = Enum.AutomaticSize.X }, tabs)
	UI.corner(tin, 12); UI.pad(tin, 4); UI.list(tin, Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Left)
	local body = UI.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 1, -56) }, root)
	local tabBtns = {}
	local openTab
	for i, t in ipairs({ { "play", "Play Big John" }, { "online", "Find someone" }, { "learn", "Teach me chess" } }) do
		local b = UI.new("TextButton", { Text = t[2], FontFace = UI.B, TextSize = 15, TextColor3 = UI.WHITE, BackgroundColor3 = UI.WHITE, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, Selectable = true }, tin)
		UI.corner(b, 9); UI.ring(b, 9); UI.new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, b)
		b.Activated:Connect(function() openTab(t[1]) end)
		tabBtns[t[1]] = b
	end
	local function fitTabs() local x = math.max(16, (root.AbsoluteSize.X - 1100) / 2 + 32) tin.Position = UDim2.fromOffset(x, 4) end
	table.insert(conns, root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitTabs)); fitTabs()

	------------------------------------------------------------ shared page layout: board column + panel column
	local function page()
		body:ClearAllChildren()
		local scroll = UI.new("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 6, ScrollBarImageColor3 = UI.LINE2, BorderSizePixel = 0, Selectable = false }, body)
		local main = UI.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 18), Size = UDim2.new(1, -40, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, scroll)
		UI.new("UISizeConstraint", { MaxSize = Vector2.new(1036, 100000) }, main)
		UI.new("UIPadding", { PaddingBottom = UDim.new(0, 40) }, main)
		local left = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 560, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, main)
		UI.list(left, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
		local right = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -584, 0, 0), Position = UDim2.fromOffset(584, 0), AutomaticSize = Enum.AutomaticSize.Y }, main)
		UI.list(right, Enum.FillDirection.Vertical, 14, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
		local boardHolder
		local function fit()
			local W = main.AbsoluteSize.X
			local narrow = W < 820
			local bw = math.min(560, narrow and W or W * .54, (body.AbsoluteSize.Y - 150))
			bw = math.max(bw, math.min(W, 300))
			left.Size = UDim2.new(0, narrow and W or bw, 0, 0)
			if boardHolder then boardHolder.Size = UDim2.fromOffset(bw, bw) end
			right.Position = narrow and UDim2.fromOffset(0, left.AbsoluteSize.Y + 20) or UDim2.fromOffset(bw + 24, 0)
			right.Size = narrow and UDim2.new(1, 0, 0, 0) or UDim2.new(1, -(bw + 24), 0, 0)
		end
		local c1 = main:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		local c2 = left:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		return { main = main, left = left, right = right, setBoardHolder = function(h) boardHolder = h; fit() end, fit = fit, conns = { c1, c2 } }
	end

	------------------------------------------------------------ Play Big John
	local function playTab()
		local pg = page()
		local saved = LS.get("bj_chess", nil)
		local lv = math.clamp(LS.get("bj_chess_lv", 1), 0, 4)
		local stats = LS.get("bj_chess_stats", {})
		local prof = LS.get("bj_profile", { elo = 800, games = 0, w = 0, l = 0, d = 0 })
		local me, bj, game = "white", "black", C.new()
		local busy, over, usedHelp, lastDelta = false, false, false, nil
		local tone = LS.get("bj_chess_tone", "creepy")
		local ann = {}
		local pre, lastUserView, lastBj, lastKey = nil, nil, nil, nil
		local alive = true
		local look = ctx.look()

		-- the speech bubble row (yellow comic bubble in one-word-roast mode)
		local sayRow = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 }, pg.left)
		local face = Art.icon(sayRow, { c = "#c8102e" }, 52)
		local bubble = UI.label(sayRow, "Fancy a game? Pick how hard you want me to try.", 16, { BackgroundTransparency = 0, BackgroundColor3 = UI.PANEL, FontFace = UI.TB, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(62, 0), Size = UDim2.new(1, -62, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
		UI.new("UISizeConstraint", { MinSize = Vector2.new(0, 56) }, bubble)
		UI.corner(bubble, 16); local bStroke = UI.stroke(bubble, UI.LINE, 2); UI.pad(bubble, 10, 14)
		local function styleBubble()
			if tone == "creepy" then
				bubble.BackgroundColor3 = UI.HI; bubble.FontFace = UI.H; bubble.TextSize = 26; bStroke.Color = UI.INK; bStroke.Thickness = 3
			else bubble.BackgroundColor3 = UI.PANEL; bubble.FontFace = UI.TB; bubble.TextSize = 16; bStroke.Color = UI.LINE; bStroke.Thickness = 2 end
		end
		styleBubble()
		local function setSay(t, mood)
			bubble.Text = t
			bStroke.Color = mood == "bad" and Color3.fromRGB(224, 53, 59) or mood == "great" and UI.ONLINE or (tone == "creepy" and UI.INK or UI.LINE)
		end
		local function hit()
			local u = Instance.new("UIScale"); u.Scale = .6; u.Parent = bubble; UI.tween(u, .5, { Scale = 1 }, Enum.EasingStyle.Back); task.delay(.55, function() u:Destroy() end)
			UI.tween(face, .18, { Rotation = -12 }); task.delay(.18, function() UI.tween(face, .2, { Rotation = 10 }); task.wait(.2); UI.tween(face, .2, { Rotation = 0 }) end)
		end
		local function creep(k, o) local w = fill(pick(CREEPY[k] or CREEPY.good), o or {}); setSay(w); hit(); return w end
		local function quiet() if tone == "creepy" then bubble.Text = "" end end
		local function say(k, p)
			if tone == "creepy" and CREEPY[k] then creep(k) return end
			setSay((pick(SAY[k]):gsub("{p}", p or "piece")))
		end
		local function sayT(lines, o, mood)
			if tone == "creepy" then
				for k, v in pairs(T) do if v == lines and CREEPY[k] then creep(k, o) return end end
				if lines.creepy then creep("x", o); setSay(fill(pick(lines.creepy), o or {})) return end
			end
			local set = lines[tone] or lines.cheeky
			setSay(fill(pick(set), o or {}), mood)
		end
		local function whoRow(order)
			local r = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = order }, pg.left)
			UI.list(r, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Left)
			return r
		end
		local top = whoRow(2)
		Art.icon(top, { c = "#c8102e" }, 34, { LayoutOrder = 1 })
		local bjName = UI.label(top, "", 16, { Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, TextWrapped = false })
		local capTop = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 3 }, top)
		UI.list(capTop, Enum.FillDirection.Horizontal, -6, Enum.HorizontalAlignment.Left)
		local boardBox = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(560, 560), LayoutOrder = 3 }, pg.left)
		pg.setBoardHolder(boardBox)
		local bottom = whoRow(4)
		UI.label(bottom, "You", 16, { Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1, TextWrapped = false })
		local capBot = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 }, bottom)
		UI.list(capBot, Enum.FillDirection.Horizontal, -6, Enum.HorizontalAlignment.Left)
		local board = Board.new(boardBox, UI)
		-- promotion picker and result banner sit on the board
		local promo = UI.new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .45, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20 }, boardBox)
		UI.list(promo, Enum.FillDirection.Horizontal, 8)
		local banner = UI.new("Frame", { BackgroundColor3 = UI.PANEL, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.new(.88, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 15 }, boardBox)
		UI.new("UISizeConstraint", { MaxSize = Vector2.new(340, 1000) }, banner)
		UI.corner(banner, 18); UI.stroke(banner, UI.RED, 3); UI.pad(banner, 18, 22); UI.list(banner, Enum.FillDirection.Vertical, 6)
		Art.icon(banner, { c = "#c8102e" }, 70, { LayoutOrder = 1, ZIndex = 16 })
		local bTitle = UI.label(banner, "", 26, { FontFace = UI.H, LayoutOrder = 2, ZIndex = 16 })
		local bText = UI.label(banner, "", 15, { FontFace = UI.T, LayoutOrder = 3, ZIndex = 16, AutomaticSize = Enum.AutomaticSize.Y })
		local bAgain = UI.button(banner, "Play again", { LayoutOrder = 4, ZIndex = 16 })
		for _, d in ipairs(banner:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = math.max(d.ZIndex, 16) end end

		-- right panels
		local p1 = UI.panel(pg.right, { LayoutOrder = 1, ZIndex = 6 })
		local status = UI.label(p1, "", 16, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 24) })
		UI.text(p1, "Trash talk", 14)
		local toneSel = select(UI, p1, TONES, tone, function(v)
			tone = v; LS.set("bj_chess_tone", v); styleBubble()
			sayT({ creepy = { "Roast mode." }, cheeky = { "Cheeky mode. I’ll keep it friendly… ish." }, savage = { "Savage mode on. Don’t cry." }, polite = { "Polite coach mode. I’ll explain your moves kindly." } })
		end)
		toneSel.ZIndex = 5
		local p2 = UI.panel(pg.right, { LayoutOrder = 2, ZIndex = 5 })
		UI.h(p2, "Big John’s level", 20, { Size = UDim2.new(1, 0, 0, 26) })
		local lvGrid = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 58) }, p2)
		local lvLayout = UI.new("UIGridLayout", { CellPadding = UDim2.fromOffset(6, 6), CellSize = UDim2.new(.2, -5, 0, 58), SortOrder = Enum.SortOrder.LayoutOrder }, lvGrid)
		local lvBtns = {}
		UI.text(p2, "You play", 14)
		local colSel, colGet = select(UI, p2, { { "white", "White (you move first)" }, { "black", "Black" }, { "random", "Random" } }, "white", function() end)
		local newB = UI.button(p2, "New game", { Size = UDim2.new(1, 0, 0, 44) })
		local row = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) }, p2)
		UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalFlex = Enum.UIFlexAlignment.Fill, SortOrder = Enum.SortOrder.LayoutOrder }, row)
		local hintB = UI.ghost(row, "Hint", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 1, TextSize = 15 })
		local undoB = UI.ghost(row, "Take back", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 2, TextSize = 15 })
		local flipB = UI.ghost(row, "Flip", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 3, TextSize = 15 })
		local resignB = UI.ghost(row, "Resign", { Size = UDim2.new(0, 10, 1, 0), LayoutOrder = 4, TextSize = 15 })
		local statsL = UI.text(p2, "", 14, { TextColor3 = UI.INK })
		local ratingL = UI.text(p2, "", 14)
		local p3 = UI.panel(pg.right, { LayoutOrder = 3, ZIndex = 4 })
		UI.h(p3, "Moves", 20, { Size = UDim2.new(1, 0, 0, 26) })
		local movesF = UI.new("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 180), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, BorderSizePixel = 0, Selectable = false }, p3)
		local movesGrid = UI.new("UIGridLayout", { CellSize = UDim2.new(.5, -4, 0, 20), CellPadding = UDim2.fromOffset(4, 0), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Vertical }, movesF)
		UI.text(p3, "Big John’s chess brain is loaded (his own engine, built for Roblox).", 14)
		UI.text(pg.right, "Board: Chessground style with cburnett pieces (CC BY-SA 3.0). Levels are approximate Elo ratings.", 13, { LayoutOrder = 4 })
		local function setDisabled(b, d) b.Active = not d; b.AutoButtonColor = not d; b.TextTransparency = d and .5 or 0; b.BackgroundTransparency = d and .5 or 0 end

		local function color() return game:turn() == "w" and "white" or "black" end
		local function dests()
			local d = {}
			if over then return d end
			for _, m in ipairs(game:legal()) do local f, t = C.sqName(m.f), C.sqName(m.t); d[f] = d[f] or {}; if not table.find(d[f], t) then table.insert(d[f], t) end end
			return d
		end
		local function lastMove() local h = game.moveList; local m = h[#h] return m and { m.from, m.to } or nil end
		local function caps(holder, lost, diff)
			holder:ClearAllChildren(); UI.list(holder, Enum.FillDirection.Horizontal, -6, Enum.HorizontalAlignment.Left)
			for i, t in ipairs(lost) do UI.new("ImageLabel", { BackgroundTransparency = 1, Image = Board.pieceImage(t[1], t[2]), Size = UDim2.fromOffset(22, 22), LayoutOrder = i, ImageTransparency = .2 }, holder) end
			if diff > 0 then UI.label(holder, "  +" .. diff, 16, { FontFace = UI.T, TextColor3 = UI.MUT, Size = UDim2.fromOffset(30, 22), LayoutOrder = 99 }) end
		end
		local function render()
			board.set({ game = game, lastMove = lastMove(), check = game:inCheck() and color() or false, movable = (over or busy) and nil or me, dests = dests(), bj = bj, myLook = look })
			-- moves list with your annotations
			movesF:ClearAllChildren()
			movesGrid = UI.new("UIGridLayout", { CellSize = UDim2.new(.5, -4, 0, 20), CellPadding = UDim2.fromOffset(4, 0), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal }, movesF)
			local h = game:history()
			local function A(i) local x = ann[i] if not x or x == "" then return "" end local c = x:find("%?%?") and "#d4202f" or x:find("%?") and "#e07b12" or "#1f9d55" return ('<font color="%s"><b>%s</b></font>'):format(c, x) end
			for i = 1, #h, 2 do
				UI.label(movesF, ("%d. %s%s %s%s"):format((i + 1) // 2, h[i], A(i), h[i + 1] or "", A(i + 1)), 14, { FontFace = Font.new("rbxasset://fonts/families/RobotoMono.json"), RichText = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i })
			end
			movesF.CanvasPosition = Vector2.new(0, 1e6)
			-- captured pieces
			local cnt = { w = {}, b = {} }
			for _, r in ipairs(game:board()) do for _, s in ipairs(r) do if s then cnt[s.color][s.type] = (cnt[s.color][s.type] or 0) + 1 end end end
			local start = { p = 8, n = 2, b = 2, r = 2, q = 1 }
			local function lost(c) local o = {} for _, t in ipairs({ "p", "n", "b", "r", "q" }) do for _ = 1, math.max(0, start[t] - (cnt[c][t] or 0)) do table.insert(o, { c, t }) end end return o end
			local function mat(c) local s = 0 for t, n in pairs(start) do s += (cnt[c][t] or 0) * VAL[t] end return s end
			local diff = mat(me:sub(1, 1)) - mat(bj:sub(1, 1))
			caps(capBot, lost(bj:sub(1, 1)), diff); caps(capTop, lost(me:sub(1, 1)), -diff)
			status.Text = over and "" or busy and (color() == me and "Big John is judging your move…" or (LEVELS[lv + 1].name .. " is thinking…")) or (color() == me and "Your move" or "")
			setDisabled(undoB, busy or over or #h < (me == "white" and 1 or 2)); setDisabled(hintB, busy or over or color() ~= me); setDisabled(resignB, busy or over or #h < 2)
			LS.set("bj_chess", { moves = h, me = me, lv = lv, over = over })
		end
		local function showStats()
			local s = stats[tostring(lv)] or { w = 0, l = 0, d = 0 }
			ratingL.Text = ("<b>%s</b> · Your rating: <b>%d</b>%s%s"):format(ctx.myName, prof.elo, lastDelta and (" (" .. (lastDelta >= 0 and "+" or "") .. lastDelta .. ")") or "", (usedHelp and not over) and " · unrated (you used a take-back or hint)" or "")
			statsL.Text = ("vs %s:   <b>%d</b> wins   <b>%d</b> losses   <b>%d</b> draws"):format(LEVELS[lv + 1].name, s.w, s.l, s.d)
		end
		local function eloUpdate(opp, score)
			local exp = 1 / (1 + 10 ^ ((opp - prof.elo) / 400)); local K = prof.games < 20 and 40 or 24
			local before = prof.elo; prof.elo = math.max(100, math.floor(prof.elo + K * (score - exp) + .5)); prof.games += 1
			if score == 1 then prof.w += 1 elseif score == 0 then prof.l += 1 else prof.d += 1 end
			LS.set("bj_profile", prof); return prof.elo - before
		end
		local function record(r)
			local s = stats[tostring(lv)] or { w = 0, l = 0, d = 0 }; stats[tostring(lv)] = s; s[r] += 1; LS.set("bj_chess_stats", stats)
			if not usedHelp and #game.moveList >= 4 then lastDelta = eloUpdate(LEVELS[lv + 1].elo, r == "w" and 1 or r == "l" and 0 or .5) else lastDelta = nil end
			showStats()
		end
		local function finish()
			if not game:isGameOver() then return false end
			over = true
			local t, x
			if game:isCheckmate() then
				local bjWon = color() == me
				t = bjWon and "Big John wins!" or "You win!"
				x = tone == "creepy" and pick(bjWon and CREEPY.bjWin or CREEPY.youWin) or pick(bjWon and SAY.bjWin or SAY.youWin)
				record(bjWon and "l" or "w")
			else
				t = "Draw"
				x = game:isStalemate() and "Stalemate! No legal moves, so it’s a draw." or game:isThreefold() and "Same position three times, so it’s a draw." or game:isInsufficient() and "Not enough pieces left to checkmate, so it’s a draw." or "Fifty moves without a capture or pawn move: draw."
				record("d")
			end
			if tone == "creepy" then hit() end
			setSay(x); bTitle.Text = t; bText.Text = x; banner.Visible = true; render()
			return true
		end
		local function analyse(fen) local g = C.new(fen) return C.search(g, { movetime = 180 }) end
		local function uciToSan(fen, u) local g = C.new(fen); local v = g:move({ from = u:sub(1, 2), to = u:sub(3, 4), promotion = u:sub(5, 5) ~= "" and u:sub(5, 5) or nil }) return v and v.san or u end
		local function clampCp(v) return v and math.clamp(v, -3000, 3000) or 0 end
		local function forkTargets(res)
			local them = res.color == "w" and "b" or "w"; local hits = {}
			for _, r in ipairs(game:board()) do for _, p in ipairs(r) do
				if p and p.color == them and (p.type == "k" or VAL[p.type] >= 3) then
					if table.find(game:attackers(p.square, res.color), res.to) then table.insert(hits, p.type) end
				end
			end end
			return hits
		end
		local function specialRemark(res)
			local n = math.ceil(#game.moveList / 2)
			local o = { san = res.san, piece = PN[res.promotion or res.piece], n = n }
			if res.flags:find("e") then return { "ep", o } end
			if res.promotion then return { "promo", o } end
			if res.flags:find("k") or res.flags:find("q") then return { "castle", o } end
			local f = forkTargets(res); if #f >= 2 then o.a = PN[f[1]]; o.b = PN[f[2]]; return { "fork", o } end
			if game:inCheck() then return { "check", o } end
			if n == 1 and res.san:match("^[ah][34]$") then return { "rookPawn", o } end
			if n == 1 and res.san == "f3" then return { "f3", o } end
			if n == 1 and (res.san == "e4" or res.san == "d4" or res.san == "c4" or res.san == "Nf3") then return { "opening", o } end
			if res.piece == "q" and n <= 4 and not res.captured then return { "earlyQueen", o } end
			if res.piece == "k" and n <= 12 and not res.flags:find("k") and not res.flags:find("q") then return { "kingWalk", o } end
			local back = res.color == "w" and (tonumber(res.to:sub(2)) < tonumber(res.from:sub(2))) or (tonumber(res.to:sub(2)) > tonumber(res.from:sub(2)))
			local h = game.moveList; local prev = h[#h - 1]
			if res.captured and prev and prev.captured and prev.to == res.to and VAL[res.captured] == VAL[prev.captured] then o.piece = PN[res.captured]; return { "trade", o } end
			if back and not res.captured and res.piece ~= "k" and res.piece ~= "p" and not game:inCheck() then return { "retreat", o } end
			return nil
		end
		local function preAnalyse()
			if over or color() ~= me then pre = nil return end
			local fen = game:fen()
			task.spawn(function()
				local r = analyse(fen)
				if not alive or not r or game:fen() ~= fen then return end
				pre = { fen = fen, cp = clampCp(r.cp), best = r.best, mate = r.mate }
				if lastUserView ~= nil and not busy and #game.moveList > 1 and not game:inCheck() and (tone ~= "creepy" or math.random() < .35) then
					local swing = pre.cp - lastUserView
					if swing >= 220 and pre.cp > -300 and lastBj ~= "oops" then sayT(T.bjOops); lastBj = "oops"
					elseif r.mate and r.mate < 0 and -r.mate <= 5 and lastBj ~= "mate" then sayT(T.mateSoon, { n = -r.mate }, "bad"); lastBj = "mate"
					elseif pre.cp <= -600 and math.random() < .4 and lastBj ~= "win" then sayT(T.bjWinning, {}, "bad"); lastBj = "win"
					elseif pre.cp >= 500 and math.random() < .4 and lastBj ~= "lose" then sayT(T.bjLosing, {}, "great"); lastBj = "lose"
					else lastBj = nil end
				end
			end)
		end
		local function judge(res, fenBefore)
			local ply = #game.moveList
			local cls, o = nil, { san = res.san }
			local p0 = (pre and pre.fen == fenBefore) and pre or nil
			local post = analyse(game:fen())
			if not alive then return end
			if p0 and post then
				local after = clampCp(-post.cp); lastUserView = after
				local bestSan = uciToSan(fenBefore, p0.best); o.best = bestSan
				local loss = p0.cp - after
				local isBest = bestSan == res.san
				local sac = isBest and res.piece ~= "p" and VAL[res.piece] > (res.captured and VAL[res.captured] or 0) + 1 and #game:attackers(res.to, res.color == "w" and "b" or "w") > 0
				if post.mate and post.mate > 0 and p0.cp > -90000 then cls = "allowMate"
				elseif isBest and sac and p0.cp > -200 then cls = "brill"
				elseif isBest and #game.moveList <= 8 then cls = "good"
				elseif isBest then cls = "best"
				elseif p0.cp > 700 and after > 500 then cls = "good"
				elseif p0.cp < -700 and after < -700 then cls = loss >= 400 and "mistake" or "good"
				elseif loss >= 250 then cls = "blunder"
				elseif loss >= 110 then cls = "mistake"
				elseif loss >= 50 then cls = "inacc"
				else cls = "good" end
				ann[ply] = ({ blunder = "??", allowMate = "??", mistake = "?", inacc = "?!", best = "!", brill = "!!" })[cls] or ""
				if (cls == "blunder" or cls == "mistake") and post.best then local to = post.best:sub(3, 4); local vic = game:get(to); if vic and vic.color == res.color then o.piece = PN[vic.type]; o.sq = to end end
			end
			local sp = specialRemark(res)
			local mood = ({ blunder = "bad", allowMate = "bad", mistake = "bad", brill = "great", best = "great" })[cls]
			local line = ""
			local strong = cls and cls ~= "good" and cls ~= "inacc"
			if cls then line = fill(pick(T[cls][tone] or T[cls].cheeky), o) end
			if sp and (not strong or sp[1] == "fork" or sp[1] == "ep") then
				local merged = table.clone(o); for k, v in pairs(sp[2]) do merged[k] = v end
				local extra = fill(pick(SPECIAL[sp[1]][tone] or SPECIAL[sp[1]].cheeky), merged)
				line = strong and (line .. " " .. extra) or (cls == "inacc" and (line .. " " .. extra) or extra)
			end
			if line == "" then line = fill(pick(T.good[tone] or T.good.cheeky), o) end
			if o.piece and o.sq and (cls == "blunder" or cls == "mistake") then line ..= " " .. fill(pick(T.hang[tone] or T.hang.cheeky), o) end
			if res.captured and not strong and not sp then line ..= " " .. (pick(SAY.youCapture):gsub("{p}", PN[res.captured])) end
			if tone == "creepy" then
				local CH = { blunder = 1, allowMate = 1, brill = 1, mistake = .7, best = .3, retreat = .45, castle = .4, kingWalk = .5, earlyQueen = .5, ep = .6, fork = .5, rookPawn = .6, f3 = .7, youCapture = .25, trade = .25, check = .2 }
				local key = (cls and cls ~= "good" and cls ~= "inacc") and cls or (sp and sp[1] or (res.captured and "youCapture" or nil))
				if key and math.random() < (CH[key] or 0) and not (key == lastKey and key ~= "blunder" and key ~= "allowMate" and key ~= "brill") then creep(key, { n = 1 }); lastKey = key else quiet() end
				render() return
			end
			setSay(line, mood); render()
		end
		local function greedyMove(ms) local caps2 = {} for _, m in ipairs(ms) do if m.captured then table.insert(caps2, m) end end if #caps2 == 0 then return pick(ms) end table.sort(caps2, function(a, b) return VAL[a.captured] > VAL[b.captured] end) return caps2[1] end
		local function bjMove()
			if over then return end
			busy = true; render()
			local L = LEVELS[lv + 1]; local t0 = os.clock()
			local ms = game:moves(); local r = math.random()
			local mv
			if r < L.rand then mv = pick(ms)
			elseif r < L.rand + L.greedy then mv = greedyMove(ms)
			else
				local res = C.think(game, { movetime = L.movetime, depth = L.depth, noise = L.noise })
				if res then mv = { from = res.best:sub(1, 2), to = res.best:sub(3, 4), promotion = res.best:sub(5, 5) ~= "" and res.best:sub(5, 5) or nil } end
			end
			local wait = math.max(0, .9 + math.random() * .7 - (os.clock() - t0)); task.wait(wait)
			if over or not alive then return end
			local res = game:move(mv); busy = false
			render()
			if finish() then return end
			if tone == "creepy" then
				if game:inCheck() and math.random() < .5 then creep("bjCheck") elseif res.captured and VAL[res.captured] >= 3 and math.random() < .5 then creep("bjCapture") elseif math.random() < .06 then creep("bjMove") else quiet() end
			elseif game:inCheck() then say("bjCheck") elseif res.captured then say("bjCapture", PN[res.captured])
			elseif math.random() < .35 then setSay(pick({ (PN[res.piece]:sub(1, 1):upper() .. PN[res.piece]:sub(2)) .. " to " .. res.to .. ". Your move.", res.san .. ". Beat that.", res.san .. ". Didn’t see that coming, did you?", res.san .. ". Your turn, if you dare." })) end
			preAnalyse()
		end
		local function play(from, to, promotion)
			local fenBefore = game:fen()
			local res = game:move({ from = from, to = to, promotion = promotion })
			if not res then render() return end
			busy = true; render(); board.setShapes({})
			if finish() then busy = false return end
			task.spawn(function()
				judge(res, fenBefore)
				if not alive then return end
				busy = false; if not over then bjMove() end
			end)
		end
		local function askPromo(from, to)
			promo:ClearAllChildren(); UI.list(promo, Enum.FillDirection.Horizontal, 8)
			for i, t in ipairs({ "q", "r", "b", "n" }) do
				local b = UI.new("ImageButton", { Image = Board.pieceImage(me:sub(1, 1), t), BackgroundColor3 = UI.WHITE, Size = UDim2.fromOffset(64, 64), LayoutOrder = i, ZIndex = 21, Selectable = true }, promo)
				UI.corner(b, 12); UI.ring(b, 12)
				b.Activated:Connect(function() promo.Visible = false; play(from, to, t) end)
				if i == 1 then ctx.select(b) end
			end
			promo.Visible = true
		end
		board.onMove = function(from, to)
			local p = game:get(from)
			if p and p.type == "p" and (to:sub(2) == "8" or to:sub(2) == "1") then askPromo(from, to) return end
			play(from, to)
		end
		local function newGame(fromSave)
			banner.Visible = false; over = false; busy = false; usedHelp = false; lastDelta = nil; ann = {}; pre = nil; lastUserView = nil
			game = C.new()
			if fromSave and saved and saved.moves and not saved.over then
				for _, s in ipairs(saved.moves) do if not game:move(s) then break end end
				me = saved.me or "white"
			else local c = colGet(); me = c == "random" and (math.random() < .5 and "white" or "black") or c end
			bj = me == "white" and "black" or "white"
			bjName.Text = ("%s (%d)"):format(LEVELS[lv + 1].name, LEVELS[lv + 1].elo)
			board.set({ orientation = me, game = game }); board.setShapes({})
			render(); showStats()
			if color() == bj then say("startBj"); task.spawn(bjMove)
			else if not fromSave or #game.moveList == 0 then say("start") else say("calm") end preAnalyse() end
		end
		local function buildLevels()
			lvGrid:ClearAllChildren(); UI.new("UIGridLayout", { CellPadding = UDim2.fromOffset(6, 6), CellSize = UDim2.new(.2, -5, 0, 58), SortOrder = Enum.SortOrder.LayoutOrder }, lvGrid)
			for i, L in ipairs(LEVELS) do
				local on = i - 1 == lv
				local b = UI.new("TextButton", { Text = ("<b><font size=\"15\">%d</font></b>\n%s"):format(L.elo, L.name), RichText = true, FontFace = UI.TB, TextSize = 13, TextWrapped = true, TextColor3 = on and UI.WHITE or UI.INK, BackgroundColor3 = on and UI.RED or UI.PANEL, LayoutOrder = i, Selectable = true }, lvGrid)
				UI.corner(b, 12); UI.stroke(b, on and UI.RED or UI.LINE, 2); UI.ring(b, 12)
				b.Activated:Connect(function() lv = i - 1; LS.set("bj_chess_lv", lv); buildLevels(); setSay(L.name .. ": " .. L.blurb .. " Press New game when you’re ready."); showStats() end)
			end
		end
		buildLevels()
		newB.Activated:Connect(function() newGame(false) end)
		bAgain.Activated:Connect(function() newGame(false) end)
		flipB.Activated:Connect(function() board.toggleOrientation() end)
		resignB.Activated:Connect(function() if over or busy or not resignB.Active then return end over = true; record("l"); say("resign"); bTitle.Text = "Big John wins"; bText.Text = "You resigned. Rematch?"; banner.Visible = true; render() end)
		undoB.Activated:Connect(function()
			if busy or over or not undoB.Active then return end
			usedHelp = true; showStats(); game:undo(); if color() ~= me then game:undo() end
			board.setShapes({}); for i = #game.moveList + 1, #game.moveList + 3 do ann[i] = nil end; lastUserView = nil; say("undo"); render()
			if color() ~= me then task.spawn(bjMove) else preAnalyse() end
		end)
		hintB.Activated:Connect(function()
			if busy or over or color() ~= me or not hintB.Active then return end
			usedHelp = true; showStats(); setDisabled(hintB, true)
			task.spawn(function()
				local r = C.think(game, { movetime = 600 })
				if not alive then return end
				if r then board.setShapes({ { orig = r.best:sub(1, 2), dest = r.best:sub(3, 4), brush = "green" } }); say("hint") end
				render()
			end)
		end)
		local idleN = 0
		task.spawn(function()
			while alive do
				task.wait(1); idleN += 1
				if tone == "creepy" and not over and not busy and color() == me and idleN >= 45 then idleN = 0; creep("idle") end
			end
		end)
		board.onMoveHook = function() idleN = 0 end
		if saved and saved.moves and not saved.over and #saved.moves > 0 then newGame(true) else newGame(false) end
		return function() alive = false; board.destroy(); for _, c in ipairs(pg.conns) do c:Disconnect() end end
	end

	------------------------------------------------------------ the other two tabs live in their own modules
	function openTab(which)
		if stopTab then pcall(stopTab); stopTab = nil end
		for k, b in pairs(tabBtns) do local on = k == which; b.BackgroundTransparency = on and 0 or 1; b.TextColor3 = on and UI.RED or UI.WHITE end
		if which == "play" then stopTab = playTab()
		else
			local pg = page()
			local mod = BJ.Games:FindFirstChild(which == "online" and "ChessOnline" or "ChessLearn")
			if mod then local ok, r = pcall(function() return require(mod)(pg, ctx, { C = C, Board = Board, select = select, openTab = function(w) task.defer(openTab, w) end }) end); if ok then stopTab = function() if r then r() end for _, c in ipairs(pg.conns) do c:Disconnect() end end else warn(r); ctx.toast("That page crashed: " .. tostring(r):sub(1, 60)) end
			else UI.text(pg.left, "Coming soon.", 16) end
		end
	end
	local Online = ctx.online()
	openTab((Online.pending and Online.pending.kind == "chess") and "online" or "play")
	return function() if stopTab then pcall(stopTab) end for _, c in ipairs(conns) do c:Disconnect() end end
end
