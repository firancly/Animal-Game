local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local tool = script.Parent

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local spawnEvent = ReplicatedStorage:WaitForChild("SpawnAnimalEvent")

local previewModel = nil
local renderConnection = nil

-- Cleans up and removes the hovering preview dog
local function cleanup()
	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end
	if previewModel then
		previewModel:Destroy()
		previewModel = nil
	end
end

-- Function to make the preview model transparent and non-collidable
local function setupPreviewVisuals(model)
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Transparency = 0.5
			part.CanCollide = false
			part.CastShadow = false
		end
	end
end

-- Activates when the player equips the tool
tool.Equipped:Connect(function()
	local egg = tool:FindFirstChild("Egg")
	if not egg then return end

	local animalType = egg:GetAttribute("AnimalType")
	local sourceModel = ReplicatedStorage.Animals:FindFirstChild(animalType)

	if sourceModel then
		previewModel = sourceModel:Clone()
		setupPreviewVisuals(previewModel)
		previewModel.Parent = workspace

		mouse.TargetFilter = previewModel

		renderConnection = RunService.RenderStepped:Connect(function()
			if previewModel and mouse then
				local clickPosition = mouse.Hit.Position
				local heightOffset = previewModel:GetExtentsSize().Y / 2
				local finalPosition = clickPosition + Vector3.new(0, heightOffset, 0)

				previewModel:PivotTo(CFrame.new(finalPosition))
			end
		end)
	end
end)

-- Activates when the player clicks to place
tool.Activated:Connect(function()
	if mouse then
		local clickPosition = mouse.Hit.Position

		-- 1. IMMEDIATELY REMOVE THE HOVER PREVIEW
		cleanup() 

		-- 2. Tell the server script to place the real permanent animal
		spawnEvent:FireServer(clickPosition)
		print("Sent spawn request to server!")
	end
end)

tool.Unequipped:Connect(cleanup)
tool.Destroying:Connect(cleanup)
