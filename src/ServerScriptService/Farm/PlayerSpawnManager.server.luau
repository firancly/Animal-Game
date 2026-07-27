local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlotUtils = require(ReplicatedStorage.PlotUtils)

local SPAWN_WAIT_TIMEOUT = 10 -- seconds to allow plot assignment to land

local function waitForPlot(player: Player, timeout: number): Instance?
	local plot = PlotUtils.getPlotForPlayer(player)
	local elapsed = 0
	while not plot and elapsed < timeout do
		task.wait(0.5)
		elapsed += 0.5
		plot = PlotUtils.getPlotForPlayer(player)
	end
	return plot
end

local function setupSpawnLocation(player: Player)
	local plot = waitForPlot(player, SPAWN_WAIT_TIMEOUT)
	if not plot then
		warn(string.format("⚠️ Could not find a plot to spawn %s at!", player.Name))
		return
	end

	local spawnGate = plot:FindFirstChild("SpawnGate") :: BasePart?
	if not spawnGate then
		warn(string.format("⚠️ Plot for %s has no SpawnGate part!", player.Name))
		return
	end

	-- Reuse one SpawnLocation per plot instead of creating a new one every join
	local spawnLocation = plot:FindFirstChild("PlayerSpawnLocation") :: SpawnLocation?
	if not spawnLocation then
		spawnLocation = Instance.new("SpawnLocation")
		spawnLocation.Name = "PlayerSpawnLocation"
		spawnLocation.Anchored = true
		spawnLocation.CanCollide = false
		spawnLocation.Transparency = 1
		spawnLocation.Size = Vector3.new(6, 1, 6)
		spawnLocation.CFrame = spawnGate.CFrame
		spawnLocation.Parent = plot
	end

	player.RespawnLocation = spawnLocation

	-- If CharacterAutoLoads is off, spawn them now that RespawnLocation is set
	if not player.Character then
		player:LoadCharacter()
	end
end

Players.PlayerAdded:Connect(setupSpawnLocation)

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(setupSpawnLocation, player)
end
