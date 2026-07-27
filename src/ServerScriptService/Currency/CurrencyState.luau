local CurrencyState = {}

local STARTING_BALANCE = 50
local CURRENCY_NAME = "Coins"

local function getCoinsValue(player: Player): IntValue?
	local leaderstats = player:FindFirstChild("leaderstats")
	return leaderstats and leaderstats:FindFirstChild(CURRENCY_NAME) :: IntValue?
end

function CurrencyState.setupLeaderstats(player: Player)
	if player:FindFirstChild("leaderstats") then
		return
	end

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coins = Instance.new("IntValue")
	coins.Name = CURRENCY_NAME
	coins.Value = STARTING_BALANCE
	coins.Parent = leaderstats
end

function CurrencyState.getBalance(player: Player): number
	local coins = getCoinsValue(player)
	return coins and coins.Value or 0
end

function CurrencyState.addCurrency(player: Player, amount: number): number
	local coins = getCoinsValue(player)
	if not coins then
		warn(string.format("⚠️ %s has no Coins value to add to", player.Name))
		return 0
	end

	coins.Value += amount
	return coins.Value
end

function CurrencyState.hasEnough(player: Player, amount: number): boolean
	return CurrencyState.getBalance(player) >= amount
end

-- Returns false without deducting anything if the player can't afford it
function CurrencyState.deductCurrency(player: Player, amount: number): boolean
	if not CurrencyState.hasEnough(player, amount) then
		return false
	end

	CurrencyState.addCurrency(player, -amount)
	return true
end

return CurrencyState
