-- local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- local CollectionService = game:GetService("CollectionService")

-- local spawnEvent = ReplicatedStorage:WaitForChild("SpawnAnimalEvent")
-- local animalTemplates = ReplicatedStorage:WaitForChild("Animals")

-- -- 1. THE HARD CONFIG CEILING LIMIT
-- local MAX_ANIMALS_PER_PLOT = 2

-- -- 2. THE INTERNAL MASTER STORAGE (Exploiters have 0% access to this)
-- local livePlotCounts = {}

-- -- Helper function to physically count how many tagged animals are inside a player's folder
-- local function getWorkspaceAnimalCount(plotFolder: Folder): number
-- 	local count = 0
-- 	local farmPart = plotFolder:FindFirstChild("Farm")

-- 	if farmPart then
-- 		for _, child in ipairs(farmPart:GetChildren()) do
-- 			if child:IsA("Model") and CollectionService:HasTag(child, "Animal") then
-- 				count += 1
-- 			end
-- 		end
-- 	end
-- 	return count
-- end

-- -- Mathematical function to verify if a point is within a Part's bounds on X and Z
-- local function isPointInPlot(point: Vector3, plotPart: Part): boolean
-- 	local plotCFrame = plotPart.CFrame
-- 	local plotSize = plotPart.Size

-- 	local localPoint = plotCFrame:PointToObjectSpace(point)

-- 	local halfX = (plotSize.X / 2) - 2
-- 	local halfZ = (plotSize.Z / 2) - 2

-- 	return math.abs(localPoint.X) <= halfX and math.abs(localPoint.Z) <= halfZ
-- end

-- -- SINGLE GLOBAL GATEWAY
-- spawnEvent.OnServerEvent:Connect(function(player, clickPosition)
-- 	local character = player.Character
-- 	if not character then
-- 		return
-- 	end

-- 	-- Verify they are holding a tool
-- 	local activeTool = character:FindFirstChildOfClass("Tool")
-- 	if not activeTool then
-- 		return
-- 	end

-- 	local eggPart = activeTool:FindFirstChild("Egg")
-- 	if not eggPart then
-- 		return
-- 	end

-- 	local animalType = eggPart:GetAttribute("AnimalType")
-- 	local sourceTemplate = animalTemplates:FindFirstChild(animalType)

-- 	if not animalType or not sourceTemplate then
-- 		warn("❌ Animal template missing!")
-- 		return
-- 	end

-- 	-- Locate plot folder (workspace.Farms.Ow0)
-- 	local farmsFolder = workspace:FindFirstChild("Farms")
-- 	local playerPlotFolder = farmsFolder
-- 		and (farmsFolder:FindFirstChild(player.Name) or farmsFolder:FindFirstChild("Ow0"))

-- 	if not playerPlotFolder then
-- 		warn("❌ Plot folder not found for player: " .. player.Name)
-- 		return
-- 	end

-- 	local farmZone = playerPlotFolder:FindFirstChild("Farm") :: Part?
-- 	if not farmZone then
-- 		return
-- 	end

-- 	-- 🛑 CHECK 1: Is the placement coordinate inside their actual plot area?
-- 	if not isPointInPlot(clickPosition, farmZone) then
-- 		warn(string.format("⛔ %s tried placing outside plot bounds!", player.Name))
-- 		spawnEvent:FireClient(player, false)
-- 		return -- DEAD STOP
-- 	end

-- 	-- 🛑 CHECK 2: Is the plot already completely full?
-- 	local internalCount = livePlotCounts[player.UserId] or 0
-- 	local workspaceCount = getWorkspaceAnimalCount(playerPlotFolder)

-- 	if internalCount >= MAX_ANIMALS_PER_PLOT or workspaceCount >= MAX_ANIMALS_PER_PLOT then
-- 		warn(
-- 			string.format(
-- 				"⛔ HARD PLACEMENT BLOCK: %s is at capacity! (%d/%d)",
-- 				player.Name,
-- 				workspaceCount,
-- 				MAX_ANIMALS_PER_PLOT
-- 			)
-- 		)
-- 		spawnEvent:FireClient(player, false)
-- 		return -- DEAD STOP (Code below will absolutely not run)
-- 	end

-- 	--  EXECUTE SPAWN (Only runs if ALL checks passed perfectly above)
-- 	local animalClone = sourceTemplate:Clone()
-- 	animalClone:PivotTo(CFrame.new(clickPosition))
-- 	animalClone.Parent = farmZone

-- 	-- Set secure metadata tags
-- 	animalClone:SetAttribute("Player", player.Name)
-- 	animalClone:SetAttribute("AnimalType", animalType)
-- 	CollectionService:AddTag(animalClone, "Animal")

-- 	-- Give network physics ownership to player
-- 	local rootPart = animalClone:WaitForChild("HumanoidRootPart", 5) :: BasePart?
-- 	if rootPart then
-- 		rootPart:SetNetworkOwner(player)
-- 	end

-- 	-- Update counts and destroy the tool safely
-- 	livePlotCounts[player.UserId] = workspaceCount + 1
-- 	spawnEvent:FireClient(player, true)
-- 	activeTool:Destroy()

-- 	print(
-- 		string.format(
-- 			"✅ Successfully spawned %s for %s (%d/%d)",
-- 			animalType,
-- 			player.Name,
-- 			workspaceCount + 1,
-- 			MAX_ANIMALS_PER_PLOT
-- 		)
-- 	)
-- end)

-- -- GLOBAL CLEANUP MONITOR
-- CollectionService:GetInstanceRemovedSignal("Animal"):Connect(function(destroyedAnimal)
-- 	local ownerName = destroyedAnimal:GetAttribute("Player")
-- 	if not ownerName then
-- 		return
-- 	end

-- 	local player = game:GetService("Players"):FindFirstChild(ownerName)
-- 	if player and livePlotCounts[player.UserId] then
-- 		livePlotCounts[player.UserId] = math.max(0, livePlotCounts[player.UserId] - 1)
-- 	end
-- end)

-- game:GetService("Players").PlayerRemoving:Connect(function(player)
-- 	livePlotCounts[player.UserId] = nil
-- end)
