-- Snd: a small copy of the browser's Web Audio API, so the website's sounds carry over line for line.
-- Roblox can't make sound waves itself, so it uses plain test tones from Roblox's own audio library: the
-- website's four waveforms (sine, square, sawtooth, triangle) at a few pitches, and white noise. Every
-- "oscillator" here is an AudioPlayer looping exactly 0.8 s (a whole number of waves) of the right tone, sped
-- up or slowed down to the wanted frequency; gains, ramps and filters are worked out every frame.
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local S = { on = true, master = 1 }
-- { asset id, pitch in Hz, loop start, loudness fix } — measured in Studio so each one matches the website's level
-- (a Web Audio oscillator peaks at 1: RMS .707 for sine, 1 for square, .577 for sawtooth and triangle)
local WAVES = {
	sine = { { 77236520023586, 55, .5, 1.39 }, { 80667210037203, 220, .5, 5.05 }, { 132947335843282, 880, .1, 1.11 } },
	square = { { 97552010667898, 55, .1, 1.33 }, { 74618729036752, 220, .1, 1.33 }, { 84443109338995, 880, .1, 1.36 }, { 75821235022443, 3520, .1, 1.44 } },
	sawtooth = { { 126685646665553, 55, .1, 1.27 }, { 84350880162690, 220, .1, 1.31 }, { 113481681959668, 880, .1, 1.39 }, { 99435530246652, 3520, .1, 1.52 } },
	triangle = { { 79894731107796, 55, .1, 1.11 }, { 117527407348219, 220, .1, 1.12 }, { 105894563882047, 880, .1, 1.1 }, { 76084044165895, 3520, .1, 1.13 } },
}
local NOISE = { 138078479, 0, .1, 6.4, 2.8 } -- "White Noise (loopable)"
local LOOPLEN = .8 -- 44 waves at 55 Hz, 176 at 220, 704 at 880, 2816 at 3520: loops without a click
local FT = { lowpass = Enum.AudioFilterType.Lowpass12dB, highpass = Enum.AudioFilterType.Highpass12dB, bandpass = Enum.AudioFilterType.Bandpass, peaking = Enum.AudioFilterType.Peak, notch = Enum.AudioFilterType.Notch, lowshelf = Enum.AudioFilterType.LowShelf, highshelf = Enum.AudioFilterType.HighShelf }
local T0 = os.clock()
function S.now() return os.clock() - T0 end

----------------------------------------------------------------- AudioParam
local Param = {}; Param.__index = Param
local seq = 0
local function newParam(v) return setmetatable({ value = v, ev = {}, mods = {} }, Param) end
S.param = newParam
function Param:get(t)
	local pv, pt, tg = self.value, -math.huge, nil
	for _, e in ipairs(self.ev) do
		if e.k == "lin" or e.k == "exp" then
			if tg then pv = tg.v + (tg.from - tg.v) * math.exp(-(pt - tg.t) / tg.tc); tg = nil end
			if t < e.t then
				if pt == -math.huge or e.t <= pt then return e.v end
				local k = math.clamp((t - pt) / (e.t - pt), 0, 1)
				if e.k == "lin" then pv = pv + (e.v - pv) * k
				elseif pv > 0 and e.v > 0 then pv = pv * (e.v / pv) ^ k end
				return pv + self:modAt(t)
			end
			pv, pt = e.v, e.t
		else
			if t < e.t then break end
			if tg then pv = tg.v + (tg.from - tg.v) * math.exp(-(e.t - tg.t) / tg.tc); tg = nil end
			if e.k == "set" then pv = e.v else tg = { v = e.v, t = e.t, tc = math.max(1e-4, e.tc), from = pv } end
			pt = e.t
		end
	end
	if tg then pv = tg.v + (tg.from - tg.v) * math.exp(-(t - tg.t) / tg.tc) end
	return pv + self:modAt(t)
end
function Param:modAt(t)
	local s = 0
	for _, m in ipairs(self.mods) do
		local o = m.osc
		local ph = o.frequency:get(t) * (t - (o.startT or 0))
		local w
		if o.type == "square" then w = (ph % 1) < .5 and 1 or -1
		elseif o.type == "sawtooth" then w = 2 * (ph % 1) - 1
		elseif o.type == "triangle" then w = 1 - 4 * math.abs((ph + .25) % 1 - .5)
		else w = math.sin(2 * math.pi * ph) end
		s += w * (m.depth and m.depth.gain:get(t) or 1)
	end
	return s
end
-- forget what's already happened so per-frame setTargetAtTime calls don't pile up
function Param:prune()
	local now = S.now()
	local keep, lastPast = {}, nil
	for _, e in ipairs(self.ev) do if e.t <= now then lastPast = e else table.insert(keep, e) end end
	if not lastPast then return end
	local cur = self:get(now) - self:modAt(now)
	seq += 1
	local new = { { k = "set", v = cur, t = now, n = seq } }
	if lastPast.k == "tgt" then seq += 1; table.insert(new, { k = "tgt", v = lastPast.v, t = now, tc = lastPast.tc, n = seq }) end
	for _, e in ipairs(keep) do table.insert(new, e) end
	self.ev = new
end
local function add(self, e) if #self.ev > 6 then self:prune() end seq += 1; e.n = seq; table.insert(self.ev, e); table.sort(self.ev, function(a, b) if a.t == b.t then return a.n < b.n end return a.t < b.t end) return self end
function Param:setValueAtTime(v, t) return add(self, { k = "set", v = v, t = t }) end
function Param:linearRampToValueAtTime(v, t) return add(self, { k = "lin", v = v, t = t }) end
function Param:exponentialRampToValueAtTime(v, t) return add(self, { k = "exp", v = v, t = t }) end
function Param:setTargetAtTime(v, t, tc) self:prune(); local now = S.now(); if t < now then t = now end return add(self, { k = "tgt", v = v, t = t, tc = tc }) end
function Param:cancelScheduledValues(t) local k = {} for _, e in ipairs(self.ev) do if e.t < t then table.insert(k, e) end end self.ev = k return self end
function Param:set(v) self.ev = {}; self.value = v end -- like `param.value = v`
-- like lfo.connect(depthGain).connect(param)
function Param:addMod(osc, depth) table.insert(self.mods, { osc = osc, depth = depth }) end

----------------------------------------------------------------- nodes
local voices = {}
local Src = {}; Src.__index = Src
function S.osc(type, freq) return setmetatable({ kind = "osc", type = type or "sine", frequency = newParam(freq or 440), outs = {} }, Src) end
-- a noise buffer: dur seconds (or looping), shape(frac) = the amplitude the website wrote into the buffer
function S.buffer(dur, shape, loop) return setmetatable({ kind = "noise", type = "noise", dur = dur, shape = shape, loop = loop, frequency = newParam(240), outs = {} }, Src) end
function S.gain(v) return { kind = "gain", gain = newParam(v or 1) } end
function S.filter(type, freq, Q) return { kind = "filter", type = type, frequency = newParam(freq or 350), Q = newParam(Q or 1), gain = newParam(0) } end
-- src.connect(a).connect(b)... → S.connect(src, a, b, ...)
function S.connect(src, ...) table.insert(src.outs, { ... }) return src end
function Src:start(t)
	if not S.on then return end
	self.startT = t or S.now()
	if self.kind == "noise" and not self.loop then self.stopT = self.stopT or (self.startT + self.dur) end
	for _, chain in ipairs(self.outs) do table.insert(voices, { src = self, chain = chain }) end
	if #self.outs == 0 then self.lfoOnly = true end
end
function Src:stop(t) self.stopT = t or S.now() end

----------------------------------------------------------------- players
local bus, pool, folder
local function ensureBus()
	if bus then return end
	folder = Instance.new("Folder"); folder.Name = "BJSynth"; folder.Parent = SoundService
	bus = Instance.new("AudioFader"); bus.Name = "Bus"; bus.Parent = folder
	local out = Instance.new("AudioDeviceOutput"); out.Parent = folder
	local w = Instance.new("Wire"); w.SourceInstance = bus; w.TargetInstance = out; w.Parent = folder
	pool = {}
end
local function pickWave(type, f0)
	if type == "noise" then return NOISE end
	local list = WAVES[type] or WAVES.sine
	local best = list[1]
	for _, w in ipairs(list) do if f0 >= w[2] * .7 then best = w end end -- the nearest tone at or just under the wanted pitch
	return best
end
local function wire(a, b) local w = Instance.new("Wire"); w.SourceInstance = a; w.TargetInstance = b; w.Parent = a end
-- players are kept per tone, so a sound never waits for its file to load
local function newPlayer(w)
	ensureBus()
	local ap = Instance.new("AudioPlayer"); ap.Asset = "rbxassetid://" .. w[1]; ap.Looping = true; ap.Volume = 0; ap.Parent = folder
	local f1 = Instance.new("AudioFilter"); f1.FilterType = Enum.AudioFilterType.Peak; f1.Gain = 0; f1.Parent = ap
	local f2 = Instance.new("AudioFilter"); f2.FilterType = Enum.AudioFilterType.Peak; f2.Gain = 0; f2.Parent = ap
	local fd = Instance.new("AudioFader"); fd.Volume = w[4]; fd.Parent = ap
	wire(ap, f1); wire(f1, f2); wire(f2, fd); wire(fd, bus)
	local ls = w[3]; local le = ls + (w[5] or LOOPLEN)
	ap.LoopRegion = NumberRange.new(ls, le); ap.PlaybackRegion = NumberRange.new(ls, le)
	return { ap = ap, f = { f1, f2 }, w = w }
end
local function take(w) ensureBus(); local list = pool[w] if list and #list > 0 then return table.remove(list) end return newPlayer(w) end
local function give(p)
	p.ap:Stop(); p.ap.Volume = 0
	for _, f in ipairs(p.f) do f.FilterType = Enum.AudioFilterType.Peak; f.Gain = 0 end
	pool[p.w] = pool[p.w] or {}; table.insert(pool[p.w], p)
end
-- load every tone once, two players each
function S.preload()
	ensureBus()
	local all = { NOISE }
	for _, list in pairs(WAVES) do for _, w in ipairs(list) do table.insert(all, w) end end
	for _, w in ipairs(all) do pool[w] = pool[w] or {}; while #pool[w] < 2 do table.insert(pool[w], newPlayer(w)) end end
end
S.setAsset = function() S.preload() end
function S.stopAll() for _, v in ipairs(voices) do v.src.stopT = 0 end end

local function begin(v, t)
	local src = v.src
	local w = pickWave(src.type, src.frequency:get(t))
	local p = take(w); v.p = p; v.base = w[2]
	p.ap.TimePosition = w[3] + (src.type == "noise" and math.random() * 2 or 0)
	local fi = 0
	for _, n in ipairs(v.chain) do
		if n.kind == "filter" and fi < 2 then fi += 1; v["f" .. fi] = n; p.f[fi].FilterType = FT[n.type] or Enum.AudioFilterType.Peak end
	end
end
local function update(v, t)
	local src, p = v.src, v.p
	local vol = S.master
	for _, n in ipairs(v.chain) do if n.kind == "gain" then vol *= math.max(0, n.gain:get(t)) end end
	if src.type == "noise" then
		if src.shape and not src.loop then vol *= math.abs(src.shape(math.clamp((t - src.startT) / src.dur, 0, 1))) end
		p.ap.PlaybackSpeed = 1
	else
		p.ap.PlaybackSpeed = math.clamp(src.frequency:get(t) / v.base, .01, 20)
	end
	p.ap.Volume = math.clamp(vol, 0, 3)
	for i = 1, 2 do
		local n = v["f" .. i]
		if n then
			p.f[i].Frequency = math.clamp(n.frequency:get(t), 20, 20000)
			p.f[i].Q = math.clamp(n.Q:get(t), .1, 10)
			if n.type == "peaking" or n.type == "lowshelf" or n.type == "highshelf" then p.f[i].Gain = n.gain:get(t) end
		end
	end
end
RunService.Heartbeat:Connect(function()
	if #voices == 0 then return end
	local t = S.now()
	for i = #voices, 1, -1 do
		local v = voices[i]
		local src = v.src
		if (src.stopT and t >= src.stopT) or not S.on then
			if v.p then give(v.p) end
			table.remove(voices, i)
		elseif t >= src.startT then
			if not v.p then begin(v, t); update(v, t); v.p.ap:Play() else update(v, t) end
		end
	end
end)

----------------------------------------------------------------- the website's helpers
-- 3d-common.js tone(f1, f2, d, type='square', v=.08, delay=0)
function S.tone(f1, f2, d, type, v, delay)
	if not S.on then return end
	local t = S.now() + (delay or 0)
	local o = S.osc(type or "square"); o.frequency:setValueAtTime(f1, t); o.frequency:exponentialRampToValueAtTime(math.max(20, f2), t + d)
	local g = S.gain(0); g.gain:setValueAtTime(v or .08, t); g.gain:exponentialRampToValueAtTime(.0001, t + d)
	S.connect(o, g); o:start(t); o:stop(t + d + .03)
end
-- 3d-common.js noise(d, v=.2, lp=1500): white noise fading out in a straight line, through a lowpass
function S.noise(d, v, lp, pow, delay, ftype)
	if not S.on then return end
	local t = S.now() + (delay or 0)
	pow = pow or 1
	local s = S.buffer(d, function(k) return (1 - k) ^ pow end)
	local f = S.filter(ftype or "lowpass", lp or 1500)
	local g = S.gain(v or .2)
	S.connect(s, f, g); s:start(t)
end
-- kart.js beep(f, d, v=.12, type='square')
function S.beep(f, d, v, type) S.tone(f, f, d, type or "square", v or .12) end
return S
