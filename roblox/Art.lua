-- The website's pictures, uploaded to Roblox: John's head in every colour, the hats, the suits and the game icons.
local Art = {}
Art.HEAD = {
	["#c8102e"] = 120389560441238, ["#e0569b"] = 96412466654140, ["#f26b1d"] = 73325310360570, ["#e8b31a"] = 74820422790307,
	["#7cc63a"] = 80259740619958, ["#2f9d55"] = 107482739759281, ["#1fa8a0"] = 125129909092149, ["#2f6fd6"] = 104373701510331,
	["#7b3fd1"] = 120382504849303, ["#8a5a34"] = 113248142789751, ["#8c8c96"] = 100574252305204, ["#2a2a30"] = 111968041576619,
}
Art.HAT = { beanie = 82547329132460, bow = 105186434837658, cap = 96932617447081, chef = 127900464967045, cowboy = 131084986549035,
	crown = 89918840107038, halo = 127638384194447, party = 133171452229122, tophat = 109781045127473 }
Art.SUIT = { football = 88697630225627, hoodie = 126319381677905, none = 87253049279531, suit = 99942684207547, tracksuit = 104162893026449, tux = 96232854932963 }
Art.ICON = { back = 97214078506125, battle = 98309332314560, bowl = 136447101918002, connect4 = 136447101918002, chess = 110810417833998,
	jd = 90102007808549, jta = 131349246605082, jump = 73392506160232, kart = 137121858311027, obby = 74606782324074, pac = 124571935790127,
	rag = 110076252558441, run = 135898973637274, tris = 125589288585310, wordle = 127125010081828 }
Art.TRIS = { I = 106377360944757, J = 135779888287202, L = 124790773315395, O = 129224576456245, S = 121678067617148, T = 87491555323543, Z = 133967358958968 }
Art.FLAPPY = { grass = 103484656590663 }
Art.PAC = { maze = 105424402077174, slice = 125103446089091, pizza = 77996120106651, bonus = 139677491494552 }
Art.CREW = { scared = 96675934647279, scaredFlash = 74085487782682 }
Art.JD = { spike = 96801685755910, pad = 80509414061834, ship = 106176842600082 }
Art.JUMP = { rocket = 126998928290011 }
Art.UI = { backspace = 100889475681428, gear = 122975557396088, stats = 131424225843674 }
function Art.id(n) return "rbxassetid://" .. tostring(n) end

local function hexRGB(h) local n = tonumber(h:sub(2), 16) or 0 return math.floor(n / 65536), math.floor(n / 256) % 256, n % 256 end
local function shade(h, a) local r, g, b = hexRGB(h) local c = function(v) return math.clamp(v + a, 0, 255) end return Color3.fromRGB(c(r), c(g), c(b)) end

-- John's head (and hat) as a picture, the same square framing as the website: the head fills the bottom 64% wide
function Art.head(parent, look, size, props)
	look = look or {}
	local f = Instance.new("Frame"); f.BackgroundTransparency = 1; f.Size = UDim2.fromOffset(size, size)
	for k, v in pairs(props or {}) do f[k] = v end
	local h = Instance.new("ImageLabel"); h.Name = "Head"; h.BackgroundTransparency = 1; h.Size = UDim2.fromScale(1, 1)
	h.Image = Art.id(Art.HEAD[look.c or "#c8102e"] or Art.HEAD["#c8102e"]); h.ZIndex = f.ZIndex; h.Parent = f
	if look.h and Art.HAT[look.h] then
		local t = Instance.new("ImageLabel"); t.Name = "Hat"; t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, 1)
		t.Image = Art.id(Art.HAT[look.h]); t.ZIndex = f.ZIndex + 1; t.Parent = f
	end
	f.Parent = parent
	return f
end
-- just the face, cropped tight (for small icons like the website's 38px head-icon)
function Art.icon(parent, look, size, props)
	local clip = Instance.new("Frame"); clip.BackgroundTransparency = 1; clip.ClipsDescendants = false; clip.Size = UDim2.fromOffset(size, size)
	for k, v in pairs(props or {}) do clip[k] = v end
	-- head occupies x .18-.82, y ~.30-.99 of the square; scale so the head fills the icon
	local s = size / .64
	local inner = Art.head(clip, look, s, { Position = UDim2.fromOffset(-(s - size) / 2, size - s * .99 + 1), ZIndex = clip.ZIndex })
	clip.Parent = parent
	return clip, inner
end
-- the avatar page bust: suit and shoulders with the head on top
function Art.bust(parent, look, size, props)
	look = look or {}
	local f = Instance.new("Frame"); f.BackgroundTransparency = 1; f.Size = UDim2.fromOffset(size, size)
	for k, v in pairs(props or {}) do f[k] = v end
	local s = look.s or "none"
	local body = Instance.new("ImageLabel"); body.BackgroundTransparency = 1; body.Size = UDim2.fromScale(1, 1); body.Image = Art.id(Art.SUIT[s] or Art.SUIT.none); body.ZIndex = f.ZIndex
	local col = look.c or "#c8102e"
	if s == "none" then local r, g, b = hexRGB(col) body.ImageColor3 = Color3.fromRGB(r, g, b)
	elseif s == "hoodie" then local c = shade(col, -40) body.ImageColor3 = Color3.new(math.min(1, c.R * 255 / 215), math.min(1, c.G * 255 / 215), math.min(1, c.B * 255 / 215)) end
	body.Parent = f
	-- head: website draws it at 46% width, raised by 18%; our head pictures are 64% wide
	local hs = .46 / .64
	Art.head(f, look, 0, { Size = UDim2.fromScale(hs, hs), Position = UDim2.fromScale((1 - hs) / 2, .8172 - hs), ZIndex = f.ZIndex + 1 })
	for _, im in ipairs(f:GetDescendants()) do if im:IsA("ImageLabel") and im.Parent ~= f then im.ZIndex = f.ZIndex + (im.Name == "Hat" and 2 or 1) end end
	f.Parent = parent
	return f
end
return Art
