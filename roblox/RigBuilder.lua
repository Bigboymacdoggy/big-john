-- Builds the John character exactly like the website's 3D John (five-nights/models.js makeJohn):
-- rounded head with the face, rounded torso with a cream belly, metal hip/knee/neck joints,
-- upper and lower arms with metal hands, thighs, shins and metal feet. Website metres x K = studs.
-- It is an R6 rig underneath (invisible Torso, Head, arms and legs) so Roblox animations work.
local K = 2.5
local FUR, DARK = Color3.fromRGB(200, 16, 46), Color3.fromRGB(122, 10, 28)
local METAL, METALD, CREAM = Color3.fromRGB(109, 111, 117), Color3.fromRGB(60, 61, 66), Color3.fromRGB(233, 220, 196)

local function v(x, y, z) return Vector3.new(x * K, y * K, -z * K) end -- website faces +z, Roblox faces -z
local function rbox(size, r)
	r = math.min(r, size.X / 2 - .01, size.Y / 2 - .01, size.Z / 2 - .01)
	local parts = {}
	local function P(sz, cf, shape) local p = Instance.new("Part"); p.Size = sz; p.CFrame = cf; if shape then p.Shape = shape end; p.Anchored = true; p.Parent = workspace; table.insert(parts, p) return p end
	P(Vector3.new(size.X, size.Y - 2 * r, size.Z - 2 * r), CFrame.new())
	P(Vector3.new(size.X - 2 * r, size.Y, size.Z - 2 * r), CFrame.new())
	P(Vector3.new(size.X - 2 * r, size.Y - 2 * r, size.Z), CFrame.new())
	local hx, hy, hz = size.X / 2 - r, size.Y / 2 - r, size.Z / 2 - r
	for _, a in ipairs({ -1, 1 }) do for _, b in ipairs({ -1, 1 }) do
		P(Vector3.new(2 * hx, 2 * r, 2 * r), CFrame.new(0, a * hy, b * hz), Enum.PartType.Cylinder)
		P(Vector3.new(2 * hy, 2 * r, 2 * r), CFrame.new(a * hx, 0, b * hz) * CFrame.Angles(0, 0, math.pi / 2), Enum.PartType.Cylinder)
		P(Vector3.new(2 * hz, 2 * r, 2 * r), CFrame.new(a * hx, b * hy, 0) * CFrame.Angles(0, math.pi / 2, 0), Enum.PartType.Cylinder)
		for _, c in ipairs({ -1, 1 }) do P(Vector3.new(2 * r, 2 * r, 2 * r), CFrame.new(a * hx, b * hy, c * hz), Enum.PartType.Ball) end
	end end
	local main = table.remove(parts, 1)
	local u = main:UnionAsync(parts, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	for _, p in ipairs(parts) do p:Destroy() end main:Destroy()
	u.UsePartColor = true
	return u
end

return function()
	local m = Instance.new("Model"); m.Name = "StarterCharacter"; m:SetAttribute("JohnRig", true)
	local body = Instance.new("Folder"); body.Name = "Body"; body.Parent = m
	local function core(name, size, pos) local p = Instance.new("Part"); p.Name = name; p.Size = size; p.CFrame = CFrame.new(pos); p.Transparency = 1; p.TopSurface = 0; p.BottomSurface = 0; p.Parent = m return p end
	-- R6 skeleton, sized to the website John (feet at 0, hips 1.05 m, shoulders 1.78 m, head pivot 2.02 m)
	local hipY, shY, neckY = 1.05 * K, 1.78 * K, 2.02 * K
	local torsoC = (hipY + 1.88 * K) / 2
	local hrp = core("HumanoidRootPart", Vector3.new(2, 1.88 * K - hipY, 1), Vector3.new(0, torsoC, 0)); hrp.CanCollide = false
	local torso = core("Torso", Vector3.new(2, 1.88 * K - hipY, 1), Vector3.new(0, torsoC, 0))
	local legs, arms = {}, {}
	for _, sx in ipairs({ -1, 1 }) do
		legs[sx] = core(sx < 0 and "Left Leg" or "Right Leg", Vector3.new(1, hipY, 1), Vector3.new(sx * .22 * K, hipY / 2, 0))
		local armLen = shY - .61 * K
		arms[sx] = core(sx < 0 and "Left Arm" or "Right Arm", Vector3.new(1, armLen, 1), Vector3.new(sx * .55 * K, shY - armLen / 2, 0))
		legs[sx].CanCollide = false; arms[sx].CanCollide = false
	end
	-- visible pieces
	local function vis(name, part, slot, col, mat, limb)
		part.Name = name; part.Color = col; part.Material = mat or Enum.Material.SmoothPlastic
		part.CanCollide = false; part.CanQuery = false; part.CanTouch = false; part.Massless = true; part.CastShadow = true; part.Anchored = false
		part:SetAttribute("Slot", slot); part:SetAttribute("Limb", limb.Name); part.Parent = body
		return part
	end
	local function boxAt(name, size, r, pos, slot, col, limb, mat) local u = rbox(v(size[1], size[2], size[3]) * Vector3.new(1, 1, -1), r * K); u.CFrame = CFrame.new(v(pos[1], pos[2], pos[3])) return vis(name, u, slot, col, mat, limb) end
	local function cyl(name, radius, len, pos, axis, col, limb)
		local p = Instance.new("Part"); p.Shape = Enum.PartType.Cylinder; p.Size = Vector3.new(len * K, radius * 2 * K, radius * 2 * K)
		p.CFrame = CFrame.new(v(pos[1], pos[2], pos[3])) * (axis == "y" and CFrame.Angles(0, 0, math.pi / 2) or axis == "z" and CFrame.Angles(0, math.pi / 2, 0) or CFrame.new())
		return vis(name, p, "metal", col or METAL, Enum.Material.Metal, limb)
	end
	local function ball(name, radius, pos, limb) local p = Instance.new("Part"); p.Shape = Enum.PartType.Ball; p.Size = Vector3.one * radius * 2 * K; p.CFrame = CFrame.new(v(pos[1], pos[2], pos[3])); return vis(name, p, "metal", METAL, Enum.Material.Metal, limb) end
	for _, sx in ipairs({ -1, 1 }) do
		local L = legs[sx]
		boxAt("Thigh", { .36, .5, .38 }, .06, { sx * .22, .78, 0 }, "dark", DARK, L)
		cyl("Knee", .07, .3, { sx * .22, .5, 0 }, "x", METAL, L)
		boxAt("Shin", { .34, .44, .36 }, .06, { sx * .22, .26, 0 }, "dark", DARK, L)
		boxAt("Foot", { .4, .12, .52 }, .05, { sx * .22, .06, .06 }, "metal", METALD, L, Enum.Material.Metal)
		local A = arms[sx]
		ball("Shoulder", .1, { sx * .55, 1.78, 0 }, A)
		boxAt("UpperArm", { .26, .48, .28 }, .05, { sx * .55, 1.48, 0 }, "fur_arm", FUR, A)
		ball("Elbow", .07, { sx * .55, 1.2, 0 }, A)
		boxAt("Forearm", { .22, .42, .24 }, .05, { sx * .55, .96, .04 }, "fur_arm", FUR, A)
		boxAt("Hand", { .2, .18, .2 }, .05, { sx * .55, .7, .06 }, "metal", METALD, A, Enum.Material.Metal)
	end
	cyl("Hip", .08, .6, { 0, 1.05, 0 }, "x", METAL, torso)
	boxAt("TorsoFur", { .9, .8, .52 }, .12, { 0, 1.48, 0 }, "fur_torso", FUR, torso)
	boxAt("Belly", { .6, .5, .06 }, .03, { 0, 1.42, .27 }, "belly", CREAM, torso)
	cyl("Neck", .105, .2, { 0, 1.96, 0 }, "y", METAL, torso)
	-- the head is the real Head part, so hats and the face sit on it
	local head = rbox(v(.78, .66, .7) * Vector3.new(1, 1, -1), .2 * K); head.Name = "Head"; head.Color = FUR; head.Material = Enum.Material.SmoothPlastic
	head.CFrame = CFrame.new(v(0, 2.38, 0)); head.CanCollide = false; head.Anchored = false; head:SetAttribute("Slot", "fur_head"); head.Parent = m
	-- weld the visible pieces to the skeleton
	local limbs = { [torso.Name] = torso }; for _, sx in ipairs({ -1, 1 }) do limbs[legs[sx].Name] = legs[sx]; limbs[arms[sx].Name] = arms[sx] end
	for _, p in ipairs(body:GetChildren()) do local limb = limbs[p:GetAttribute("Limb")]; local w = Instance.new("Weld"); w.Part0 = limb; w.Part1 = p; w.C0 = limb.CFrame:ToObjectSpace(p.CFrame); w.Parent = p end
	-- R6 joints (Animate needs these names)
	local function motor(name, p0, p1, c0, c1) local j = Instance.new("Motor6D"); j.Name = name; j.Part0 = p0; j.Part1 = p1; j.C0 = c0; j.C1 = c1; j.Parent = p0 end
	local R, Lr = CFrame.Angles(0, math.pi / 2, 0), CFrame.Angles(0, -math.pi / 2, 0)
	local ROOT = CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0)
	motor("RootJoint", hrp, torso, ROOT, ROOT)
	motor("Neck", torso, head, CFrame.new(0, neckY - torsoC, 0) * ROOT.Rotation, CFrame.new(0, -(2.38 * K - neckY), 0) * ROOT.Rotation)
	for _, sx in ipairs({ -1, 1 }) do
		local rot = sx > 0 and R or Lr
		motor(sx > 0 and "Right Hip" or "Left Hip", torso, legs[sx], CFrame.new(sx * .22 * K, hipY - torsoC, 0) * rot, CFrame.new(0, hipY / 2, 0) * rot)
		motor(sx > 0 and "Right Shoulder" or "Left Shoulder", torso, arms[sx], CFrame.new(sx * .55 * K, shY - torsoC, 0) * rot, CFrame.new(0, arms[sx].Size.Y / 2, 0) * rot)
	end
	local hum = Instance.new("Humanoid"); hum.RigType = Enum.HumanoidRigType.R6; hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None; hum.Parent = m
	m.PrimaryPart = hrp
	return m
end
