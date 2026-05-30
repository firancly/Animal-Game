local CollectionService = game:GetService("CollectionService")

local function hatchAnimalEgg(player: Player, animalTemplate: Model, farmZonePart: Part)
	local newAnimal = animalTemplate:Clone()

	newAnimal:SetAttribute("Player", player.Name)

	newAnimal.Parent = workspace.Farms:FindFirstChild(player.Name)
			and workspace.Farms:FindFirstChild(player.Name):FindFirstChild("Farm")
		or workspace.Farms
	newAnimal:PivotTo(farmZonePart.CFrame + Vector3.new(0, 3, 0))

	-- 1. SET THE MODEL'S PRIMARY PART
	-- Ensure the model explicitly knows its root part is the main physical driver
	local rootPart = newAnimal:WaitForChild("HumanoidRootPart") :: BasePart
	newAnimal.PrimaryPart = rootPart

	-- 2. ASSIGN RANDOM WEIGHT AND TYPE ATTRIBUTES
	local randomWeight = math.round((math.random() * 15 + 5) * 10) / 10 -- Generates weight between 5.0 and 20.0 kg
	newAnimal:SetAttribute("Weight", randomWeight)
	newAnimal:SetAttribute("AnimalType", "Dogg") -- Make sure it matches your config key!

	-- 3. HAND PHYSICS OWNERSHIP TO THE PLAYER
	-- This allows the client's LocalScript to successfully use MoveTo()
	if player and player:IsA("Player") then
		rootPart:SetNetworkOwner(player)
	else
		rootPart:SetNetworkOwner(nil) -- Fallback to server if no player object passed
	end
end

-- Testing it properly with an actual player from the game
task.wait(3) -- Give yourself time to spawn in before the test runs
local Players = game:GetService("Players")
local activePlayers = Players:GetPlayers()

if #activePlayers > 0 then
	-- Run it 2 times to see multiple animals spawn and move independently
	for _ = 1, 2 do
		hatchAnimalEgg(activePlayers[1], game.ReplicatedStorage.Animals.Dogg, game.Workspace.Farms.Ow0.Farm)
		task.wait(1) -- Wait 1 second between each spawn
	end
else
	warn("No player found in time to assign network ownership for the test!")
end
