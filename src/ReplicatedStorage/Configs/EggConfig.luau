-- Shop/incubation data per egg type. Keyed the same as AnimalConfig, since
-- each egg currently hatches 1:1 into the matching AnimalType (see
-- Incubator.server.luau's HatchPrompt handler).

local EggConfig = {
	Dogg = {
		DisplayName = "Dogg Egg",
		Price = 500,
		Rarity = "Common",
		Color = Color3.fromRGB(130, 200, 130),
	},

	Penguin = {
		DisplayName = "Penguin Egg",
		Price = 1200,
		Rarity = "Uncommon",
		Color = Color3.fromRGB(120, 160, 220),
	},

	Lion = {
		DisplayName = "Lion Egg",
		Price = 3500,
		Rarity = "Rare",
		Color = Color3.fromRGB(200, 100, 220),
	},
}

return EggConfig
