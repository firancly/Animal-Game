-- Single source of truth for per-species animal data. Consolidates what's
-- currently scattered across AnimationFetcher.ANIMATION_IDS, AnimalSpawner's
-- hardcoded weight range, and FarmConfig.AnimalValues (dead, only referenced
-- by the disabled BuyerManager).
--
-- MinWeight/MaxWeight: replaces AnimalSpawner.luau L34's hardcoded 5-20 range.
-- WalkAnimationId: replaces AnimationFetcher.luau's ANIMATION_IDS table.
-- BasePrice/PricePerWeight: carried over from FarmConfig.AnimalValues for
-- whenever the buyer/selling system gets re-enabled.

local AnimalConfig = {
	Dogg = {
		WalkAnimationId = "", -- TODO: fill in
		MinWeight = 5,
		MaxWeight = 20,
		BasePrice = 50,
		PricePerWeight = 1.5,
	},

	Lion = {
		WalkAnimationId = "", -- TODO: fill in
		MinWeight = 5,
		MaxWeight = 20,
		BasePrice = 220, -- TODO: set price
		PricePerWeight = 3.0, -- TODO: set price
	},

	Penguin = {
		WalkAnimationId = "rbxassetid://109507315801634",
		MinWeight = 5,
		MaxWeight = 20,
		BasePrice = 90, -- TODO: set price
		PricePerWeight = 6.0, -- TODO: set price
	},

	Cat = {
		WalkAnimationId = "", -- TODO: fill in
		MinWeight = 5,
		MaxWeight = 20,
		BasePrice = 75,
		PricePerWeight = 2.2,
	},

	Cow = {
		WalkAnimationId = "", -- TODO: fill in
		MinWeight = 5,
		MaxWeight = 20,
		BasePrice = 150,
		PricePerWeight = 5.0,
	},
}

return AnimalConfig
