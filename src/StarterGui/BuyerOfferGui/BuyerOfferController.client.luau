local ReplicatedStorage = game:GetService("ReplicatedStorage")

local buyerOfferEvent = ReplicatedStorage:WaitForChild("BuyerOfferEvent")

local ScreenGui = script.Parent :: ScreenGui

-- 1. OFFER FRAME ASSEMBLY
local offerFrame = Instance.new("Frame")
offerFrame.Name = "BuyerOfferFrame"
offerFrame.Size = UDim2.fromOffset(380, 200)
offerFrame.Position = UDim2.new(0, 20, 1, -220)
offerFrame.BackgroundColor3 = Color3.fromRGB(46, 35, 28)
offerFrame.BorderSizePixel = 0
offerFrame.Visible = false
offerFrame.Parent = ScreenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 16)
frameCorner.Parent = offerFrame

local frameStroke = Instance.new("UIStroke")
frameStroke.Thickness = 3
frameStroke.Color = Color3.fromRGB(101, 74, 56)
frameStroke.Parent = offerFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(1, -24, 0, 32)
titleLabel.Position = UDim2.fromOffset(12, 16)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "A buyer has an offer!"
titleLabel.TextColor3 = Color3.fromRGB(247, 245, 230)
titleLabel.Font = Enum.Font.FredokaOne
titleLabel.TextSize = 22
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = offerFrame

local detailsLabel = Instance.new("TextLabel")
detailsLabel.Name = "DetailsLabel"
detailsLabel.Size = UDim2.new(1, -24, 0, 70)
detailsLabel.Position = UDim2.fromOffset(12, 54)
detailsLabel.BackgroundTransparency = 1
detailsLabel.Text = ""
detailsLabel.RichText = true
detailsLabel.TextColor3 = Color3.fromRGB(222, 184, 135)
detailsLabel.Font = Enum.Font.SourceSans
detailsLabel.TextSize = 18
detailsLabel.TextWrapped = true
detailsLabel.TextXAlignment = Enum.TextXAlignment.Left
detailsLabel.TextYAlignment = Enum.TextYAlignment.Top
detailsLabel.Parent = offerFrame

local acceptButton = Instance.new("TextButton")
acceptButton.Name = "AcceptButton"
acceptButton.Size = UDim2.fromOffset(160, 44)
acceptButton.Position = UDim2.fromOffset(12, 140)
acceptButton.BackgroundColor3 = Color3.fromRGB(59, 133, 85)
acceptButton.Text = "Accept"
acceptButton.Font = Enum.Font.SourceSansBold
acceptButton.TextSize = 18
acceptButton.TextColor3 = Color3.fromRGB(255, 255, 255)
acceptButton.Parent = offerFrame

local acceptCorner = Instance.new("UICorner")
acceptCorner.CornerRadius = UDim.new(0, 8)
acceptCorner.Parent = acceptButton

local declineButton = Instance.new("TextButton")
declineButton.Name = "DeclineButton"
declineButton.Size = UDim2.fromOffset(160, 44)
declineButton.Position = UDim2.fromOffset(196, 140)
declineButton.BackgroundColor3 = Color3.fromRGB(180, 70, 70)
declineButton.Text = "Decline"
declineButton.Font = Enum.Font.SourceSansBold
declineButton.TextSize = 18
declineButton.TextColor3 = Color3.fromRGB(255, 255, 255)
declineButton.Parent = offerFrame

local declineCorner = Instance.new("UICorner")
declineCorner.CornerRadius = UDim.new(0, 8)
declineCorner.Parent = declineButton

-- 2. RESPONSE HANDLING
local function respond(accepted: boolean)
	offerFrame.Visible = false
	buyerOfferEvent:FireServer(accepted)
end

acceptButton.MouseButton1Click:Connect(function()
	respond(true)
end)

declineButton.MouseButton1Click:Connect(function()
	respond(false)
end)

-- 3. SHOW THE OFFER WHEN THE SERVER SENDS ONE
buyerOfferEvent.OnClientEvent:Connect(function(offer)
	local percentText = ""
	if offer.BasePrice and offer.BasePrice > 0 then
		local percentDiff = ((offer.Price - offer.BasePrice) / offer.BasePrice) * 100
		local isGoodDeal = percentDiff >= 0
		local color = isGoodDeal and Color3.fromRGB(80, 220, 100) or Color3.fromRGB(230, 90, 90)
		local sign = isGoodDeal and "+" or ""

		percentText = string.format(
			' <font color="#%s">(%s%d%%)</font>',
			color:ToHex(),
			sign,
			math.round(percentDiff)
		)
	end

	detailsLabel.Text = string.format(
		"%s wants to buy your %s for $%d%s.",
		tostring(offer.BuyerName),
		tostring(offer.AnimalType or offer.AnimalName),
		offer.Price,
		percentText
	)
	offerFrame.Visible = true
end)
