local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local spawnEvent = ReplicatedStorage:WaitForChild("SpawnAnimalEvent")
local animalTemplates = ReplicatedStorage:WaitForChild("Animals")

-- Mathematical function to verify if a point is within a Part's bounds on X and Z
local function isPointInPlot(point: Vector3, plotPart: Part): boolean
	local plotCFrame = plotPart.CFrame
	local plotSize = plotPart.Size

	-- Transform the world click position into the plot's local coordinate space
	local localPoint = plotCFrame:PointToObjectSpace(point)

	-- Check if the local position falls within half the size of the plot (with a 2-stud safety inner margin)
	local halfX = (plotSize.X / 2) - 2
	local halfZ = (plotSize.Z / 2) - 2

	return math.abs(localPoint.X) <= halfX and math.abs(localPoint.Z) <= halfZ
end

-- Single global connection for ALL players and ALL tools
spawnEvent.OnServerEvent:Connect(function(player, clickPosition)
	print("🔔 SpawnAnimalEvent received from player: " .. player.Name)
	local character = player.Character
	if not character then
		print("❌ Player character not found for: " .. player.Name)
		return
	end

	-- Find whatever tool the player is currently holding active in their character
	local activeTool = character:FindFirstChildOfClass("Tool")
	if not activeTool then
		print("❌ No active tool found in character for player: " .. player.Name)
		return
	end

	-- Verify it is actually an egg tool
	local eggPart = activeTool:FindFirstChild("Egg")
	if not eggPart then
		return
	end

	local animalType = eggPart:GetAttribute("AnimalType")
	local sourceTemplate = animalTemplates:FindFirstChild(animalType)

	if animalType and sourceTemplate then
		-- Dynamically route the animal to the player's personal farm plot
		local playerPlotFolder = workspace.Farms:FindFirstChild("Plot_" .. player.Name)
			or workspace.Farms:FindFirstChild(player.Name)
		if not playerPlotFolder then
			warn("❌ Could not locate farm plot for player: " .. player.Name)
			return
		end

		local farmZone = playerPlotFolder:FindFirstChild("Farm") or playerPlotFolder:FindFirstChild("FarmZone")
		if not farmZone then
			return
		end

		if not isPointInPlot(clickPosition, farmZone) then
			warn(string.format("⛔ %s tried placing an animal outside their plot bounds!", player.Name))
			-- Tell the client the placement failed so they can restore their preview
			spawnEvent:FireClient(player, false)
			return
		end

		-- Spawn the animal securely
		local animalClone = sourceTemplate:Clone()
		animalClone:PivotTo(CFrame.new(clickPosition))
		animalClone.Parent = farmZone

		-- Apply metadata tags so your movement script and tracker pick it up!
		animalClone:SetAttribute("Player", player.Name)
		animalClone:SetAttribute("AnimalType", animalType)
		CollectionService:AddTag(animalClone, "Animal")

		-- Explicitly set network ownership so client physics handle tracking
		local rootPart = animalClone:WaitForChild("HumanoidRootPart", 5) :: BasePart?
		if rootPart then
			rootPart:SetNetworkOwner(player)
		end

		-- Destroy the tool out of their hands cleanly
		activeTool:Destroy()
		print(string.format("🍳 Spawned %s at plot %s", animalType, player.Name))
	else
		warn("❌ Animal type template missing from ReplicatedStorage: " .. tostring(animalType))
	end
end)
