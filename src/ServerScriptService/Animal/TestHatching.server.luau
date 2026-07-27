local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimalSpawner = require(ReplicatedStorage:WaitForChild("AnimalSpawner"))

task.wait(3) -- Wait for player to load
local player = game:GetService("Players"):GetPlayers()[1]

if player then
	local farmsFolder = workspace:FindFirstChild("Farms")
	local playerPlotFolder = farmsFolder and farmsFolder:FindFirstChild("Ow0") -- Your test plot folder name
	local farmZone = playerPlotFolder and playerPlotFolder:FindFirstChild("Farm") :: Part?

	if farmZone then
		-- Spawn 2 test dogs that natively update your plot attributes and are fully tracked!
		local spawnLocation = farmZone.CFrame + Vector3.new(0, 3, 0)

		AnimalSpawner.spawn(player, "Dogg", spawnLocation, farmZone)
		task.wait(1)
		AnimalSpawner.spawn(player, "Dogg", spawnLocation, farmZone)
	end
end
