-- Inside ReplicatedStorage.FarmConfig
local FarmConfig = {
	FarmDefault = {
		MaxCapacity = 8,
	},

	-- Base values per animal type
	AnimalValues = {
		["Dogg"] = { BasePrice = 50, PricePerWeight = 1.5 },
		["Cat"] = { BasePrice = 75, PricePerWeight = 2.2 },
		["Cow"] = { BasePrice = 150, PricePerWeight = 5.0 },
	},

	-- Randomly configured buyer personalities
	BuyerTypes = {
		["GenerousGeorge"] = { Name = "Generous George", PriceMultiplier = 1.2, Color = Color3.fromRGB(0, 255, 0) },
		["CheapCharlie"] = { Name = "Cheap Charlie", PriceMultiplier = 0.8, Color = Color3.fromRGB(255, 0, 0) },
	},
}
return FarmConfig
