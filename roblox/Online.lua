-- The website's "Play online" panel and game channel, for Roblox: who's online, Find someone, Challenge, Accept/Decline.
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local R = RS:WaitForChild("BJ"):WaitForChild("Remotes"):WaitForChild("Lobby")
local O = { players = {}, listeners = {}, sessions = {}, pending = nil, mounted = nil }
local GAMES = { chess = "chess", c4 = "Connect 4", bs = "Battleships", kart = "John Kart" }
O.KINDNAME = { chess = "a game of chess", c4 = "Connect 4", bs = "Battleships", kart = "a John Kart race" }

R.OnClientEvent:Connect(function(m)
	if m.t == "list" then
		O.players = {}
		for _, p in ipairs(m.players) do if p.id ~= player.UserId then table.insert(O.players, p) end end
		for _, f in pairs(O.listeners) do task.spawn(f, "list") end
	elseif m.t == "start" then
		if O.mounted and O.mounted.kind == m.kind then O.mounted.go(m) else O.pending = m; if O.openGame then O.openGame(m.kind) end end
	elseif m.t == "msg" then local s = O.sessions[m.sid]; if s and s.h.onMsg then s.h.onMsg(m.msg) end
	elseif m.t == "left" then local s = O.sessions[m.sid]; if s then s.closed = true; if s.h.onLeft then s.h.onLeft() end end
	elseif m.t == "chalResult" then for _, f in pairs(O.listeners) do task.spawn(f, "chal", m.r) end
	elseif m.t == "hosted" or m.t == "joinResult" then for _, f in pairs(O.listeners) do task.spawn(f, m.t, m) end
	elseif m.t == "challenged" then if O.onChallenged then O.onChallenged(m) end
	elseif m.t == "chalCancel" then if O.onChalCancel then O.onChalCancel(m) end end
end)
function O.send(m) R:FireServer(m) end
function O.answer(from, yes) R:FireServer({ t = "answer", from = from, yes = yes }) end

-- a private channel for one game (the website's BJSession): send / close, onMsg / onLeft
function O.session(info, h)
	local s = { h = h, closed = false }
	O.sessions[info.sid] = s
	task.defer(function() if h.onReady then h.onReady() end end)
	function s.send(msg) if not s.closed then R:FireServer({ t = "send", sid = info.sid, msg = msg }) end end
	function s.close() if not s.closed then R:FireServer({ t = "bye", sid = info.sid }) end s.closed = true; O.sessions[info.sid] = nil end
	s.ready = true
	return s
end

-- the lobby panel (the website's BJLobby.mount)
function O.hello(kind, extra) local m = { t = "hello", kind = kind } for k, v in pairs(extra or {}) do m[k] = v end R:FireServer(m) end
function O.listen(fn) local key = {} O.listeners[key] = fn return function() O.listeners[key] = nil end end
function O.mount(parent, UI, opts)
	local kind = opts.kind
	R:FireServer({ t = "hello", kind = kind })
	local started, searching, t0 = false, false, 0
	local f = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, parent)
	UI.list(f, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	UI.h(f, "Play online", 20, { Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 1 })
	UI.label(f, player.DisplayName, 17, { TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 22) })
	UI.text(f, "This is the name other players see: your Roblox display name.", 14, { LayoutOrder = 3 })
	local findB = UI.button(f, "Find someone", { LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 54), TextSize = 17 })
	local srch = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 5, Visible = false }, f)
	UI.list(srch, Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local stL = UI.label(srch, "Searching…", 16, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 24) })
	local cntL = UI.text(srch, "", 14)
	local stopB = UI.ghost(srch, "Stop searching", { Size = UDim2.fromOffset(160, 46) })
	local sec = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 6 }, f)
	UI.new("UIPadding", { PaddingTop = UDim.new(0, 14) }, sec)
	UI.new("Frame", { BackgroundColor3 = UI.LINE2, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 2), Position = UDim2.fromOffset(0, -12) }, sec)
	UI.list(sec, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	UI.label(sec, "Players online", 16, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 22) })
	UI.text(sec, "Challenge anyone in this server who's playing a Big John game. They get a pop-up to accept.", 14)
	local ul = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, sec)
	UI.list(ul, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
	local csL = UI.label(sec, "", 16, { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false })
	local cancelB = UI.ghost(sec, "Cancel challenge", { Size = UDim2.fromOffset(170, 46), Visible = false })
	local chBtns = {}
	local function list()
		ul:ClearAllChildren(); UI.list(ul, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top); chBtns = {}
		if #O.players == 0 then
			local e = UI.text(ul, "Nobody else is on the Big John games right now.", 14, { BackgroundTransparency = 0, BackgroundColor3 = UI.PANEL })
			UI.corner(e, 12); UI.pad(e, 9, 10); local st = UI.stroke(e, UI.LINE2, 2)
			return
		end
		for _, p in ipairs(O.players) do
			local li = UI.new("Frame", { BackgroundColor3 = UI.PANEL, Size = UDim2.new(1, 0, 0, 46) }, ul)
			UI.corner(li, 12); UI.stroke(li, UI.LINE2, 2)
			local dot = UI.new("Frame", { BackgroundColor3 = p.status == "playing" and Color3.fromRGB(217, 165, 32) or UI.ONLINE, Size = UDim2.fromOffset(9, 9), Position = UDim2.new(0, 10, .5, -4) }, li); UI.corner(dot, 5)
			UI.label(li, p.name, 15, { FontFace = UI.TB, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -210, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
			UI.label(li, p.status == "playing" and "in a game" or p.status == "searching" and "searching" or ("on " .. (GAMES[p.game] or "Big John")), 12, { FontFace = UI.T, TextColor3 = UI.MUT, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, p.status == "playing" and -10 or -112, .5, 0), Size = UDim2.fromOffset(90, 20), TextXAlignment = Enum.TextXAlignment.Right })
			if p.status ~= "playing" then
				local b = UI.ghost(li, "Challenge", { AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -6, .5, 0), Size = UDim2.fromOffset(96, 36), TextSize = 14 })
				b.Activated:Connect(function()
					if started or not b.Active then return end
					O.send({ t = "challenge", to = p.id, kind = kind })
					csL.Visible = true; cancelB.Visible = true; csL.Text = "Challenge sent to " .. p.name .. ". Waiting…"
					for _, x in ipairs(chBtns) do x.Active = false; x.TextTransparency = .5 end
					O._chalName = p.name
				end)
				table.insert(chBtns, b)
			end
		end
	end
	local function stop()
		searching = false; if not started then O.send({ t = "stop" }) end
		findB.Active = true; findB.TextTransparency = 0; srch.Visible = false
	end
	local function go(info) if started then return end started = true; stop(); O.pending = nil; opts.onStart(info) end
	findB.Activated:Connect(function()
		if started or searching then return end
		searching = true; t0 = os.clock(); O.send({ t = "find", kind = kind })
		findB.Active = false; findB.TextTransparency = .5; srch.Visible = true
		task.spawn(function()
			while searching and f.Parent do
				local n = 0 for _, p in ipairs(O.players) do if p.status == "searching" and p.game == kind then n += 1 end end
				cntL.Text = n > 0 and ("%d other player%s searching right now."):format(n, n > 1 and "s" or "") or "Nobody else is searching yet. Keep this open, or invite a friend to the game."
				stL.Text = ("Searching… %ds"):format(math.floor(os.clock() - t0))
				task.wait(1)
			end
		end)
	end)
	stopB.Activated:Connect(stop)
	cancelB.Activated:Connect(function() O.send({ t = "cancel" }) end)
	local key = {}
	O.listeners[key] = function(what, r)
		if not f.Parent then O.listeners[key] = nil return end
		if what == "list" then list()
		elseif what == "chal" then
			cancelB.Visible = false; for _, x in ipairs(chBtns) do x.Active = true; x.TextTransparency = 0 end
			local nm = O._chalName or "They"
			if r == "yes" then csL.Visible = false
			else csL.Text = r == "no" and (nm .. " said no this time.") or r == "busy" and (nm .. " is busy right now.") or r == "timeout" and (nm .. " didn’t answer.") or r == "cancelled" and "Challenge cancelled." or "Wait for your last challenge first." end
		end
	end
	list()
	O.mounted = { kind = kind, go = go }
	if O.pending and O.pending.kind == kind then task.defer(go, O.pending) end
	local api = {}
	function api.reset() started = false; O.send({ t = "status", status = "free" }) end
	function api.playing() O.send({ t = "status", status = "playing" }) end
	function api.free() O.send({ t = "status", status = "free" }) end
	function api.destroy() O.listeners[key] = nil; if O.mounted and O.mounted.go == go then O.mounted = nil end O.send({ t = "away" }) end
	return f, api
end
return O
