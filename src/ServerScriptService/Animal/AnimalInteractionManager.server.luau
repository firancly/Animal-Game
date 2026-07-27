local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local animalToolsFolder = ReplicatedStorage:WaitForChild("AnimalTools")

-- Single global event listener for ANY proximity prompt triggered in the entire game
ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	-- 1. Verify this prompt is actually an animal pickup prompt
	if prompt.Name ~= "PickupPrompt" then
		return
	end

	local animalModel = prompt.Parent
	if not animalModel or not animalModel:IsA("Model") then
		return
	end

	-- 2. SECURITY CHECK: Does this animal belong to the player trying to pick it up?
	local ownerName = animalModel:GetAttribute("Player")
	if ownerName ~= player.Name then
		warn(string.format("⛔ %s tried to steal an animal belonging to %s!", player.Name, tostring(ownerName)))
		return -- Stop execution dead in its tracks
	end

	-- 3. Find the matching tool to return to their inventory
	local animalType = animalModel:GetAttribute("AnimalType")
	if not animalType then
		return
	end

	-- Look for a tool named after the animal type or find it by its matching attribute
	local toolToGive = nil
	for _, tool in ipairs(animalToolsFolder:GetChildren()) do
		if tool and tool:GetAttribute("TemplateName") == animalType then
			toolToGive = tool
			break
		end
	end

	-- Fallback check: try looking by name if attributes aren't matching perfectly
	if not toolToGive then
		toolToGive = animalToolsFolder:FindFirstChild(animalType .. "Egg")
			or animalToolsFolder:FindFirstChild("CommonEgg")
	end

	-- 4. Execute the pickup
	if toolToGive then
		local inventory = player:WaitForChild("Backpack")
		local toolClone = toolToGive:Clone()
		toolClone.Parent = inventory -- Puts the egg tool directly back into their hotbar inventory

		-- 5. DECREMENT PLOT COUNTER STATE
		local farmPart = animalModel.Parent
		print("Decrementing CurrentAnimals count for farm part: " .. farmPart.Name)
		local currentCount = farmPart:GetAttribute("CurrentAnimals") or 0
		farmPart:SetAttribute("CurrentAnimals", currentCount - 1)

		animalModel:Destroy() -- Safely removes the animal from the world grid
		print(
			string.format(
				"♻️ %s successfully picked up their %s and received their animal back.",
				player.Name,
				animalType
			)
		)
	else
		warn(
			"❌ Could not find a matching animal tool in ReplicatedStorage.AnimalTools for type: "
				.. tostring(animalType)
		)
	end
end)
