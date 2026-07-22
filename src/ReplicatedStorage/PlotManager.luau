local PlotManager = {}

function PlotManager.getPlotForPlayer(player: Player): Instance?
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

function PlotManager.getFarmPart(player: Player): BasePart?
	local plot = PlotManager.getPlotForPlayer(player)
	return plot and plot:FindFirstChild("Farm") :: BasePart?
end

return PlotManager
