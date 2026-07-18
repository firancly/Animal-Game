local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnimationFetcher = require(ReplicatedStorage:WaitForChild("AnimationFetcher"))

local LocalPlayer = Players.LocalPlayer
local ANIMAL_TAG = "Animal"
local PLAYER_ATTRIBUTE = "Player"

local MAX_VISIBILITY_DISTANCE = 120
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
		local walkTrack = AnimationFetcher.loadWalkTrack(animal, humanoid)
		if walkTrack then
			walkTrack.Looped = true
			humanoid.Running:Connect(function(speed)
				if speed > 0.1 then
					if not walkTrack.IsPlaying then
						walkTrack:Play()
					end
				else
					if walkTrack.IsPlaying then
						walkTrack:Stop()
					end
				end
			end)
		end
	end)

	task.spawn(function()
		while trackedAnimals[animal] do
			local character = LocalPlayer.Character
			local playerRoot = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?

			if playerRoot then
				-- Calculate dist from player to animal
				local distance = (playerRoot.Position - rootPart.Position).Magnitude

				if distance <= MAX_VISIBILITY_DISTANCE then
					local playerName = animal:GetAttribute(PLAYER_ATTRIBUTE)
					if playerName then
						local targetPos = getRandomPointInZone(playerName, rootPart.Position.Y)
						if targetPos then
							humanoid:MoveTo(targetPos)
							humanoid.MoveToFinished:Wait()
						end
					end
					task.wait(math.random(2, 5))
				else
					task.wait(CHECK_INTERVAL)
					print("Animal too far, waiting to check again.")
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
end)

-- Already loaded animals load
for _, animal in ipairs(game:GetService("CollectionService"):GetTagged("Animal")) do
	if animal:IsA("Model") then
		task.spawn(onAnimalAdded, animal) -- Replace with your setup function name
	end
end

-- while true do
-- 	local count = 0
-- 	for animal in pairs(trackedAnimals) do
-- 		count += 1
-- 	end
-- 	warn(`{count} animals are currently being tracked for wandering behavior.`)
-- 	for animal in pairs(trackedAnimals) do
-- 		print(" -", animal.Name, animal:GetAttribute("AnimalType"), animal:GetAttribute("Player"))
-- 	end
-- 	task.wait(10)
-- end
