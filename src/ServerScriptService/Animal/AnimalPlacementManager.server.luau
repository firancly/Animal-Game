local ReplicatedStorage = game:GetService("ReplicatedStorage")
local spawnEvent = ReplicatedStorage:WaitForChild("SpawnAnimalEvent")

-- Import components
local PlotUtils = require(ReplicatedStorage:WaitForChild("PlotUtils"))
local AnimalSpawner = require(ReplicatedStorage:WaitForChild("AnimalSpawner"))

spawnEvent.OnServerEvent:Connect(function(player, clickPosition)
	local character = player.Character
	if not character then
		return
	end

	-- 1. Find and lock down the tool instance before doing anything else
	local activeTool = character:FindFirstChildOfClass("Tool")
	if not activeTool then
		warn("❌ Server: No active tool found to place from!")
		return
	end

	local templateName = activeTool:GetAttribute("TemplateName")

	if not templateName then
		warn("❌ Server: Equipped tool is missing placement attributes.")
		return
	end

	-- 2. Validate Plot Location using our custom utility component
	local farmZone = PlotUtils.getPlayerFarmPart(player)
	if not farmZone then
		warn("❌ Server: Could not find the physical farm zone part for " .. player.Name)
		spawnEvent:FireClient(player, false)
		return
	end

	if not PlotUtils.isPointInPlot(clickPosition, farmZone) then
		warn("⛔ Server: Placement attempt was outside plot boundaries.")
		spawnEvent:FireClient(player, false)
		return
	end

	-- 3. Validate Capacity Attributes directly from the Part state
	local maxAllowed = farmZone:GetAttribute("MaxAnimals") or 5
	local currentCount = farmZone:GetAttribute("CurrentAnimals") or 0
	if currentCount >= maxAllowed then
		warn("⛔ Server: Plot capacity full!")
		spawnEvent:FireClient(player, false)
		return
	end

	-- 4. DESTROY THE TOOL FIRST
	activeTool:Destroy()

	-- 5. RUN THE CENTRAL SPAWNER WITH STRICT EXPLICIT PARNTING
	local success = AnimalSpawner.spawn(player, templateName, CFrame.new(clickPosition), farmZone)

	if success then
		-- Tell client to clean up their preview frames permanently
		spawnEvent:FireClient(player, true)
		print(string.format("✅ Successfully placed %s for %s", templateName, player.Name))
	else
		-- If the spawner failed for some technical reason, let the client retry
		warn("❌ Server: Central spawner function failed to generate instance.")
		spawnEvent:FireClient(player, false)
	end
end)
