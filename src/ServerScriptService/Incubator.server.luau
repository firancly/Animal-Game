local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local ToolUtils = require(ReplicatedStorage.ToolUtils)

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	if prompt.Name ~= "IncubatePrompt" then
		return
	end

	local incubator = prompt.Parent :: Model?
	if not incubator then
		return
	end

	-- Check if the incubator is owned by the player check attributes
	local incubatorOwner = incubator:GetAttribute("Player")

	if incubatorOwner ~= player.Name then
		warn(string.format("%s tried using an incubator they do not own!", player.Name))
		return
	end

	-- Get tool from player
	local character = player.Character
	local activeTool = character and character:FindFirstChildOfClass("Tool")

	if not activeTool then
		warn("You must be holding an item to incubate it!")
		return
	end

	-- Check if the tool has the correct tag
	local acceptedTag = "Egg"

	if not CollectionService:HasTag(activeTool, acceptedTag) then
		warn(string.format("This incubator only accepts '%s' items!", acceptedTag))
		return
	end

	-- Check if the incubator has space for more items
	local maxAllowed = incubator:GetAttribute("MaxItems") or 1
	local currentCount = incubator:GetAttribute("CurrentItems") or 0

	if currentCount >= maxAllowed then
		warn("This incubator is already full!")
		return
	end

	-- Get the egg template to display on the incubator
	local eggFolder = ReplicatedStorage:FindFirstChild("Eggs")
	local templateName = activeTool:GetAttribute("TemplateName") -- Name of the egg template to spawn
	local eggTemplate = eggFolder and eggFolder:FindFirstChild(templateName)

	if not eggTemplate then
		warn(
			string.format(
				"Egg template '%s' not found in %s folder!",
				templateName,
				eggFolder and eggFolder.Name or "Unknown"
			)
		)
		return
	end

	local animalType = activeTool:GetAttribute("AnimalType") -- Save this for later use when hatching the egg
	activeTool:Destroy() -- Remove the tool from the player's inventory

	-- Clone the egg template and parent it to the incubator
	local targetCFrame = incubator:GetPivot() * CFrame.new(0, 1, 0) -- Position the egg above the incubator

	local eggClone = eggTemplate:Clone()
	eggClone:PivotTo(targetCFrame)
	eggClone.Parent = incubator

	-- Set attributes to track the egg's state
	eggClone:SetAttribute("Player", player.Name)
	eggClone:SetAttribute("AnimalType", animalType)
	CollectionService:AddTag(eggClone, "IncubatingItem")

	-- Increment the incubator's current item count
	local newCount = currentCount + 1
	incubator:SetAttribute("CurrentItems", newCount)

	-- Remove prompt if full
	if newCount >= maxAllowed then
		prompt.Enabled = false
	end

	-- Start the incubation process in a separate task
	task.spawn(function()
		local incubationTime = eggClone:GetAttribute("IncubationTime") or 10
		local efficiency = incubator:GetAttribute("Efficiency") or 1
		local adjustedTime = incubationTime / efficiency

		-- Scale the egg up over time to simulate growth
		eggClone:ScaleTo(0.2)

		local elapsed = 0
		while elapsed < adjustedTime and eggClone.Parent do
			local dt = task.wait()
			elapsed += dt

			local progress = math.min(elapsed / adjustedTime, 1)
			local currentScale = 0.2 + (0.8 * progress)

			eggClone:ScaleTo(currentScale)
		end

		-- Once incubation is complete mark the egg as ready and add a hatch prompt
		if eggClone.Parent then
			print(string.format("%s's egg finished incubating at %sx speed modifier!", player.Name, efficiency))

			eggClone:SetAttribute("Ready", true)

			local eggPrimaryPart = eggClone.PrimaryPart or eggClone:FindFirstChildWhichIsA("BasePart", true)
			if eggPrimaryPart then
				local hatchPrompt = Instance.new("ProximityPrompt")
				hatchPrompt.Name = "HatchPrompt"
				hatchPrompt.ActionText = "Hatch Egg"
				hatchPrompt.ObjectText = "Egg"
				hatchPrompt.HoldDuration = 0.5
				hatchPrompt.MaxActivationDistance = 10
				hatchPrompt.RequiresLineOfSight = true
				hatchPrompt.Parent = eggClone.Parent
			else
				warn(string.format("No primary part set for %s's egg!", player.Name))
			end
		end
	end)
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	if prompt.Name ~= "HatchPrompt" then
		return
	end

	local eggClone = prompt.Parent:FindFirstChildOfClass("Model")
	if not eggClone then
		return
	end

	if eggClone:GetAttribute("Player") ~= player.Name then
		warn(string.format("%s tried hatching an egg they do not own!", player.Name))
		return
	end

	-- Give the player the animal tool and clean up the egg
	local animalType = eggClone:GetAttribute("AnimalType")

	ToolUtils.createAnimalTool(animalType, animalType).Parent = player.Backpack

	local incubator = eggClone.Parent :: Model?
	if incubator then
		local currentCount = incubator:GetAttribute("CurrentItems")
		incubator:SetAttribute("CurrentItems", math.max(0, currentCount - 1))
	end

	eggClone:Destroy()
	prompt:Destroy()

	local incubatePrompt = incubator:FindFirstChild("IncubatePrompt") :: ProximityPrompt?
	if incubatePrompt then
		incubatePrompt.Enabled = true
	end
end)

CollectionService:GetInstanceRemovedSignal("IncubatingItem"):Connect(function(destroyedItem)
	local incubator = destroyedItem.Parent :: Model?
	if incubator then
		local currentCount = incubator:GetAttribute("CurrentItems")
		local maxAllowed = incubator:GetAttribute("MaxItems")

		-- Safe countdown state update
		local newCount = math.max(0, currentCount - 1)
		incubator:SetAttribute("CurrentItems", newCount)

		-- Turn the prompt back on if space is available
		if newCount < maxAllowed then
			local prompt = incubator:FindFirstChild("IncubatePrompt") :: ProximityPrompt?
			if prompt then
				prompt.Enabled = true
			end
		end
	end
end)
