local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

local function updatePromptVisibility(animal: Instance)
	if not animal:IsA("Model") then
		return
	end

	local prompt = animal:FindFirstChild("PickupPrompt", true) :: ProximityPrompt?
	if not prompt then
		return
	end

	local ownerName = animal:GetAttribute("Player")
	prompt.Enabled = (ownerName == LocalPlayer.Name)
end

-- Update for new animals
CollectionService:GetInstanceAddedSignal("Animal"):Connect(updatePromptVisibility)

-- Update for existing
for _, animal in ipairs(CollectionService:GetTagged("Animal")) do
	updatePromptVisibility(animal)
end
