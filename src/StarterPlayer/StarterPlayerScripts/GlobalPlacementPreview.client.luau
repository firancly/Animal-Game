local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PreviewUtils = require(ReplicatedStorage:WaitForChild("PreviewUtils"))
local spawnEvent = ReplicatedStorage:WaitForChild("SpawnAnimalEvent")

local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()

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

local function handleEquippedTool(tool: Tool)
	local templateName = tool:GetAttribute("TemplateName")

	-- Double-check safety fallback
	if not templateName then
		warn(string.format("⚠️ Tool '%s' has preview enabled but is missing asset setup attributes!", tool.Name))
		return
	end

	local sourceModel = PreviewUtils.resolveTemplate("Animals", templateName)
	if not sourceModel then
		warn(string.format("❌ Invalid preview template asset for tool '%s'", tool.Name))
		return
	end

	cleanupPreview()

	-- Set up visual asset clone frame
	previewModel = PreviewUtils.createGhost(sourceModel)
	previewModel.Parent = workspace
	mouse.TargetFilter = previewModel

	renderConnection = PreviewUtils.followMouse(previewModel, mouse)

	activeToolConnection = tool.Activated:Connect(function()
		if mouse and previewModel and not isWaitingForServer then
			local clickPosition = mouse.Hit.Position
			isWaitingForServer = true

			PreviewUtils.setGhostTransparency(previewModel, 1)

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
			PreviewUtils.setGhostTransparency(previewModel, 0.5)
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
				-- print(string.format("🥚 Equipped standard tool '%s' (No preview required)", child.Name))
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
