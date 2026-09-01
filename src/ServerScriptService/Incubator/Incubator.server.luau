local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local ToolUtils = require(ReplicatedStorage:WaitForChild("ToolUtils"))

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	if prompt.Name ~= "IncubatePrompt" then
		return
	end

	-- prompt can sit on a part inside the incubator, not just the model root
	local incubator = prompt:FindFirstAncestorWhichIsA("Model") :: Model?
	if not incubator then
		return
	end

	-- claim it if nobody owns it yet (placement script may have missed this)
	local incubatorOwner = incubator:GetAttribute("OwnerUserId")

	if incubatorOwner == nil or incubatorOwner == 0 or incubatorOwner == "" then
		print(string.format("Incubator had no owner! Auto-assigning to %s (%d)", player.Name, player.UserId))
		incubator:SetAttribute("OwnerUserId", player.UserId)
		incubatorOwner = player.UserId
	end

	-- compare as strings to avoid number/string mismatches
	if tostring(incubatorOwner) ~= tostring(player.UserId) then
		warn(string.format("%s tried using an incubator they do not own!", player.Name))
		return
	end

	local character = player.Character
	local activeTool = character and character:FindFirstChildOfClass("Tool")

	if not activeTool then
		warn("You must be holding an item to incubate it!")
		return
	end

	local acceptedTag = "Egg"
	if not CollectionService:HasTag(activeTool, acceptedTag) then
		warn(string.format("This incubator only accepts '%s' items!", acceptedTag))
		return
	end

	local maxAllowed = incubator:GetAttribute("MaxItems") or 1
	local currentCount = incubator:GetAttribute("CurrentItems") or 0

	if currentCount >= maxAllowed then
		warn("This incubator is already full!")
		return
	end

	-- grab these before destroying the tool
	local templateName = activeTool:GetAttribute("TemplateName")
	local animalType = activeTool:GetAttribute("AnimalType")

	if not templateName or not animalType then
		warn("Active tool is missing 'TemplateName' or 'AnimalType' attribute!")
		return
	end

	local eggFolder = ReplicatedStorage:FindFirstChild("Eggs")
	local eggTemplate = eggFolder and eggFolder:FindFirstChild(templateName)

	if not eggTemplate then
		warn(string.format("Egg template '%s' not found in Eggs folder!", templateName))
		return
	end

	activeTool:Destroy()

	local targetCFrame = incubator:GetPivot() * CFrame.new(0, 1, 0)
	local eggClone = eggTemplate:Clone()
	eggClone:PivotTo(targetCFrame)
	eggClone.Parent = incubator

	eggClone:SetAttribute("Player", player.UserId)
	eggClone:SetAttribute("AnimalType", animalType)
	CollectionService:AddTag(eggClone, "IncubatingItem")

	-- reset the incubator count when this egg goes away
	eggClone.Destroying:Connect(function()
		local liveCount = incubator:GetAttribute("CurrentItems") or 0
		local liveMax = incubator:GetAttribute("MaxItems") or 1

		local updatedCount = math.max(0, liveCount - 1)
		incubator:SetAttribute("CurrentItems", updatedCount)

		if updatedCount < liveMax then
			local incubatePrompt = incubator:FindFirstChild("IncubatePrompt", true) :: ProximityPrompt?
			if incubatePrompt then
				incubatePrompt.Enabled = true
			end
		end
	end)

	local newCount = currentCount + 1
	incubator:SetAttribute("CurrentItems", newCount)
	if newCount >= maxAllowed then
		prompt.Enabled = false
	end

	-- grow the egg over time as it incubates
	task.spawn(function()
		local incubationTime = eggClone:GetAttribute("IncubationTime") or 10
		local efficiency = incubator:GetAttribute("Efficiency") or 1
		local adjustedTime = incubationTime / efficiency

		eggClone:ScaleTo(0.2)

		local elapsed = 0
		while elapsed < adjustedTime and eggClone.Parent do
			local dt = task.wait()
			elapsed += dt

			local progress = math.min(elapsed / adjustedTime, 1)
			local currentScale = 0.2 + (0.8 * progress)

			eggClone:ScaleTo(currentScale)
		end

		-- done incubating, set up the hatch prompt
		if eggClone.Parent then
			eggClone:SetAttribute("Ready", true)

			local eggPrimaryPart = eggClone.PrimaryPart or eggClone:FindFirstChildWhichIsA("BasePart", true)
			if eggPrimaryPart then
				local hatchPrompt = Instance.new("ProximityPrompt")
				hatchPrompt.Name = "HatchPrompt"
				hatchPrompt.ActionText = "Hatch Egg"
				hatchPrompt.ObjectText = "Egg"
				hatchPrompt.HoldDuration = 0.5
				hatchPrompt.MaxActivationDistance = 10
				hatchPrompt.RequiresLineOfSight = false

				hatchPrompt.Enabled = true

				-- parent to the egg itself, not the incubator
				hatchPrompt.Parent = eggPrimaryPart
				print("HatchPrompt created and Enabled!")
			else
				warn(string.format("No primary part set for %s's egg!", player.Name))
			end
		end
	end)
end)

-- hatching
ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	if prompt.Name ~= "HatchPrompt" then
		return
	end

	-- walk up to the egg model
	local eggClone = prompt:FindFirstAncestorWhichIsA("Model")
	if not eggClone or not CollectionService:HasTag(eggClone, "IncubatingItem") then
		return
	end

	local eggOwner = eggClone:GetAttribute("Player")
	if tostring(eggOwner) ~= tostring(player.UserId) then
		warn(string.format("%s tried hatching an egg they do not own!", player.Name))
		return
	end

	local animalType = eggClone:GetAttribute("AnimalType")

	if animalType then
		local newAnimal = ToolUtils.createAnimalTool(animalType, animalType)
		if newAnimal then
			newAnimal.Parent = player.Backpack
		end
	end

	-- destroying the egg also destroys the prompt and resets the incubator count
	eggClone:Destroy()
end)
