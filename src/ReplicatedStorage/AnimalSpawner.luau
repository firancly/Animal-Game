local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local AnimalSpawner = {}
local animalTemplates = ReplicatedStorage:WaitForChild("Animals")
local AnimalConfig = require(ReplicatedStorage:WaitForChild("Configs"):WaitForChild("AnimalConfig"))

-- Centralized Spawner Function
function AnimalSpawner.spawn(player: Player, animalType: string, spawnCFrame: CFrame, farmPart: Part): Model?
	local sourceTemplate = animalTemplates:FindFirstChild(animalType)
	if not sourceTemplate then
		warn("❌ Animal template missing from ReplicatedStorage: " .. tostring(animalType))
		return nil
	end

	-- 1. CLONE AND PARENT
	local animalClone = sourceTemplate:Clone()
	animalClone:PivotTo(spawnCFrame)
	animalClone.Parent = farmPart

	-- 2. ENSURE COMPONENT RIG INTEGRITY
	local rootPart = animalClone:WaitForChild("HumanoidRootPart", 5) :: BasePart?
	if not rootPart then
		warn("❌ Missing HumanoidRootPart in template: " .. animalType)
		animalClone:Destroy()
		return nil
	end
	animalClone.PrimaryPart = rootPart

	-- 2b. ASSIGN COLLISION GROUP so it collides properly with the ground
	for _, part in ipairs(animalClone:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CollisionGroup = "Animals"
		end
	end

	-- 3. INITIALIZE STATE ATTRIBUTES & TAGS
	animalClone:SetAttribute("Player", player.Name)
	animalClone:SetAttribute("AnimalType", animalType)

	-- Calculate random physical traits (Replace with dedicated system later)
	local config = AnimalConfig[animalType]
	local randomWeight = math.round((math.random() * (config.MaxWeight - config.MinWeight) + config.MinWeight) * 10)
		/ 10
	animalClone:SetAttribute("Weight", randomWeight)

	-- Tag globally so CollectionService systems find it
	CollectionService:AddTag(animalClone, "Animal")

	-- 4. EXPLICITLY REASSIGN NETWORK PHYSICS GENERATION
	if rootPart then
		rootPart:SetNetworkOwner(player)
	end

	-- 5. INCREMENT PLOT COUNTER STATE
	local currentCount = farmPart:GetAttribute("CurrentAnimals") or 0
	farmPart:SetAttribute("CurrentAnimals", currentCount + 1)

	-- print(string.format("✨ [AnimalSpawner] Successfully initialized %s for %s", animalType, player.Name))
	return animalClone
end

return AnimalSpawner
