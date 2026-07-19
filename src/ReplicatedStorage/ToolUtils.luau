local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ToolUtils = {}

local templateTool = ReplicatedStorage:WaitForChild("AnimalTools"):WaitForChild("Template") :: Tool

-- Animal Tool
-- We keep templateName as mutated animals will have different models while animalType is the same
function ToolUtils.createAnimalTool(templateName: string, animalType: string): Tool
	local newTool = templateTool:Clone()
	newTool.Name = templateName
	newTool:SetAttribute("TemplateName", templateName)
	newTool:SetAttribute("AnimalType", animalType)
	newTool:SetAttribute("HasPreview", true)
	return newTool
end

-- Egg Tool
function ToolUtils.createEggTool(eggType: string): Tool
	local newTool = templateTool:Clone()
	newTool.Name = eggType
	newTool:SetAttribute("AnimalType", eggType)

	return newTool
end

-- Incubator Tool
-- Same reason as animal tool
function ToolUtils.createIncubatorTool(templateName: string, incubatorType: string): Tool
	local newTool = templateTool:Clone()
	newTool.Name = templateName
	newTool:SetAttribute("TemplateName", templateName)
	newTool:SetAttribute("AnimalType", incubatorType)

	-- Check if incubator has preview
	local incubatorsFolder = ReplicatedStorage:FindFirstChild("Incubators")

	local incubatorPreview = incubatorsFolder and incubatorsFolder:FindFirstChild(incubatorType)

	if incubatorPreview then
		-- Set up preview visuals for incubator
		-- Some function to be added
		newTool:SetAttribute("HasPreview", true)
	else
		warn(string.format("Incubator preview for type '%s' not found in Incubators folder!", incubatorType))
	end

	return newTool
end

return ToolUtils
