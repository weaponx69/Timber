local Tool = script.Parent
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = nil
local isSwinging = false

local slashAnim = Instance.new("Animation")
slashAnim.AnimationId = "rbxassetid://122790504963083" -- Horizontal Slash (Main)

local chopAnim = Instance.new("Animation")
chopAnim.AnimationId = "rbxassetid://115684044181873" -- Vertical Chop (Secondary)

local slashTrack = nil
local chopTrack = nil
local gui = nil

local function doSlash()
	if isSwinging then return end
	if not slashTrack then return end
	isSwinging = true
	slashTrack:Play()
	task.wait(0.6)
	isSwinging = false
end

local function doChop()
	if isSwinging then return end
	if not chopTrack then return end
	isSwinging = true
	chopTrack:Play()
	task.wait(0.6)
	isSwinging = false
end

local function createButtons()
	local playerGui = player:WaitForChild("PlayerGui")
	gui = Instance.new("ScreenGui")
	gui.Name = "AxeControls"
	gui.ResetOnSpawn = false
	
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.Parent = gui
	
	-- Create Slash Button
	local slashBtn = Instance.new("TextButton")
	slashBtn.Name = "SlashButton"
	slashBtn.Size = UDim2.new(0, 100, 0, 100)
	slashBtn.Position = UDim2.new(1, -120, 1, -240)
	slashBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	slashBtn.TextColor3 = Color3.new(1, 1, 1)
	slashBtn.TextScaled = true
	slashBtn.Text = "Slash\n(E)"
	slashBtn.Parent = frame
	local uiCorner1 = Instance.new("UICorner")
	uiCorner1.CornerRadius = UDim.new(1, 0)
	uiCorner1.Parent = slashBtn
	
	-- Create Chop Button
	local chopBtn = Instance.new("TextButton")
	chopBtn.Name = "ChopButton"
	chopBtn.Size = UDim2.new(0, 100, 0, 100)
	chopBtn.Position = UDim2.new(1, -240, 1, -120)
	chopBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	chopBtn.TextColor3 = Color3.new(1, 1, 1)
	chopBtn.TextScaled = true
	chopBtn.Text = "Chop\n(Q)"
	chopBtn.Parent = frame
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = UDim.new(1, 0)
	uiCorner2.Parent = chopBtn
	
	-- Connect clicks
	slashBtn.Activated:Connect(doSlash)
	chopBtn.Activated:Connect(doChop)
	
	gui.Parent = playerGui
end

local function onEquipped()
	character = Tool.Parent
	local humanoid = character:WaitForChild("Humanoid")
	local animator = humanoid:WaitForChild("Animator")
	
	slashTrack = animator:LoadAnimation(slashAnim)
	slashTrack.Priority = Enum.AnimationPriority.Action
	slashTrack.Looped = false
	
	chopTrack = animator:LoadAnimation(chopAnim)
	chopTrack.Priority = Enum.AnimationPriority.Action
	chopTrack.Looped = false
	
	createButtons()
end

local function onUnequipped()
	if gui then
		gui:Destroy()
		gui = nil
	end
	
	if slashTrack then slashTrack:Stop() end
	if chopTrack then chopTrack:Stop() end
	character = nil
	isSwinging = false
end

Tool.Equipped:Connect(onEquipped)
Tool.Unequipped:Connect(onUnequipped)

-- Allow PC players to still use E and Q keys
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if not character then return end
	
	if input.KeyCode == Enum.KeyCode.E then
		doSlash()
	elseif input.KeyCode == Enum.KeyCode.Q then
		doChop()
	end
end)

-- Allow standard left-click to do the main slash naturally
Tool.Activated:Connect(doSlash)

if Tool.Parent and Tool.Parent:FindFirstChildOfClass("Humanoid") then
	onEquipped()
end
