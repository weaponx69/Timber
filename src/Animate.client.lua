print("ANIMATE SCRIPT IS RUNNING!")
local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local animator = humanoid:FindFirstChild("Animator")
if not animator then
	animator = Instance.new("Animator")
	animator.Parent = humanoid
end

local idleAnim = Instance.new("Animation")
idleAnim.AnimationId = "rbxassetid://180435571"

local walkAnim = Instance.new("Animation")
walkAnim.AnimationId = "rbxassetid://180426354"

local jumpAnim = Instance.new("Animation")
jumpAnim.AnimationId = "rbxassetid://125750702"

local fallAnim = Instance.new("Animation")
fallAnim.AnimationId = "rbxassetid://180436148"

local idleTrack = animator:LoadAnimation(idleAnim)
local walkTrack = animator:LoadAnimation(walkAnim)
local jumpTrack = animator:LoadAnimation(jumpAnim)
local fallTrack = animator:LoadAnimation(fallAnim)

-- Start idling immediately
idleTrack:Play()

humanoid.Running:Connect(function(speed)
	if speed > 0.1 then
		if not walkTrack.IsPlaying then
			walkTrack:Play()
			idleTrack:Stop()
		end
	else
		if not idleTrack.IsPlaying then
			idleTrack:Play()
			walkTrack:Stop()
		end
	end
end)

humanoid.StateChanged:Connect(function(oldState, newState)
	if newState == Enum.HumanoidStateType.Jumping then
		jumpTrack:Play()
	elseif newState == Enum.HumanoidStateType.Freefall then
		fallTrack:Play()
	elseif newState == Enum.HumanoidStateType.Landed then
		fallTrack:Stop()
		jumpTrack:Stop()
	end
end)
