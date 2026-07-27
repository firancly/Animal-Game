local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")

local ANIMALS_GROUP = "Animals"
local GROUND_GROUP = "Ground"
local PLAYERS_GROUP = "Players"
local FARMERS_GROUP = "Farmers"

local function registerGroup(name: string)
	-- Errors if the group already exists (e.g. after a server restart in Studio) — safe to ignore
	pcall(function()
		PhysicsService:RegisterCollisionGroup(name)
	end)
end

registerGroup(ANIMALS_GROUP)
registerGroup(GROUND_GROUP)
registerGroup(PLAYERS_GROUP)
registerGroup(FARMERS_GROUP)

PhysicsService:CollisionGroupSetCollidable(ANIMALS_GROUP, GROUND_GROUP, true)
PhysicsService:CollisionGroupSetCollidable(ANIMALS_GROUP, ANIMALS_GROUP, false)
PhysicsService:CollisionGroupSetCollidable(ANIMALS_GROUP, PLAYERS_GROUP, false)
PhysicsService:CollisionGroupSetCollidable(ANIMALS_GROUP, FARMERS_GROUP, false)
PhysicsService:CollisionGroupSetCollidable(PLAYERS_GROUP, FARMERS_GROUP, false)

-- Assign every plot's ground part to the Ground group
local farmsFolder = workspace:FindFirstChild("Farms")
if farmsFolder then
	for _, plot in ipairs(farmsFolder:GetChildren()) do
		local farmPart = plot:FindFirstChild("Farm")
		if farmPart and farmPart:IsA("BasePart") then
			farmPart.CollisionGroup = GROUND_GROUP
		end
	end
end

-- Assign every player's character parts to the Players group, on spawn and respawn
local function setCharacterCollisionGroup(character: Model)
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CollisionGroup = PLAYERS_GROUP
		end
	end
end

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(setCharacterCollisionGroup)
	if player.Character then
		setCharacterCollisionGroup(player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end
