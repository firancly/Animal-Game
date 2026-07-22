local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlotUtils = require(ReplicatedStorage.PlotUtils)
local FarmConfg = require(ReplicatedStorage.Configs.FarmConfig)

local CHECK_INTERVAL = 5
local BUYER_SPAWN_CHANCE = 100 -- % chance every cycle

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

	local profiles = { "GenerousGeorge", "CheapCharlie" }
	local selectedProfile = FarmConfg.BuyerTypes[profiles[math.random(1, #profiles)]]

	newFarmer.Name = selectedProfile.Name
	print(`Spawning buyer {selectedProfile.Name} for player {player.Name} targeting animal {targetAnimal.Name}`)

	local finalPrice = 100

	newFarmer:SetAttribute("BuyerName", selectedProfile.Name)
	newFarmer:SetAttribute("TargetAnimal", targetAnimal.Name)
	newFarmer:SetAttribute("OfferedPrice", finalPrice)

	-- Setting network ownership to plot owner for smooth walk anim
	local rootPart = newFarmer:WaitForChild("HumanoidRootPart") :: BasePart
	rootPart:SetNetworkOwner(player)

	local spawnGate = playerPlot.SpawnGate
	newFarmer:PivotTo(spawnGate.CFrame * CFrame.new(0, 5, 0) * CFrame.Angles(0, math.rad(180), 0))

	CollectionService:AddTag(newFarmer, "Buyer")

	-- Set the target animals tag to offer animal remove Animal tag
	CollectionService:RemoveTag(targetAnimal, "Animal")
	CollectionService:AddTag(targetAnimal, "Offer")

	buyerFlag = true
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
