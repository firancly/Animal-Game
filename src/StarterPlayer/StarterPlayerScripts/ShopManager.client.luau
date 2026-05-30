local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- 1. DATA CONFIGURATION (Your Eggs)
local EGG_DATA = {
	{ Name = "Common Egg", Price = 500, Rarity = "Common", Color = Color3.fromRGB(130, 200, 130) },
	{ Name = "Spotted Egg", Price = 1200, Rarity = "Uncommon", Color = Color3.fromRGB(120, 160, 220) },
	{ Name = "Stripy Egg", Price = 3500, Rarity = "Rare", Color = Color3.fromRGB(200, 100, 220) },
	{ Name = "Mystic Obsidian Egg", Price = 9000, Rarity = "Epic", Color = Color3.fromRGB(220, 130, 50) },
}

local restockTimeLeft = 300 -- 5 minutes in seconds

-- 2. DYNAMICALLY GENERATE THE MAIN SHOP FRAMES
local ScreenGui = script.Parent :: ScreenGui

local ShopFrame = Instance.new("Frame")
ShopFrame.Name = "ShopFrame"
ShopFrame.Size = UDim2.new(0, 450, 0, 500)
ShopFrame.Position = UDim2.new(0.5, -225, 0.5, -250) -- Perfect center anchor
ShopFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
ShopFrame.BorderSizePixel = 0
ShopFrame.Visible = true -- Set to false initially later if you want a shop button to open it
ShopFrame.Parent = ScreenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = ShopFrame

-- Title Label
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(0.6, 0, 0, 50)
titleLabel.Position = UDim2.new(0, 20, 0, 10)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "EGG SHOP"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 28
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = ShopFrame

-- Restock Timer Label
local timerLabel = Instance.new("TextLabel")
timerLabel.Name = "TimerLabel"
timerLabel.Size = UDim2.new(0.5, 0, 0, 30)
timerLabel.Position = UDim2.new(0, 20, 0, 50)
timerLabel.BackgroundTransparency = 1
timerLabel.Text = "Restocking in: --:--"
timerLabel.TextColor3 = Color3.fromRGB(180, 180, 185)
timerLabel.Font = Enum.Font.SourceSansItalic
timerLabel.TextSize = 16
timerLabel.TextXAlignment = Enum.TextXAlignment.Left
timerLabel.Parent = ShopFrame

-- Close Button ("X")
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 40, 0, 40)
closeButton.Position = UDim2.new(1, -50, 0, 15)
closeButton.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.Font = Enum.Font.SourceSansBold
closeButton.TextSize = 22
closeButton.Parent = ShopFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeButton

-- Scrolling Frame Container
local itemScroller = Instance.new("ScrollingFrame")
itemScroller.Name = "ItemScroller"
itemScroller.Size = UDim2.new(1, -40, 1, -110)
itemScroller.Position = UDim2.new(0, 20, 0, 90)
itemScroller.BackgroundTransparency = 1
itemScroller.BorderSizePixel = 0
itemScroller.ScrollBarThickness = 6
itemScroller.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 85)
itemScroller.Parent = ShopFrame

-- List Layout (Auto-handles 1 column row formatting)
local uiListLayout = Instance.new("UIListLayout")
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Padding = UDim.new(0, 8)
uiListLayout.Parent = itemScroller

-- 3. DYNAMIC ROW GENERATION ENGINE
local function populateShopRows()
	-- Clean up existing item frames if running a restock reset
	for _, child in ipairs(itemScroller:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	for index, data in ipairs(EGG_DATA) do
		local rowFrame = Instance.new("Frame")
		rowFrame.Name = "Item_" .. data.Name
		rowFrame.Size = UDim2.new(1, -10, 0, 75) -- Fills structural column width elegantly
		rowFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
		rowFrame.BorderSizePixel = 0
		rowFrame.LayoutOrder = index

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 8)
		rowCorner.Parent = rowFrame

		-- Left Rarity Bar Indicator Accent
		local rarityAccent = Instance.new("Frame")
		rarityAccent.Size = UDim2.new(0, 6, 1, 0)
		rarityAccent.BackgroundColor3 = data.Color
		rarityAccent.BorderSizePixel = 0
		rarityAccent.Parent = rowFrame

		local accentCorner = Instance.new("UICorner")
		accentCorner.CornerRadius = UDim.new(0, 8)
		accentCorner.Parent = rarityAccent

		-- Item String Name
		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(0.5, 0, 0.5, 0)
		nameLabel.Position = UDim2.new(0, 20, 0.12, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = data.Name
		nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.Font = Enum.Font.SourceSansBold
		nameLabel.TextSize = 20
		nameLabel.Parent = rowFrame

		-- Subtext Rarity Metadata Value
		local rarityLabel = Instance.new("TextLabel")
		rarityLabel.Size = UDim2.new(0.5, 0, 0.3, 0)
		rarityLabel.Position = UDim2.new(0, 20, 0.58, 0)
		rarityLabel.BackgroundTransparency = 1
		rarityLabel.Text = string.upper(data.Rarity)
		rarityLabel.TextColor3 = data.Color
		rarityLabel.TextXAlignment = Enum.TextXAlignment.Left
		rarityLabel.Font = Enum.Font.SourceSans
		rarityLabel.TextSize = 13
		rarityLabel.Parent = rowFrame

		-- Purchase Action Button
		local buyButton = Instance.new("TextButton")
		buyButton.Size = UDim2.new(0, 110, 0, 42)
		buyButton.Position = UDim2.new(1, -125, 0.5, -21)
		buyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 85)
		buyButton.Text = "$" .. data.Price
		buyButton.Font = Enum.Font.SourceSansBold
		buyButton.TextSize = 18
		buyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
		buyButton.Parent = rowFrame

		local btnCorner = Instance.new("UICorner")
		btnCorner.CornerRadius = UDim.new(0, 6)
		btnCorner.Parent = buyButton

		-- Connect Purchase Callbacks securely
		buyButton.MouseButton1Click:Connect(function()
			print("🛒 [Fired client call] Purchasing item:", data.Name)
			-- Path down your RemoteFunction pipeline later:
			-- game.ReplicatedStorage.HatchAnimalRequest:InvokeServer(data.Name)
		end)

		rowFrame.Parent = itemScroller
	end

	-- Scales dynamic slider canvas viewport tracking size match bounds perfectly
	itemScroller.CanvasSize = UDim2.new(0, 0, 0, (#EGG_DATA * 83) + 10)
end

-- 4. LIVE RESTOCK TIME ENGINE COUNTER LOOP
local function runRestockTimerSystem()
	task.spawn(function()
		while restockTimeLeft > 0 do
			local mins = math.floor(restockTimeLeft / 60)
			local secs = restockTimeLeft % 60
			timerLabel.Text = string.format("Restocking in: %02d:%02d", mins, secs)

			task.wait(1)
			restockTimeLeft -= 1

			if restockTimeLeft <= 0 then
				timerLabel.Text = "RESTOCKING NEW STOCK..."
				task.wait(1.5)
				restockTimeLeft = 300 -- Re-init loop timer cap ceiling limit sequence
				populateShopRows()
			end
		end
	end)
end

-- 5. STRUCTURAL INTERACTION HOOK WINDOW LOGIC
closeButton.MouseButton1Click:Connect(function()
	ShopFrame.Visible = false
end)

-- RUN GENERATION ASSEMBLY PROCEDURES ON LOADING BOOTUPUP
populateShopRows()
runRestockTimerSystem()
