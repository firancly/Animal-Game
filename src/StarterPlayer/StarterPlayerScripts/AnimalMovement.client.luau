local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnimationFetcher = require(ReplicatedStorage:WaitForChild("AnimationFetcher"))

local ANIMAL_TAG = "Animal"

-- Movement (MoveTo) is server-authoritative, see ServerScriptService/AnimalMovement.server.luau.
-- Animation stays client-side: each client reacts to the replicated Humanoid.Running state
-- directly instead of waiting on a server round-trip, which is what made playback feel laggy.
local function setupAnimation(animal: Model, humanoid: Humanoid)
	local walkTrack = AnimationFetcher.loadWalkTrack(animal, humanoid)
	if not walkTrack then
		return
	end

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

local function onAnimalAdded(animal: Instance)
	if not animal:IsA("Model") then
		return
	end
	local humanoid = animal:WaitForChild("Humanoid", 10) :: Humanoid?

	if humanoid then
		setupAnimation(animal, humanoid)
	end
end

CollectionService:GetInstanceAddedSignal(ANIMAL_TAG):Connect(onAnimalAdded)

for _, animal in ipairs(CollectionService:GetTagged(ANIMAL_TAG)) do
	if animal:IsA("Model") then
		task.spawn(onAnimalAdded, animal)
	end
end
