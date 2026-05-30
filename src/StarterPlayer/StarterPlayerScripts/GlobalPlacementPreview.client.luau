-- local Players = game:GetService("Players")
-- local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- local RunService = game:GetService("RunService")

-- local LocalPlayer = Players.LocalPlayer
-- local mouse = LocalPlayer:GetMouse()
-- local spawnEvent = ReplicatedStorage:WaitForChild("SpawnAnimalEvent")
-- local animalTemplates = ReplicatedStorage:WaitForChild("PreviewAnimals")

-- local previewModel = nil
-- local renderConnection = nil
-- local activeToolConnection = nil

-- local function cleanupPreview()
-- 	if renderConnection then
-- 		renderConnection:Disconnect()
-- 		renderConnection = nil
-- 	end
-- 	if previewModel then
-- 		previewModel:Destroy()
-- 		previewModel = nil
-- 	end
-- end

-- local function setupPreviewVisuals(model)
-- 	for _, part in ipairs(model:GetDescendants()) do
-- 		if part:IsA("BasePart") then
-- 			part.Transparency = 0.5
-- 			part.CanCollide = false
-- 			part.CastShadow = false
-- 		end
-- 	end
-- end

-- -- Global tool processor
-- local function handleEquippedTool(tool: Tool)
-- 	local eggPart = tool:WaitForChild("Egg", 2) :: Instance?
-- 	if not eggPart then
-- 		return
-- 	end -- Not a valid egg placement tool, ignore it

-- 	cleanupPreview() -- Clear old artifacts

-- 	local animalType = eggPart:GetAttribute("AnimalType")
-- 	local sourceModel = animalTemplates:FindFirstChild(animalType)

-- 	if sourceModel then
-- 		previewModel = sourceModel:Clone()
-- 		setupPreviewVisuals(previewModel)
-- 		previewModel.Parent = workspace
-- 		mouse.TargetFilter = previewModel

-- 		-- Actively update placement position frame by frame
-- 		renderConnection = RunService.RenderStepped:Connect(function()
-- 			if previewModel and mouse then
-- 				local clickPosition = mouse.Hit.Position
-- 				local heightOffset = previewModel:GetExtentsSize().Y / 2
-- 				local finalPosition = clickPosition + Vector3.new(0, heightOffset, 0)

-- 				previewModel:PivotTo(CFrame.new(finalPosition))
-- 			end
-- 		end)
-- 	end

-- 	-- Connect click placement trigger dynamically
-- 	activeToolConnection = tool.Activated:Connect(function()
-- 		if mouse and previewModel then
-- 			local clickPosition = mouse.Hit.Position
-- 			cleanupPreview()
-- 			if activeToolConnection then
-- 				activeToolConnection:Disconnect()
-- 			end

-- 			-- Signal the central server script
-- 			spawnEvent:FireServer(clickPosition)
-- 		end
-- 	end)
-- end

-- -- Listen to the player's character equipping items globally
-- local function setupCharacterTracking(character)
-- 	character.ChildAdded:Connect(function(child)
-- 		if child:IsA("Tool") then
-- 			handleEquippedTool(child)
-- 		end
-- 	end)

-- 	character.ChildRemoved:Connect(function(child)
-- 		if child:IsA("Tool") then
-- 			cleanupPreview()
-- 			if activeToolConnection then
-- 				activeToolConnection:Disconnect()
-- 			end
-- 		end
-- 	end)
-- end

-- if LocalPlayer.Character then
-- 	setupCharacterTracking(LocalPlayer.Character)
-- end
-- LocalPlayer.CharacterAdded:Connect(setupCharacterTracking)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local spawnEvent = ReplicatedStorage:WaitForChild("SpawnAnimalEvent")
local animalTemplates = ReplicatedStorage:WaitForChild("PreviewAnimals")

local previewModel = nil
local renderConnection = nil
local activeToolConnection = nil
local isWaitingForServer = false

local function cleanupPreview()
	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end
	if previewModel then
		previewModel:Destroy()
		previewModel = nil
	end
	isWaitingForServer = false
end

local function setupPreviewVisuals(model)
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Transparency = 0.5
			part.CanCollide = false
			part.CastShadow = false
		end
	end
end

local function handleEquippedTool(tool: Tool)
	local eggPart = tool:WaitForChild("Egg", 2) :: Instance?
	if not eggPart then
		return
	end

	cleanupPreview()

	local animalType = eggPart:GetAttribute("AnimalType")
	local sourceModel = animalTemplates:FindFirstChild(animalType)

	if sourceModel then
		previewModel = sourceModel:Clone()
		setupPreviewVisuals(previewModel)
		previewModel.Parent = workspace
		mouse.TargetFilter = previewModel

		renderConnection = RunService.RenderStepped:Connect(function()
			-- Stop moving the preview frame if we are waiting for a server network response
			if previewModel and mouse and not isWaitingForServer then
				local clickPosition = mouse.Hit.Position
				local heightOffset = previewModel:GetExtentsSize().Y / 2
				local finalPosition = clickPosition + Vector3.new(0, heightOffset, 0)

				previewModel:PivotTo(CFrame.new(finalPosition))
			end
		end)
	end

	activeToolConnection = tool.Activated:Connect(function()
		if mouse and previewModel and not isWaitingForServer then
			local clickPosition = mouse.Hit.Position

			-- Freeze preview movement and hide it temporarily while checking
			isWaitingForServer = true
			for _, part in ipairs(previewModel:GetDescendants()) do
				if part:IsA("BasePart") then
					part.Transparency = 1
				end
			end

			-- Fire to server for validation
			spawnEvent:FireServer(clickPosition)
		end
	end)
end

-- Handle server reply responses
spawnEvent.OnClientEvent:Connect(function(success: boolean)
	if success then
		-- Placement accepted! Fully wipe the client preview structures
		cleanupPreview()
		if activeToolConnection then
			activeToolConnection:Disconnect()
		end
	else
		-- Placement denied! Restore visual opacity so player can re-try placing
		isWaitingForServer = false
		if previewModel then
			for _, part in ipairs(previewModel:GetDescendants()) do
				if part:IsA("BasePart") then
					part.Transparency = 0.5
				end
			end
		end
	end
end)

local function setupCharacterTracking(character)
	character.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			handleEquippedTool(child)
		end
	end)
	character.ChildRemoved:Connect(function(child)
		if child:IsA("Tool") then
			cleanupPreview()
			if activeToolConnection then
				activeToolConnection:Disconnect()
			end
		end
	end)
end

if LocalPlayer.Character then
	setupCharacterTracking(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(setupCharacterTracking)
