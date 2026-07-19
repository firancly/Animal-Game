local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PreviewUtils = {}

-- Looks up ReplicatedStorage[folderName][templateName]. Callers pass the folder
-- name for whichever tool kind they're handling (e.g. "Animals", "Incubators").
function PreviewUtils.resolveTemplate(folderName: string, templateName: string): Model?
	local folder = ReplicatedStorage:FindFirstChild(folderName)
	local template = folder and folder:FindFirstChild(templateName)
	if template and template:IsA("Model") then
		return template
	end
	return nil
end

function PreviewUtils.setGhostTransparency(ghost: Model, transparency: number)
	for _, part in ipairs(ghost:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.Transparency = transparency
		end
	end
end

-- Clones the source model into a non-colliding, semi-transparent ghost
function PreviewUtils.createGhost(sourceModel: Model): Model
	local ghost = sourceModel:Clone()

	for _, part in ipairs(ghost:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.CastShadow = false
		end
	end

	PreviewUtils.setGhostTransparency(ghost, 0.5)
	return ghost
end

-- Keeps the ghost pinned to the mouse hit position, resting on top of the surface.
-- Returns the connection so the caller can Disconnect it during cleanup. Also
-- auto-disconnects itself when the ghost is destroyed, so a caller that forgets
-- to clean up manually can't leak a RenderStepped connection running forever.
function PreviewUtils.followMouse(ghost: Model, mouse: Mouse): RBXScriptConnection
	local connection: RBXScriptConnection

	connection = RunService.RenderStepped:Connect(function()
		if ghost and ghost.Parent then
			local hitPosition = mouse.Hit.Position
			local heightOffset = ghost:GetExtentsSize().Y / 2
			ghost:PivotTo(CFrame.new(hitPosition + Vector3.new(0, heightOffset, 0)))
		end
	end)

	ghost.Destroying:Connect(function()
		connection:Disconnect()
	end)

	return connection
end

return PreviewUtils
