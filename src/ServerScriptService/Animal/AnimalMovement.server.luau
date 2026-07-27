local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local ANIMAL_TAG = "Animal"
local PLAYER_ATTRIBUTE = "Player"

local MAX_VISIBILITY_DISTANCE = 120 -- Studs from the owner before an animal stops moving
local CHECK_INTERVAL = 1.5

local trackedAnimals = {}

local function getRandomPointInZone(playerName: string, currentY: number): Vector3?
	local zonePart = workspace.Farms:FindFirstChild(playerName)
		and workspace.Farms:FindFirstChild(playerName):FindFirstChild("Farm") :: Part?
	if not zonePart then
		return nil
	end

	local size = zonePart.Size
	local cframe = zonePart.CFrame

	local randomX = (math.random() - 0.5) * (size.X - 5)
	local randomZ = (math.random() - 0.5) * (size.Z - 5)

	local targetPosition = cframe:PointToWorldSpace(Vector3.new(randomX, 0, randomZ))
	return Vector3.new(targetPosition.X, currentY, targetPosition.Z)
end

local function startTrackedWander(animal: Model, rootPart: BasePart, humanoid: Humanoid)
	trackedAnimals[animal] = true

	task.spawn(function()
		while trackedAnimals[animal] do
			local playerName = animal:GetAttribute(PLAYER_ATTRIBUTE)
			local owner = playerName and Players:FindFirstChild(playerName)
			local ownerRoot = owner
				and owner.Character
				and owner.Character:FindFirstChild("HumanoidRootPart") :: BasePart?

			if ownerRoot then
				local distance = (ownerRoot.Position - rootPart.Position).Magnitude

				if distance <= MAX_VISIBILITY_DISTANCE then
					local targetPos = playerName and getRandomPointInZone(playerName, rootPart.Position.Y)
					if targetPos then
						humanoid:MoveTo(targetPos)
						humanoid.MoveToFinished:Wait()
					end
					task.wait(math.random(2, 5))
				else
					task.wait(CHECK_INTERVAL)
				end
			else
				task.wait(CHECK_INTERVAL)
			end
		end
	end)
end

local function onAnimalAdded(animal: Instance)
	if not animal:IsA("Model") then
		return
	end
	local humanoid = animal:WaitForChild("Humanoid", 10) :: Humanoid?
	local rootPart = animal:WaitForChild("HumanoidRootPart", 10) :: BasePart?

	if humanoid and rootPart then
		startTrackedWander(animal, rootPart, humanoid)
	else
		warn(`{animal.Name}: NOT tracked — Humanoid={humanoid ~= nil}, HumanoidRootPart={rootPart ~= nil}`)
	end
end

CollectionService:GetInstanceAddedSignal(ANIMAL_TAG):Connect(onAnimalAdded)
CollectionService:GetInstanceRemovedSignal(ANIMAL_TAG):Connect(function(animal)
	trackedAnimals[animal] = nil

	local humanoid = animal:IsA("Model") and animal:FindFirstChild("Humanoid") :: Humanoid?
	local rootPart = animal:IsA("Model") and animal:FindFirstChild("HumanoidRootPart") :: BasePart?
	if humanoid and rootPart then
		humanoid:MoveTo(rootPart.Position)
	end
end)

for _, animal in ipairs(CollectionService:GetTagged(ANIMAL_TAG)) do
	if animal:IsA("Model") then
		task.spawn(onAnimalAdded, animal)
	end
end
