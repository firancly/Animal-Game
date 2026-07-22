local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EggConfig = require(ReplicatedStorage:WaitForChild("Configs"):WaitForChild("EggConfig"))
local buyEggEvent = ReplicatedStorage:WaitForChild("BuyEggRequest")

local LocalPlayer = Players.LocalPlayer
local ScreenGui = script.Parent :: ScreenGui

-- 1. EGG DATA CONFIGURATION — built from EggConfig, in the order the shop should list them
local EGG_ORDER = { "Dogg", "Penguin", "Lion" }

local function buildEggData()
	local eggData = {}
	for _, eggType in ipairs(EGG_ORDER) do
		local config = EggConfig[eggType]
		if config then
			table.insert(eggData, {
				EggType = eggType,
				Name = config.DisplayName,
				Price = config.Price,
				Rarity = config.Rarity,
				Color = config.Color,
			})
		else
			warn(string.format("⚠️ EggConfig has no entry for '%s'", eggType))
		end
	end
	return eggData
end

local EGG_DATA = buildEggData()

local restockTimeLeft = 300 -- 5 minutes

-- 2. THE MAIN COZY GARDEN FRAME ASSEMBLY
local ShopFrame = Instance.new("Frame")
ShopFrame.Name = "GardenEggShopFrame"
ShopFrame.Size = UDim2.fromOffset(460, 520)
ShopFrame.Position = UDim2.new(0.5, -230, 0.5, -260)
ShopFrame.BackgroundColor3 = Color3.fromRGB(46, 35, 28) -- Deep Rich Terracotta Brown
ShopFrame.BorderSizePixel = 0
ShopFrame.Parent = ScreenGui
ShopFrame.Visible = false -- Start with the shop hidden until the player interacts with Steve

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 16)
mainCorner.Parent = ShopFrame

-- Wooden Plank Border Stroke
local frameStroke = Instance.new("UIStroke")
frameStroke.Thickness = 4
frameStroke.Color = Color3.fromRGB(101, 74, 56) -- Dark Wood Finish
frameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
frameStroke.Parent = ShopFrame

-- Leafy Green Header Bar
local headerBar = Instance.new("Frame")
headerBar.Name = "HeaderBar"
headerBar.Size = UDim2.new(1, -24, 0, 60)
headerBar.Position = UDim2.fromOffset(12, 12)
headerBar.BackgroundColor3 = Color3.fromRGB(46, 117, 74) -- Vibrant Foliage Green
headerBar.BorderSizePixel = 0
headerBar.Parent = ShopFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 10)
headerCorner.Parent = headerBar

-- Dynamic Title String Label
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(0.6, 0, 1, 0)
titleLabel.Position = UDim2.new(0, 16, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "🥚 EGG MARKET"
titleLabel.TextColor3 = Color3.fromRGB(247, 245, 230) -- Cream Soft White
titleLabel.Font = Enum.Font.FredokaOne
titleLabel.TextSize = 24
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = headerBar

-- Growth / Nest Restock Timer Label
local timerLabel = Instance.new("TextLabel")
timerLabel.Name = "TimerLabel"
timerLabel.Size = UDim2.new(1, -24, 0, 30)
timerLabel.Position = UDim2.new(0, 12, 0, 80)
timerLabel.BackgroundTransparency = 1
timerLabel.Text = "⏳ Next Nest Cycle: --:--"
timerLabel.TextColor3 = Color3.fromRGB(222, 184, 135) -- Soft Burlywood Tan
timerLabel.Font = Enum.Font.SourceSansItalic
timerLabel.TextSize = 16
timerLabel.TextXAlignment = Enum.TextXAlignment.Left
timerLabel.Parent = ShopFrame

-- Exit / Close Button ("X")
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 36, 0, 36)
closeButton.Position = UDim2.new(1, -48, 0.5, -18)
closeButton.BackgroundColor3 = Color3.fromRGB(180, 70, 70)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.Font = Enum.Font.SourceSansBold
closeButton.TextSize = 18
closeButton.Parent = headerBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeButton

-- Scrolling Frame Container (The Nest Box)
local itemScroller = Instance.new("ScrollingFrame")
itemScroller.Name = "ItemScroller"
itemScroller.Size = UDim2.new(1, -24, 1, -140)
itemScroller.Position = UDim2.new(0, 12, 0, 115)
itemScroller.BackgroundTransparency = 1
itemScroller.BorderSizePixel = 0
itemScroller.ScrollBarThickness = 6
itemScroller.ScrollBarImageColor3 = Color3.fromRGB(101, 74, 56)
itemScroller.Parent = ShopFrame

-- Grid Flow Layout Formatting
local uiListLayout = Instance.new("UIListLayout")
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Padding = UDim.new(0, 10)
uiListLayout.Parent = itemScroller

-- 3. ORGANIC PLANTED ROW COMPONENT DESIGN ENGINE
local function populateShopRows()
	for _, child in ipairs(itemScroller:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	for index, data in ipairs(EGG_DATA) do
		-- The Row Box (Looks like a nested earthy incubator slot)
		local rowFrame = Instance.new("Frame")
		rowFrame.Name = "Egg_" .. data.Name
		rowFrame.Size = UDim2.new(1, -10, 0, 80)
		rowFrame.BackgroundColor3 = Color3.fromRGB(61, 48, 40) -- Dark rich soil/nest color
		rowFrame.BorderSizePixel = 0
		rowFrame.LayoutOrder = index

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 10)
		rowCorner.Parent = rowFrame

		local rowStroke = Instance.new("UIStroke")
		rowStroke.Thickness = 2
		rowStroke.Color = Color3.fromRGB(79, 61, 49)
		rowStroke.Parent = rowFrame

		-- Color Rarity Leaf Accent Indicator
		local leafAccent = Instance.new("Frame")
		leafAccent.Size = UDim2.new(0, 8, 0, 40)
		leafAccent.Position = UDim2.new(0, 12, 0.5, -20)
		leafAccent.BackgroundColor3 = data.Color
		leafAccent.BorderSizePixel = 0
		leafAccent.Parent = rowFrame

		local leafCorner = Instance.new("UICorner")
		leafCorner.CornerRadius = UDim.new(1, 0) -- Petal shape
		leafCorner.Parent = leafAccent

		-- Item Name Label
		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(0.5, 0, 0.4, 0)
		nameLabel.Position = UDim2.new(0, 32, 0.15, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = data.Name
		nameLabel.TextColor3 = Color3.fromRGB(245, 240, 225)
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.Font = Enum.Font.SourceSansBold
		nameLabel.TextSize = 20
		nameLabel.Parent = rowFrame

		-- Rarity Subscript Metadata Tag
		local rarityLabel = Instance.new("TextLabel")
		rarityLabel.Size = UDim2.new(0.5, 0, 0.3, 0)
		rarityLabel.Position = UDim2.new(0, 32, 0.55, 0)
		rarityLabel.BackgroundTransparency = 1
		rarityLabel.Text = "❖ " .. string.upper(data.Rarity)
		rarityLabel.TextColor3 = data.Color
		rarityLabel.TextXAlignment = Enum.TextXAlignment.Left
		rarityLabel.Font = Enum.Font.SourceSans
		rarityLabel.TextSize = 13
		rarityLabel.Parent = rowFrame

		-- Purchase Sprout/Egg Button
		local buyButton = Instance.new("TextButton")
		buyButton.Size = UDim2.new(0, 115, 0, 44)
		buyButton.Position = UDim2.new(1, -130, 0.5, -22)
		buyButton.BackgroundColor3 = Color3.fromRGB(59, 133, 85) -- Soft Sprout/Egg Green
		buyButton.Text = "Hatch: $" .. data.Price
		buyButton.Font = Enum.Font.SourceSansBold
		buyButton.TextSize = 16
		buyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
		buyButton.Parent = rowFrame

		local btnCorner = Instance.new("UICorner")
		btnCorner.CornerRadius = UDim.new(0, 8)
		btnCorner.Parent = buyButton

		local btnStroke = Instance.new("UIStroke")
		btnStroke.Thickness = 1.5
		btnStroke.Color = Color3.fromRGB(46, 105, 67)
		btnStroke.Parent = buyButton

		-- Click Handler Hooks
		buyButton.MouseButton1Click:Connect(function()
			buyEggEvent:FireServer(data.EggType)
		end)

		rowFrame.Parent = itemScroller
	end

	itemScroller.CanvasSize = UDim2.new(0, 0, 0, (#EGG_DATA * 90) + 10)
end

-- 4. LIVE RESTOCK CYCLE COUNT DOWN TIMER LOOP
local function runNestCycleTimer()
	task.spawn(function()
		while restockTimeLeft > 0 do
			local mins = math.floor(restockTimeLeft / 60)
			local secs = restockTimeLeft % 60
			timerLabel.Text = string.format("⏳ Next Nest Cycle Restock: %02d:%02d", mins, secs)

			task.wait(1)
			restockTimeLeft -= 1

			if restockTimeLeft <= 0 then
				timerLabel.Text = "🥚 REFRESHING MARKET NESTS..."
				task.wait(2)
				restockTimeLeft = 300
				populateShopRows()
			end
		end
	end)
end

-- 5. WINDOW MANAGEMENT INTERACTION CLOSE HOOK
closeButton.MouseButton1Click:Connect(function()
	ShopFrame.Visible = false
end)

-- RUN COMPONENT MOUNT ENGINE
populateShopRows()
runNestCycleTimer()

-- 6. PROXIMITY PROMPT INTERACTION WITH STEVE
local function setupStevePrompt()
	-- Safely navigate the workspace to find Steve's prompt container
	local steve = workspace:WaitForChild("Steve", 5)
	local prompt = steve and steve:FindFirstChildOfClass("ProximityPrompt")

	if prompt then
		-- Customize prompt settings directly via code to match the theme
		prompt.ObjectText = "Steve"
		prompt.ActionText = "Open Egg Market"
		prompt.HoldDuration = 0.2

		-- Listen for the player interacting with Steve
		prompt.Triggered:Connect(function(player)
			if player == LocalPlayer then
				-- Toggle frame visibility on
				ShopFrame.Visible = true
			end
		end)

		-- print("✅ Securely connected Garden Egg Shop to Steve's ProximityPrompt!")
	else
		warn("⚠️ Could not find Steve, the Buy part, or the ProximityPrompt in Workspace!")
	end
end

-- RUN STEVE PROMPT INITIALIZATION
setupStevePrompt()
