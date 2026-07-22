local PlotUtils = {}

-- Verify if a point is within a Part's bounds on X and Z
function PlotUtils.isPointInPlot(point: Vector3, plotPart: Part): boolean
	local plotCFrame = plotPart.CFrame
	local plotSize = plotPart.Size

	-- Transform the world position into the plot's local space
	local localPoint = plotCFrame:PointToObjectSpace(point)

	-- Check bounds with a 2 stud safety inner margin
	local halfX = (plotSize.X / 2) - 2
	local halfZ = (plotSize.Z / 2) - 2

	return math.abs(localPoint.X) <= halfX and math.abs(localPoint.Z) <= halfZ
end

function PlotUtils.getPlotForPlayer(player: Player): Instance?
	local farmsFolder = workspace:FindFirstChild("Farms")
	if not farmsFolder then
		return nil
	end

	local userIdString = tostring(player.UserId)
	for _, plot in ipairs(farmsFolder:GetChildren()) do
		if plot:GetAttribute("OwnerUserId") == userIdString then
			return plot
		end
	end

	return nil
end

-- Locate the Farm part belonging to a specific player
function PlotUtils.getPlayerFarmPart(player: Player): Part?
	local plot = PlotUtils.getPlotForPlayer(player)
	return plot and plot:FindFirstChild("Farm") :: BasePart?
end

return PlotUtils
