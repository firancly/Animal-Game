-- Single global script (not per-plot) — keeps every "Incubator"-tagged instance's
-- "OwnerUserId" attribute in sync with its parent plot's OwnerUserId, which
-- PlotManager.server.luau sets/clears on join/leave.

local CollectionService = game:GetService("CollectionService")

local FarmsFolder = workspace:WaitForChild("Farms")

local INCUBATOR_TAG = "Incubator"
local OWNER_WAIT_TIMEOUT = 10 -- seconds to allow OwnerUserId to actually get assigned

local function isUnowned(ownerUserId): boolean
	return ownerUserId == nil or ownerUserId == ""
end

-- walk up to whichever ancestor is a direct child of Farms — that's the plot
local function findPlot(incubator: Instance): Instance?
	local current = incubator.Parent
	while current and current.Parent ~= FarmsFolder do
		current = current.Parent
	end
	return current
end

local function waitForOwnerUserId(plot: Instance, timeout: number)
	local ownerUserId = plot:GetAttribute("OwnerUserId")
	local elapsed = 0
	while isUnowned(ownerUserId) and elapsed < timeout do
		task.wait(0.5)
		elapsed += 0.5
		ownerUserId = plot:GetAttribute("OwnerUserId")
	end
	return ownerUserId
end

local function updateIncubatorOwner(incubator: Instance, plot: Instance)
	local ownerUserId = plot:GetAttribute("OwnerUserId")

	if isUnowned(ownerUserId) then
		-- clear it instead of leaving a stale value behind
		incubator:SetAttribute("OwnerUserId", nil)
	else
		incubator:SetAttribute("OwnerUserId", ownerUserId)
	end
end

local function setupIncubator(incubator: Instance)
	local plot = findPlot(incubator)
	if not plot then
		-- standalone incubators (e.g. IncubatorExample) have no plot to sync
		-- from, they just rely on the auto-claim in Incubator.server.luau
		print(string.format("Incubator '%s' has no plot under Farms — leaving ownership to auto-claim", incubator:GetFullName()))
		return
	end

	-- only wait on the initial check, the signal below covers later changes
	waitForOwnerUserId(plot, OWNER_WAIT_TIMEOUT)
	updateIncubatorOwner(incubator, plot)

	plot:GetAttributeChangedSignal("OwnerUserId"):Connect(function()
		updateIncubatorOwner(incubator, plot)
	end)
end

CollectionService:GetInstanceAddedSignal(INCUBATOR_TAG):Connect(setupIncubator)

for _, incubator in ipairs(CollectionService:GetTagged(INCUBATOR_TAG)) do
	setupIncubator(incubator)
end
