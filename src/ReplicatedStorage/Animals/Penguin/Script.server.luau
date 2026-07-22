local penguin = script.Parent
local humanoid = penguin:WaitForChild("Humanoid")
local rootPart = penguin:WaitForChild("HumanoidRootPart")

humanoid.WalkSpeed = 5.5 -- Adjust speed here

-- 1. Animation Setup
local animator = humanoid:FindFirstChild("Animator")
if not animator then
	animator = Instance.new("Animator")
	animator.Parent = humanoid
end

local penguinAnim = Instance.new("Animation")
penguinAnim.AnimationId = "rbxassetid://109507315801634"

local walkTrack = animator:LoadAnimation(penguinAnim)
walkTrack.Looped = true 

-- 2. Smart Animation Controller
-- This listens for changes in the penguin's movement speed
humanoid.Running:Connect(function(speed)
	if speed > 0.1 then
		-- If speed is greater than 0.1, the penguin is walking
		if not walkTrack.IsPlaying then
			walkTrack:Play()
		end
	else
		-- If speed is near 0, the penguin is idling or turning in place
		if walkTrack.IsPlaying then
			walkTrack:Stop()
		end
	end
end)

-- 3. Movement Logic (Walk, Stop, Repeat)
local WALK_RADIUS = 25
local startPosition = rootPart.Position

local function getRandomDestination()
	local randomX = math.random(-WALK_RADIUS, WALK_RADIUS)
	local randomZ = math.random(-WALK_RADIUS, WALK_RADIUS)
	return Vector3.new(startPosition.X + randomX, startPosition.Y, startPosition.Z + randomZ)
end

while true do
	-- Pick a spot and walk to it
	local targetPosition = getRandomDestination()
	humanoid:MoveTo(targetPosition)

	-- Wait for the penguin to reach the spot
	humanoid.MoveToFinished:Wait()

	-- Make the penguin idle/stop for 1 to 3 seconds before walking again
	task.wait(math.random(1, 3))
end