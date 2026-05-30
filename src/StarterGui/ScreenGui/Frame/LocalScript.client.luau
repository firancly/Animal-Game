local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

-- 1. UI INSTANCE REFERENCES
local ShopFrame = script.Parent :: Frame
local CloseButton = ShopFrame:WaitForChild("CloseButton") :: TextButton
local TimerLabel = ShopFrame:WaitForChild("TimerLabel") :: TextLabel
local ItemScroller = ShopFrame:WaitForChild("ItemScroller") :: ScrollingFrame

-- 2. RANDOM EGG DATA SETTINGS
local EGG_DATA = {
	{ Name = "Common Egg", Price = 500, Rarity = "Common", Color = Color3.fromRGB(130, 200, 130) },
	{ Name = "Spotted Egg", Price = 1200, Rarity = "Uncommon", Color = Color3.fromRGB(120, 160, 220) },
	{ Name = "Stripy Egg", Price = 3500, Rarity = "Rare", Color = Color3.fromRGB(200, 100, 220) },
	{ Name = "Mystic Obsidian Egg", Price = 9000, Rarity = "Epic", Color = Color3.fromRGB(220, 130, 50) },
}

local restockTimeLeft = 300 -- 5 minutes in seconds

-- 3. FUNCTION TO GENERATE A SINGLE-COLUMN ROW DYNAMICALLY
local function createItemRow(index: number, data: table)
	local rowFrame = Instance.new("Frame")
	rowFrame.Name = "Item_" .. data.Name
	rowFrame.Size = UDim2.new(1, -10, 0, 70) -- Full width of scroller, 70 studs/pixels high
	rowFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
	rowFrame.BorderSizePixel = 0

	-- Rounded Corners for professional look
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = rowFrame

	-- Colored Indicator Border for Rarity
	local rarityAccent = Instance.new("Frame")
	rarityAccent.Size = UDim2.new(0, 6, 1, 0)
	rarityAccent.BackgroundColor3 = data.Color
	rarityAccent.BorderSizePixel = 0
	rarityAccent.Parent = rowFrame
	local accentCorner = Instance.new("UICorner")
	accentCorner.CornerRadius = UDim.new(0, 8)
	accentCorner.Parent = rarityAccent

	-- Item Title Name Label
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(0.4, 0, 0.5, 0)
	nameLabel.Position = UDim2.new(0, 20, 0.1, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = data.Name
	nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Font = Enum.Font.SourceSansBold
	nameLabel.TextSize = 20
	nameLabel.Parent = rowFrame

	-- Rarity Tag Label
	local rarityLabel = Instance.new("TextLabel")
	rarityLabel.Size = UDim2.new(0.4, 0, 0.3, 0)
	rarityLabel.Position = UDim2.new(0, 20, 0.55, 0)
	rarityLabel.BackgroundTransparency = 1
	rarityLabel.Text = string.upper(data.Rarity)
	rarityLabel.TextColor3 = data.Color
	rarityLabel.TextXAlignment = Enum.TextXAlignment.Left
	rarityLabel.Font = Enum.Font.SourceSans
	rarityLabel.TextSize = 14
	rarityLabel.Parent = rowFrame

	-- Buy Button
	local buyButton = Instance.new("TextButton")
	buyButton.Size = UDim2.new(0.25, 0, 0.6, 0)
	buyButton.Position = UDim2.new(0.72, 0, 0.2, 0)
	buyButton.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
	buyButton.Text = "$" .. data.Price
	buyButton.Font = Enum.Font.SourceSansBold
	buyButton.TextSize = 18
	buyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	buyButton.Parent = rowFrame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = buyButton

	-- Click Action Connection
	buyButton.MouseButton1Click:Connect(function()
		print("🛒 Player clicked to purchase:", data.Name)
		-- Connect your remote function trigger here down the line!
		-- e.g., ReplicatedStorage.HatchAnimalRequest:InvokeServer(data.Name)
	end)

	rowFrame.Parent = ItemScroller
end

-- 4. INITIALIZE THE ROW GENERATION SYSTEM
local function populateShop()
	-- Clear out old objects first if renewing items
	for _, child in ipairs(ItemScroller:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end

	for index, eggConfig in ipairs(EGG_DATA) do
		createItemRow(index, eggConfig)
	end

	-- Match canvas height to dynamic content row tallies
	ItemScroller.CanvasSize = UDim2.new(0, 0, 0, (#EGG_DATA * 75) + 10)
end

-- 5. LIVE COUNTDOWN COUNT TIMER LOOP
local function startRestockTimer()
	task.spawn(function()
		while restockTimeLeft > 0 do
			local minutes = math.floor(restockTimeLeft / 60)
			local seconds = restockTimeLeft % 60
			TimerLabel.Text = string.format("Restocking in: %02d:%02d", minutes, seconds)

			task.wait(1)
			restockTimeLeft -= 1

			if restockTimeLeft <= 0 then
				TimerLabel.Text = "RESTOCKING..."
				task.wait(1)
				restockTimeLeft = 300 -- Loop reset timer back to 5 mins
				populateShop() -- Reroll / refresh list rows
			end
		end
	end)
end

-- 6. CLOSE INTERACTION BUTTON CONTROL
CloseButton.MouseButton1Click:Connect(function()
	ShopFrame.Visible = false
end)

-- RUN INITIALIZER LAUNCHERS
populateShop()
startRestockTimer()