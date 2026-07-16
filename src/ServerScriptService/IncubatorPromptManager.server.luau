local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

-- Single global listener for ANY proximity prompt interaction in your game
ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	-- 1. Verify this interaction belongs to our incubation pipeline
	if prompt.Name ~= "IncubatePrompt" then
		return
	end

	local incubatorZone = prompt.Parent :: Part?
	if not incubatorZone or not incubatorZone:IsA("BasePart") then
		return
	end

	-- 2. SECURE OWNER CHECK: Is this incubator inside the player's personal plot folder?
	local farmsFolder = workspace:FindFirstChild("Farms")
	local playerPlotFolder = farmsFolder
		and (farmsFolder:FindFirstChild(player.Name) or farmsFolder:FindFirstChild("Ow0"))

	print("PlayerPlotFolder for " .. player.Name .. ": " .. tostring(playerPlotFolder))
	if not playerPlotFolder or not incubatorZone:IsDescendantOf(playerPlotFolder) then
		warn(string.format("⛔ %s tried using an incubator they do not own!", player.Name))
		return
	end

	-- 3. CHOOSE ACTIVELY HELD ITEM CONTAINER
	local character = player.Character
	local activeTool = character and character:FindFirstChildOfClass("Tool")

	if not activeTool then
		warn("❌ You must be holding an item to incubate it!")
		return
	end

	-- 4. VALIDATE COMPONENT TAG MATCHES
	local acceptedTag = incubatorZone:GetAttribute("AcceptedTag") or "Egg"
	local itemTag = activeTool:GetAttribute("ItemTag")

	if itemTag ~= acceptedTag then
		warn(string.format("⛔ This incubator only accepts '%s' items, not '%s'!", acceptedTag, tostring(itemTag)))
		return
	end

	-- 5. ENFORCE CAPACITY BOUNDARIES
	local maxAllowed = incubatorZone:GetAttribute("MaxItems") or 3
	local currentCount = incubatorZone:GetAttribute("CurrentItems") or 0

	if currentCount >= maxAllowed then
		warn("⛔ This incubator unit is at max capacity status!")
		return
	end

	-- 6. PULL METADATA CONFIG BEFORE CONSUMING ASSET ITEM
	local templateName = activeTool:GetAttribute("TemplateName")
	local folderName = activeTool:GetAttribute("TemplateFolder")

	local targetFolder = ReplicatedStorage:FindFirstChild(folderName)
	local sourceTemplate = targetFolder and targetFolder:FindFirstChild(templateName)

	if not sourceTemplate then
		warn("❌ Target template asset could not be located inside storage.")
		return
	end

	-- 7. CONSUME THE TOOL (Wipe from inventory hotbar)
	activeTool:Destroy()

	-- 8. SPAWN ITEM TO THE INCUBATOR PLATFORM
	-- Offset vertically by 1 stud so it doesn't clip through the base floor geometry
	local targetCFrame = incubatorZone.CFrame * CFrame.new(0, 1, 0)

	local itemClone = sourceTemplate:Clone()
	itemClone:PivotTo(targetCFrame)
	itemClone.Parent = incubatorZone

	-- Set lifecycle tags and tracking attributes
	itemClone:SetAttribute("Player", player.Name)
	CollectionService:AddTag(itemClone, "IncubatingItem")

	-- Increment the part's counter attribute tracking state
	local newCount = currentCount + 1
	incubatorZone:SetAttribute("CurrentItems", newCount)

	-- Update prompt visibility if incubator fills up completely
	if newCount >= maxAllowed then
		prompt.Enabled = false
	end

	-- 9. DECOUPLED EFFICIENCY GROWTH LIFECYCLE THREAD
	task.spawn(function()
		local baseIncubationTime = 10 -- Base standard growth timeline duration (seconds)
		local efficiency = incubatorZone:GetAttribute("Efficiency") or 1.0
		local actualDuration = baseIncubationTime / efficiency

		-- Component initial layout state (Start small)
		itemClone:ScaleTo(0.2)

		local elapsed = 0
		while elapsed < actualDuration and itemClone.Parent do
			local dt = task.wait()
			elapsed += dt

			local progress = math.min(elapsed / actualDuration, 1)
			-- Smooth scale alpha interpolation up to 1.0 full scale structural size
			local currentScale = 0.2 + (0.8 * progress)

			itemClone:ScaleTo(currentScale)
		end

		if itemClone.Parent then
			print(
				string.format(
					"🥚 %s's egg finished incubating at %sx speed modifier!",
					player.Name,
					tostring(efficiency)
				)
			)
			itemClone:SetAttribute("IsReadyToHatch", true)
			-- Here you can later attach another ProximityPrompt to this item clone to let them claim/hatch it!
		end
	end)
end)

-- 10. CLEANUP LISTENER: Re-enable prompt if items leave the incubator later
CollectionService:GetInstanceRemovedSignal("IncubatingItem"):Connect(function(destroyedItem)
	local incubatorZone = destroyedItem.Parent :: Part?
	if incubatorZone and incubatorZone.Name == "IncubatorZone" then
		local currentCount = incubatorZone:GetAttribute("CurrentAnimals") or 0
		local maxAllowed = incubatorZone:GetAttribute("MaxItems") or 3

		-- Safe countdown state update
		local newCount = math.max(0, currentCount - 1)
		incubatorZone:SetAttribute("CurrentItems", newCount)

		-- Turn the prompt back on if space just freed up!
		if newCount < maxAllowed then
			local prompt = incubatorZone:FindFirstChild("IncubatePrompt") :: ProximityPrompt?
			if prompt then
				prompt.Enabled = true
			end
		end
	end
end)
