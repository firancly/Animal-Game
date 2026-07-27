-- Single global script (not per-plot) — keeps every "Incubator"-tagged instance's
-- "Player" attribute in sync with its parent plot's OwnerUserId, which
-- PlotManager.server.luau sets/clears on join/leave.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local INCUBATOR_TAG = "Incubator"
local OWNER_WAIT_TIMEOUT = 10 -- seconds to allow OwnerUserId to actually get assigned

local function waitForOwnerUserId(plot: Instance, timeout: number)
	local ownerUserId = plot:GetAttribute("OwnerUserId")
	local elapsed = 0
	while ownerUserId == "" and elapsed < timeout do
		task.wait(0.5)
		elapsed += 0.5
		ownerUserId = plot:GetAttribute("OwnerUserId")
	end
	return ownerUserId
end

local function updateIncubatorOwner(incubator: Instance, plot: Instance)
	local ownerUserId = plot:GetAttribute("OwnerUserId")
	local ownerPlayer = ownerUserId and Players:GetPlayerByUserId(tonumber(ownerUserId))

	incubator:SetAttribute("Player", ownerPlayer and ownerPlayer.Name or nil)
end

local function setupIncubator(incubator: Instance)
	local plot = incubator.Parent
	if not plot then
		return
	end

	-- Only the initial check waits — give an already-in-flight assignment time
	-- to land. Later updates (from the signal below) react immediately, since
	-- an owner actually clearing to nil on leave shouldn't be waited out.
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
