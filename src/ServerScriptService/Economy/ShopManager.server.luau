local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EggConfig = require(ReplicatedStorage:WaitForChild("Configs"):WaitForChild("EggConfig"))
local CurrencyState = require(script.Parent.Parent.Currency.CurrencyState)
local buyEggEvent = ReplicatedStorage:WaitForChild("BuyEggRequest")

buyEggEvent.OnServerEvent:Connect(function(player: Player, eggType: string)
	local config = EggConfig[eggType]
	if not config then
		warn(string.format("⚠️ %s tried to buy unknown egg type '%s'", player.Name, tostring(eggType)))
		return
	end

	if not CurrencyState.deductCurrency(player, config.Price) then
		warn(string.format("⚠️ %s doesn't have enough coins for %s (needs %d)", player.Name, eggType, config.Price))
		return
	end

	local eggToolsFolder = ReplicatedStorage:FindFirstChild("EggTools")
	local toolTemplate = eggToolsFolder and eggToolsFolder:FindFirstChild(eggType .. "Egg")

	if not toolTemplate then
		warn(string.format("⚠️ No tool found in EggTools for egg type '%s'", eggType))
		CurrencyState.addCurrency(player, config.Price) -- refund since nothing was actually granted
		return
	end

	local toolClone = toolTemplate:Clone()
	toolClone.Parent = player:WaitForChild("Backpack")
end)
