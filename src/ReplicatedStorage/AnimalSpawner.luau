local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local AnimalSpawner = {}
local animalTemplates = ReplicatedStorage:WaitForChild("Animals")

-- Centralized Spawner Function (Our core React-like functional component)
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

	-- 3. INITIALIZE STATE ATTRIBUTES & TAGS
	animalClone:SetAttribute("Player", player.Name)
	animalClone:SetAttribute("AnimalType", animalType)

	-- Calculate random physical traits (e.g., weight between 5.0 and 20.0 kg)
	local randomWeight = math.round((math.random() * 15 + 5) * 10) / 10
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

	print(string.format("✨ [AnimalSpawner] Successfully initialized %s for %s", animalType, player.Name))
	return animalClone
end

return AnimalSpawner
