-- local Players = game:GetService("Players")
-- local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- local CollectionService = game:GetService("CollectionService")

-- local FarmConfig = require(ReplicatedStorage:WaitForChild("FarmConfig"))

-- local BUYER_SPAWN_CHANCE = 30 -- % chance every cycle
-- local CHECK_INTERVAL = 1 -- Look to spawn every 10 seconds

-- -- Helper function to calculate a fair offer price dynamically on the server
-- local function calculateOffer(animalModel: Model, buyerMultiplier: number): (number, string)
-- 	local animalType = animalModel:GetAttribute("AnimalType") or "Dogg"
-- 	local weight = animalModel:GetAttribute("Weight") or 10

-- 	local pricing = FarmConfig.AnimalValues[animalType]
-- 	if not pricing then
-- 		return 0, "Unknown"
-- 	end

-- 	-- Formula: (Base + (Weight * Per Weight)) * Buyer Personality
-- 	local finalPrice = (pricing.BasePrice + (weight * pricing.PricePerWeight)) * buyerMultiplier
-- 	return math.round(finalPrice), pricing.DisplayName or animalType
-- end

-- local function spawnBuyerForPlayer(player: Player)
-- 	-- This function can be called to immediately spawn a buyer for a specific player, e.g. for testing or special events
-- 	local playerPlot = workspace.Farms:FindFirstChild(player.Name)
-- 	if not playerPlot then
-- 		return
-- 	end

-- 	-- spawnBuyerForPlayer(player, nil, nil, 0)

-- 	-- Find the player's animals inside their personal plot area
-- 	local personalAnimals = {}
-- 	for _, obj in ipairs(playerPlot.Farm:GetDescendants()) do
-- 		if CollectionService:HasTag(obj, "Animal") and obj:IsA("Model") then
-- 			table.insert(personalAnimals, obj)
-- 		end
-- 	end

-- 	-- If the player has no animals, don't waste a buyer spawn
-- 	if #personalAnimals == 0 then
-- 		return
-- 	end
-- 	local targetAnimal = personalAnimals[math.random(1, #personalAnimals)]

-- 	-- Clone a standard Farmer NPC rig template from ReplicatedStorage
-- 	local farmerTemplate = ReplicatedStorage:FindFirstChild("FarmerTemplate")
-- 	if not farmerTemplate then
-- 		return
-- 	end

-- 	local newFarmer = farmerTemplate:Clone()
-- 	newFarmer.Parent = playerPlot

-- 	-- Choose a random profile type from the config
-- 	local profiles = { "GenerousGeorge", "CheapCharlie" }
-- 	local selectedProfile = FarmConfig.BuyerTypes[profiles[math.random(1, #profiles)]]
-- 	newFarmer.Name = selectedProfile.Name
-- 	print(
-- 		string.format(
-- 			"Spawning buyer '%s' for player '%s' targeting animal '%s'",
-- 			selectedProfile.Name,
-- 			player.Name,
-- 			targetAnimal.Name
-- 		)
-- 	)

-- 	-- Calculate the un-hackable deal value on the server
-- 	local finalPrice, animalName = calculateOffer(targetAnimal, selectedProfile.PriceMultiplier)

-- 	-- Save deal parameters securely on the NPC model attributes
-- 	newFarmer:SetAttribute("BuyerName", selectedProfile.Name)
-- 	newFarmer:SetAttribute("TargetAnimal", targetAnimal.Name)
-- 	newFarmer:SetAttribute("OfferedPrice", finalPrice)

-- 	-- Set network ownership of the farmer to the plot owner so they see him walk smoothly
-- 	local rootPart = newFarmer:WaitForChild("HumanoidRootPart") :: BasePart
-- 	rootPart:SetNetworkOwner(player)

-- 	-- Position him at the entrance of their plot
-- 	local spawnGate = playerPlot:FindFirstChild("SpawnGate") or playerPlot:FindFirstChild("Farm")
-- 	newFarmer:PivotTo(spawnGate.CFrame * CFrame.new(0, 5, 0) * CFrame.Angles(0, math.rad(180), 0))

-- 	-- Tag him so the client local scripts can handle making him walk up to the animal!
-- 	CollectionService:AddTag(newFarmer, "TravelingBuyer")
-- end

-- task.spawn(function()
-- 	while true do
-- 		task.wait(CHECK_INTERVAL)

-- 		for _, player in ipairs(Players:GetPlayers()) do
-- 			if math.random(1, 100) <= BUYER_SPAWN_CHANCE then
-- 				spawnBuyerForPlayer(player)
-- 			end
-- 		end
-- 	end
-- end)
