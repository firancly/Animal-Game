local Players = game:GetService("Players")

local CurrencyState = require(script.Parent.CurrencyState)

Players.PlayerAdded:Connect(CurrencyState.setupLeaderstats)

-- Handle any players who loaded in before this script finished executing (Studio testing)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(CurrencyState.setupLeaderstats, player)
end