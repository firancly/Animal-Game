local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local spawnEvent = ReplicatedStorage:WaitForChild("SpawnAnimalEvent")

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
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.Transparency = 0.5
			part.CanCollide = false
			part.CastShadow = false
		end
	end
end

local function handleEquippedTool(tool: Tool)
	local templateName = tool:GetAttribute("TemplateName")
	-- local folderName = tool:GetAttribute("TemplateFolder")
	local folderName = ReplicatedStorage:FindFirstChild("Animals") and "Animals" or nil

	-- Double-check safety fallback
	if not templateName then
		warn(string.format("⚠️ Tool '%s' has preview enabled but is missing asset setup attributes!", tool.Name))
		return
	end

	local targetFolder = ReplicatedStorage:FindFirstChild(folderName)
	local sourceModel = targetFolder and targetFolder:FindFirstChild(templateName)

	if not sourceModel or not sourceModel:IsA("Model") then
		warn(string.format("❌ Invalid preview template asset for tool '%s'", tool.Name))
		return
	end

	cleanupPreview()

	-- Set up visual asset clone frame
	previewModel = sourceModel:Clone()
	setupPreviewVisuals(previewModel)
	previewModel.Parent = workspace
	mouse.TargetFilter = previewModel

	renderConnection = RunService.RenderStepped:Connect(function()
		if previewModel and mouse and not isWaitingForServer then
			local clickPosition = mouse.Hit.Position
			local heightOffset = previewModel:GetExtentsSize().Y / 2
			local finalPosition = clickPosition + Vector3.new(0, heightOffset, 0)

			previewModel:PivotTo(CFrame.new(finalPosition))
		end
	end)

	activeToolConnection = tool.Activated:Connect(function()
		if mouse and previewModel and not isWaitingForServer then
			local clickPosition = mouse.Hit.Position
			isWaitingForServer = true

			for _, part in ipairs(previewModel:GetDescendants()) do
				if part:IsA("BasePart") then
					part.Transparency = 1
				end
			end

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
			-- 🛑 THE SELECTION GATEWAY: Only run preview logic if explicitly enabled
			if child:GetAttribute("HasPreview") == true then
				handleEquippedTool(child)
			else
				-- Optional: Handle tools without previews here (like swinging a sword or drinking a potion)
				print(string.format("🥚 Equipped standard tool '%s' (No preview required)", child.Name))
			end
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
