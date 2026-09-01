local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

local ATTRIBUTE_WAIT_TIMEOUT = 5

local function findOwnerHolder(prompt: ProximityPrompt): Instance?
	return prompt:FindFirstAncestorOfClass("Model") or prompt.Parent
end

-- incubators use "OwnerUserId", eggs use "Player" — both are just a UserId
local OWNER_ATTRIBUTE_NAMES = { "OwnerUserId", "Player" }

local function getOwnerAttributeName(owner: Instance): string?
	for _, attributeName in ipairs(OWNER_ATTRIBUTE_NAMES) do
		if owner:GetAttribute(attributeName) ~= nil then
			return attributeName
		end
	end
	return nil
end

local function updatePromptVisibility(prompt: ProximityPrompt)
	local owner = findOwnerHolder(prompt)
	if not owner then
		return
	end

	local attributeName = getOwnerAttributeName(owner)
	if not attributeName then
		-- Wait for whichever attribute shows up first.
		local elapsed = 0
		while not attributeName and elapsed < ATTRIBUTE_WAIT_TIMEOUT do
			task.wait(0.1)
			elapsed += 0.1
			attributeName = getOwnerAttributeName(owner)
		end
	end
	attributeName = attributeName or "OwnerUserId"

	local function refresh()
		local ownerUserId = owner:GetAttribute(attributeName)
		if ownerUserId == nil or ownerUserId == "" then
			-- unclaimed — stay visible so someone can claim it
			prompt.Enabled = true
			return
		end
		prompt.Enabled = (tostring(ownerUserId) == tostring(LocalPlayer.UserId))
	end

	refresh()
	owner:GetAttributeChangedSignal(attributeName):Connect(refresh)
end

local function onDescendantAdded(descendant: Instance)
	if descendant:IsA("ProximityPrompt") then
		task.spawn(updatePromptVisibility, descendant)
	end
end

workspace.DescendantAdded:Connect(onDescendantAdded)

for _, descendant in ipairs(workspace:GetDescendants()) do
	if descendant:IsA("ProximityPrompt") then
		task.spawn(updatePromptVisibility, descendant)
	end
end
