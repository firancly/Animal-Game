local FarmConfig = {
	FarmDefault = {
		MaxCapacity = 8,
	},

	-- Buyer personalities
	BuyerTypes = {
		["GenerousGeorge"] = { Name = "Generous George", PriceMultiplier = 1.2, Color = Color3.fromRGB(0, 255, 0) },
		["CheapCharlie"] = { Name = "Cheap Charlie", PriceMultiplier = 0.8, Color = Color3.fromRGB(255, 0, 0) },
	},
}
return FarmConfig
