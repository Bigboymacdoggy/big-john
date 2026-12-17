-- The website's John animations: arms swing when he walks, both arms shoot up when he's in the air,
-- a little bob when he runs. Legs stay still, like on the website. Angles are the website's own numbers.
local A = {}
local ray = RaycastParams.new(); ray.FilterType = Enum.RaycastFilterType.Exclude

-- website arm angle (three.js rotation.x, negative = forward/up) to our R6 shoulders
function A.arms(model, left, right)
	local t = model:FindFirstChild("Torso"); if not t then return end
	local rs, ls = t:FindFirstChild("Right Shoulder"), t:FindFirstChild("Left Shoulder")
	if rs then rs.Transform = CFrame.Angles(0, 0, -right) end
	if ls then ls.Transform = CFrame.Angles(0, 0, left) end
end
function A.legs(model, left, right)
	local t = model:FindFirstChild("Torso"); if not t then return end
	local rh, lh = t:FindFirstChild("Right Hip"), t:FindFirstChild("Left Hip")
	if rh then rh.Transform = CFrame.Angles(0, 0, -(right or 0)) end
	if lh then lh.Transform = CFrame.Angles(0, 0, left or 0) end
end
function A.body(model, bob, lean)
	local hrp = model:FindFirstChild("HumanoidRootPart"); local j = hrp and hrp:FindFirstChild("RootJoint"); if not j then return end
	j.Transform = CFrame.new(0, 0, bob or 0) * CFrame.Angles(lean or 0, 0, 0) -- RootJoint's frame is turned, its Z is up
end

-- one character, one frame. t = seconds
function A.step(model, t)
	local hrp = model:FindFirstChild("HumanoidRootPart"); if not hrp then return end
	local fixL, fixR = model:GetAttribute("ArmL"), model:GetAttribute("ArmR")
	if fixL or fixR then A.arms(model, fixL or 0, fixR or 0); A.body(model, 0, model:GetAttribute("Lean") or 0); return end
	local v = hrp.AssemblyLinearVelocity
	ray.FilterDescendantsInstances = { model }
	local ground = workspace:Raycast(hrp.Position, Vector3.new(0, -6.2, 0), ray) ~= nil
	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum and hum:GetState() == Enum.HumanoidStateType.Freefall then ground = false end
	if hum and (hum:GetState() == Enum.HumanoidStateType.Jumping) then ground = false end
	local speed = Vector3.new(v.X, 0, v.Z).Magnitude
	local moving = speed > 2 and ground
	local sw = moving and math.sin(t * 1000 / 90) or 0
	if ground then A.arms(model, sw * .8, -sw * .8) else A.arms(model, -2.6, -2.6) end
	A.body(model, moving and speed > 18 and math.abs(sw) * .3 or 0, 0)
	A.legs(model, 0, 0)
end
return A
