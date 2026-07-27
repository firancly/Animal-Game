local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

local ATTRIBUTE_WAIT_TIMEOUT = 5

local function findOwnerHolder(prompt: ProximityPrompt): Instance?
	return prompt:FindFirstAncestorOfClass("Model") or prompt.Parent
end

local function waitForAttribute(instance: Instance, attributeName: string, timeout: number)
	local value = instance:GetAttribute(attributeName)
	local elapsed = 0
	while value == nil and elapsed < timeout do
		task.wait(0.1)
		elapsed += 0.1
		value = instance:GetAttribute(attributeName)
	end
	return value
end

local function updatePromptVisibility(prompt: ProximityPrompt)
	local owner = findOwnerHolder(prompt)
	if not owner then
		return
	end

	waitForAttribute(owner, "Player", ATTRIBUTE_WAIT_TIMEOUT)

	local function refresh()
		local ownerName = owner:GetAttribute("Player")
		if ownerName == nil then
			return
		end
		prompt.Enabled = (ownerName == LocalPlayer.Name)
	end

	refresh()
	owner:GetAttributeChangedSignal("Player"):Connect(refresh)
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
