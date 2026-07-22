local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FarmsFolder = workspace:WaitForChild("Farms")

local PlotManager = require(ReplicatedStorage.PlotManager)

-- [Player] = PlotInstance
local assignedPlots = {}

-- Helper: Find a plot that isn't owned by anyone yet
local function getAvailablePlot()
	for _, plot in ipairs(FarmsFolder:GetChildren()) do
		-- If a plot doesn't have an owner attribute assigned, it's free real estate!
		if plot:GetAttribute("OwnerUserId") == "" then
			return plot
		end
	end
	return nil
end

local function onPlayerAdded(player: Player)
	local availablePlot = getAvailablePlot()

	if not availablePlot then
		warn("❌ No available tycoon plots left for player: " .. player.Name)
		return
	end

	-- 1. Cache the assignment internally
	assignedPlots[player] = availablePlot

	-- 2. Lock the plot metadata with attributes
	availablePlot:SetAttribute("OwnerUserId", tostring(player.UserId))

	-- 3. Rename the plot folder dynamically so client scripts can easily locate it
	availablePlot.Name = player.Name

	print(string.format("🏡 Successfully assigned %s to %s", availablePlot.Name, player.Name))
end

local function onPlayerRemoving(player: Player)
	local playerPlot = assignedPlots[player]

	if playerPlot then
		-- 1. Free up the metadata locks
		playerPlot:SetAttribute("OwnerUserId", nil)

		-- 2. Clear out any remaining spawned animals belonging to this plot so it's clean
		-- (Since animals are tagged "WanderingAnimal", we wipe them from this specific workspace tree)
		for _, descendant in ipairs(playerPlot:GetDescendants()) do
			if descendant:IsA("Model") and game:GetService("CollectionService"):HasTag(descendant, "Animal") then
				descendant:Destroy()
			end
		end

		-- 3. Revert the folder name back to a generic sequence index so the loop can re-index it later
		-- We use a generic fallback or just slice an arbitrary placeholder index back on it
		playerPlot.Name = "Plot_Available"

		-- 4. Clear tracking cache
		assignedPlots[player] = nil
		print(string.format("♻️ Cleaned up and released plot for: %s", player.Name))
	end
end

-- Connect Lifecycle Events
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

-- Handle any players who loaded in before the script finished executing (Studio testing)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end
