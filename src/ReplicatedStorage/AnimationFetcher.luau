local AnimationFetcher = {}

local AnimalConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Configs"):WaitForChild("AnimalConfig"))

local function getAnimator(humanoid: Humanoid): Animator
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	return animator
end

local ATTRIBUTE_WAIT_TIMEOUT = 5 -- seconds to allow for attribute replication on join

local function waitForAttribute(instance: Instance, attributeName: string, timeout: number)
	local value = instance:GetAttribute(attributeName)
	local elapsed = 0
	while value == nil and elapsed < timeout do
		task.wait(0.1)
		elapsed += 0.1
		value = instance:GetAttribute(attributeName)
	end
	return value
end

function AnimationFetcher.loadWalkTrack(animal: Model, humanoid: Humanoid): AnimationTrack?
	local animalType = waitForAttribute(animal, "AnimalType", ATTRIBUTE_WAIT_TIMEOUT)
	local config = animalType and AnimalConfig[animalType]
	local assetId = config and config.WalkAnimationId

	if not assetId or assetId == "" then
		-- warn(
		-- 	string.format(
		-- 		"⚠️ No walk animation registered for AnimalType %q on %s",
		-- 		tostring(animalType),
		-- 		animal.Name
		-- 	)
		-- )
		return nil
	end

	local anim = Instance.new("Animation")
	anim.AnimationId = assetId

	local track = getAnimator(humanoid):LoadAnimation(anim)
	print(
		string.format("🎞️ Loaded walk track for %s (%s), length=%s", animal.Name, assetId, tostring(track.Length))
	)
	return track
end

-- Loads every Animation instance found directly inside `folder`, keyed by its
-- Name (e.g. a "Walk" Animation becomes tracks.Walk). KeyframeSequences (raw,
-- unpublished Animation Editor saves) aren't playable this way — publish them
-- via the Animation Editor first to get a real AnimationId, then place the
-- resulting Animation instance (not the KeyframeSequence) in this folder.
function AnimationFetcher.loadTracksFromFolder(folder: Folder, humanoid: Humanoid): { [string]: AnimationTrack }
	local animator = getAnimator(humanoid)
	local tracks = {}

	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("Animation") then
			tracks[child.Name] = animator:LoadAnimation(child)
		end
	end

	return tracks
end

return AnimationFetcher
