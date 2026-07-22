local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EggConfig = require(ReplicatedStorage:WaitForChild("Configs"):WaitForChild("EggConfig"))
local buyEggEvent = ReplicatedStorage:WaitForChild("BuyEggRequest")

buyEggEvent.OnServerEvent:Connect(function(player: Player, eggType: string)
	local config = EggConfig[eggType]
	if not config then
		warn(string.format("⚠️ %s tried to buy unknown egg type '%s'", player.Name, tostring(eggType)))
		return
	end

	-- TODO: check and deduct player currency once a currency system exists. Right
	-- now this grants the tool unconditionally buying is free.

	local eggToolsFolder = ReplicatedStorage:FindFirstChild("EggTools")
	local toolTemplate = eggToolsFolder and eggToolsFolder:FindFirstChild(eggType .. "Egg")

	if not toolTemplate then
		warn(string.format("⚠️ No tool found in EggTools for egg type '%s'", eggType))
		return
	end

	local toolClone = toolTemplate:Clone()
	toolClone.Parent = player:WaitForChild("Backpack")
end)
