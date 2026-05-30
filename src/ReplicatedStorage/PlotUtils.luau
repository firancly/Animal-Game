local PlotUtils = {}

-- Reusable component: Mathematical function to verify if a point is within a Part's bounds on X and Z
function PlotUtils.isPointInPlot(point: Vector3, plotPart: Part): boolean
	local plotCFrame = plotPart.CFrame
	local plotSize = plotPart.Size

	-- Transform the world position into the plot's local space
	local localPoint = plotCFrame:PointToObjectSpace(point)

	-- Check bounds with a 2-stud safety inner margin
	local halfX = (plotSize.X / 2) - 2
	local halfZ = (plotSize.Z / 2) - 2

	return math.abs(localPoint.X) <= halfX and math.abs(localPoint.Z) <= halfZ
end

-- Reusable component: Securely locate the physical Farm part belonging to a specific player
function PlotUtils.getPlayerFarmPart(player: Player): Part?
	local farmsFolder = workspace:FindFirstChild("Farms")
	local playerPlotFolder = farmsFolder
		and (farmsFolder:FindFirstChild(player.Name) or farmsFolder:FindFirstChild("Ow0"))

	if playerPlotFolder then
		return playerPlotFolder:FindFirstChild("Farm") :: Part?
	end
	return nil
end

return PlotUtils
