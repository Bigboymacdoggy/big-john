-- Plays the website's John animations on every John in the game (players and the crew), on this computer.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local A = require(game:GetService("ReplicatedStorage"):WaitForChild("BJ"):WaitForChild("JohnAnim"))
RunService.Stepped:Connect(function(t)
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		if c and c:GetAttribute("JohnRig") then A.step(c, t) end
	end
	for _, m in ipairs(CS:GetTagged("JohnNPC")) do if m:IsDescendantOf(workspace) and not m:GetAttribute("NoAnim") then A.step(m, t) end end
end)
