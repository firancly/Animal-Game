local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlotUtils = require(ReplicatedStorage.PlotUtils)
local FarmConfg = require(ReplicatedStorage.Configs.FarmConfig)
local AnimalConfig = require(ReplicatedStorage.Configs.AnimalConfig)
local CurrencyState = require(script.Parent.Parent.Currency.CurrencyState)
local AnimationFetcher = require(ReplicatedStorage.AnimationFetcher)

local farmerAnimationsFolder = ReplicatedStorage:FindFirstChild("FarmerAnimations")

local buyerOfferEvent = ReplicatedStorage:WaitForChild("BuyerOfferEvent")

local CHECK_INTERVAL = 5
local BUYER_SPAWN_CHANCE = 67 -- % chance every cycle
local OFFER_TIMEOUT = 65 -- seconds to wait for a response before the buyer gives up

local buyerFlag = false

function spawnBuyerForPlayer(player: Player)
	local playerPlot = PlotUtils.getPlotForPlayer(player)
	if not playerPlot then
		return
	end

	local personalAnimals = {}
	for _, obj in ipairs(playerPlot:GetDescendants()) do
		if CollectionService:HasTag(obj, "Animal") and obj:IsA("Model") then
			table.insert(personalAnimals, obj)
		end
	end

	if #personalAnimals == 0 then
		return
	end
	local targetAnimal = personalAnimals[math.random(1, #personalAnimals)]

	-- For now singular model spawn models according to profile later
	local farmerTemplate = ReplicatedStorage:FindFirstChild("FarmerTemplate")
	if not farmerTemplate then
		return
	end

	local newFarmer = farmerTemplate:Clone()
	newFarmer.Parent = playerPlot

	-- Set collission group to not get hit by animals
	for _, part in ipairs(newFarmer:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CollisionGroup = "Farmers"
		end
	end

	local profiles = { "GenerousGeorge", "CheapCharlie" }
	local selectedProfile = FarmConfg.BuyerTypes[profiles[math.random(1, #profiles)]]

	newFarmer.Name = selectedProfile.Name
	print(`Spawning buyer {selectedProfile.Name} for player {player.Name} targeting animal {targetAnimal.Name}`)

	local animalType = targetAnimal:GetAttribute("AnimalType")
	local animalWeight = targetAnimal:GetAttribute("Weight") or 0
	local animalConfig = AnimalConfig[animalType]

	local basePrice = animalConfig and (animalConfig.BasePrice + animalConfig.PricePerWeight * animalWeight) or 100
	local finalPrice = math.round(basePrice * selectedProfile.PriceMultiplier)

	newFarmer:SetAttribute("BuyerName", selectedProfile.Name)
	newFarmer:SetAttribute("TargetAnimal", targetAnimal.Name)
	newFarmer:SetAttribute("OfferedPrice", finalPrice)

	-- Setting network ownership to plot owner for smooth walk anim
	local rootPart = newFarmer:WaitForChild("HumanoidRootPart") :: BasePart
	rootPart:SetNetworkOwner(player)

	local spawnGate = playerPlot.SpawnGate
	newFarmer:PivotTo(spawnGate.CFrame * CFrame.new(0, 5, 0) * CFrame.Angles(0, math.rad(180), 0))

	CollectionService:AddTag(newFarmer, "Buyer")

	-- Set the target animals tag to offer animal remove Animal tag to stop it from moving
	CollectionService:RemoveTag(targetAnimal, "Animal")
	CollectionService:AddTag(targetAnimal, "Offer")

	buyerFlag = true

	local targetPosition = targetAnimal:GetPivot().Position
	local humanoid = newFarmer.Humanoid

	if farmerAnimationsFolder then
		local farmerTracks = AnimationFetcher.loadTracksFromFolder(farmerAnimationsFolder, humanoid)
		if farmerTracks.Walk then
			farmerTracks.Walk.Looped = true
			humanoid.Running:Connect(function(speed)
				if speed > 0.1 then
					if not farmerTracks.Walk.IsPlaying then
						farmerTracks.Walk:Play()
					end
				else
					if farmerTracks.Walk.IsPlaying then
						farmerTracks.Walk:Stop()
					end
				end
			end)
		end
	end

	print("WAlking")
	humanoid:MoveTo(Vector3.new(targetPosition.X, rootPart.Position.Y, targetPosition.Z))

	task.spawn(function()
		humanoid.MoveToFinished:Wait()

		-- Show the offer UI to the owning player and wait for their response
		buyerOfferEvent:FireClient(player, {
			BuyerName = selectedProfile.Name,
			AnimalName = targetAnimal.Name,
			AnimalType = targetAnimal:GetAttribute("AnimalType"),
			Price = finalPrice,
			BasePrice = basePrice,
		})

		local responseReceived = false
		local accepted = false

		local connection
		connection = buyerOfferEvent.OnServerEvent:Connect(function(respondingPlayer, response)
			if respondingPlayer == player then
				accepted = response == true
				responseReceived = true
			end
		end)

		local waited = 0
		while not responseReceived and waited < OFFER_TIMEOUT do
			task.wait(0.5)
			waited += 0.5
		end
		connection:Disconnect()

		if accepted then
			print(`{selectedProfile.Name} bought {player.Name}'s {targetAnimal.Name} for {finalPrice}`)
			CurrencyState.addCurrency(player, finalPrice)
			targetAnimal:Destroy()
		else
			-- Declined or timed out — give the animal back its normal behavior
			CollectionService:RemoveTag(targetAnimal, "Offer")
			CollectionService:AddTag(targetAnimal, "Animal")
		end

		newFarmer:Destroy() -- later make the farmer carry the animal out the spawn gate

		buyerFlag = false
	end)
end

task.spawn(function()
	while true do
		task.wait(CHECK_INTERVAL)

		for _, player in ipairs(Players:GetPlayers()) do
			if math.random(1, 100) <= BUYER_SPAWN_CHANCE and not buyerFlag then
				print("spawning buyer")
				spawnBuyerForPlayer(player)
			end
		end
	end
end)
