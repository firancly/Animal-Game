----local ReplicatedStorage = game.ReplicatedStorage
----local tool = script.Parent

----tool.Activated:Connect(function()
----	local egg = tool.Egg
----	local animalType = egg:GetAttribute("AnimalType")
	
----	local animalCopy = ReplicatedStorage.Animals[animalType]:Clone()
	
----	animalCopy.Parent = workspace
----	tool:Destroy()
----end)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local tool = script.Parent
local spawnEvent = ReplicatedStorage:WaitForChild("SpawnAnimalEvent")

-- The server listens for the event from the LocalScript
spawnEvent.OnServerEvent:Connect(function(player, clickPosition)
	-- Make sure the player actually has the tool equipped when firing
	if not tool:IsDescendantOf(player.Character) then return end

	local egg = tool:FindFirstChild("Egg")
	if not egg then return end

	local animalType = egg:GetAttribute("AnimalType")

	if animalType and ReplicatedStorage.Animals:FindFirstChild(animalType) then
		local dogCopy = ReplicatedStorage.Animals[animalType]:Clone()

		-- Use PivotTo with a CFrame made from your click Vector3 position
		dogCopy:PivotTo(CFrame.new(clickPosition))

		dogCopy.Parent = workspace.Farms.Ow0.Farm
		tool:Destroy() -- Destroys the tool after spawning
	else
		warn("Animal type not found: " .. tostring(animalType))
	end
end)
