local Tree = script.Parent

-- Smartly find the Trunk and Stump, even if they aren't named perfectly
local Trunk = Tree:FindFirstChild("Trunk") 
if not Trunk then
	-- Fallback: Just grab the first part that isn't the stump
	for _, part in ipairs(Tree:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "Stump" then
			Trunk = part
			break
		end
	end
end

local Stump = Tree:FindFirstChild("Stump") 

-- Apply "Superglue" (WeldConstraints) to hold the tree together
local originalCFrames = {}
if Trunk then
	Trunk.Anchored = true
	originalCFrames[Trunk] = Trunk.CFrame
	
	for _, part in ipairs(Tree:GetChildren()) do
		if part:IsA("BasePart") and part ~= Trunk and part ~= Stump then
			-- Save original position for respawning
			originalCFrames[part] = part.CFrame
			
			-- Superglue it to the trunk
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = Trunk
			weld.Part1 = part
			weld.Parent = Trunk
			
			-- Unanchor the leaves so they rely on the trunk's glue instead of floating
			part.Anchored = false
		end
	end
end

local maxChops = 3
local chopsLeft = maxChops
local isFallen = false

local chopEvent = Tree:FindFirstChild("Chop") or Instance.new("BindableEvent")
chopEvent.Name = "Chop"
chopEvent.Parent = Tree

local function createChopEffect(position)
	if not Trunk then return end
	local attachment = Instance.new("Attachment")
	attachment.Position = Trunk.CFrame:PointToObjectSpace(position)
	attachment.Parent = Trunk
	
	local particles = Instance.new("ParticleEmitter")
	particles.Color = ColorSequence.new(Color3.fromRGB(163, 116, 68))
	particles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 0)
	})
	particles.Speed = NumberRange.new(5, 10)
	particles.Lifetime = NumberRange.new(0.5, 1)
	particles.Rate = 0
	particles.Parent = attachment
	
	particles:Emit(15)
	
	task.delay(1, function()
		attachment:Destroy()
	end)
end

chopEvent.Event:Connect(function(axeTool)
	if isFallen or not Trunk then return end
	
	chopsLeft = chopsLeft - 1
	
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://9120760447"
	sound.Volume = 0.5
	sound.Parent = Trunk
	sound:Play()
	sound.Ended:Connect(function() sound:Destroy() end)
	
	local axePos = axeTool.Handle.Position
	createChopEffect(axePos)
	
	if chopsLeft <= 0 then
		isFallen = true
		
		-- Unanchor the trunk so the whole glued tree falls over!
		Trunk.Anchored = false
		
		local fallSound = Instance.new("Sound")
		fallSound.SoundId = "rbxassetid://9114227845"
		fallSound.Volume = 0.6
		fallSound.Parent = Trunk
		fallSound:Play()
		fallSound.Ended:Connect(function() fallSound:Destroy() end)
		
		-- Apply velocity to push it over
		local character = axeTool.Parent
		local pushDirection
		if character and character:FindFirstChild("HumanoidRootPart") then
			local playerPos = character.HumanoidRootPart.Position
			pushDirection = (Trunk.Position - playerPos)
			pushDirection = Vector3.new(pushDirection.X, 0, pushDirection.Z).Unit
		else
			local angle = math.random() * math.pi * 2
			pushDirection = Vector3.new(math.cos(angle), 0, math.sin(angle))
		end
		
		-- Lift slightly to break collision with the stump
		Trunk.CFrame = Trunk.CFrame * CFrame.new(0, 0.2, 0.1)
		pcall(function()
			Trunk.AssemblyLinearVelocity = pushDirection * 12 + Vector3.new(0, 3, 0)
			Trunk.AssemblyAngularVelocity = pushDirection:Cross(Vector3.new(0, 1, 0)) * 3
		end)
		
		-- Wait 10 seconds before respawning
		task.delay(10, function()
			-- Teleport back and re-anchor
			for part, cframe in pairs(originalCFrames) do
				pcall(function()
					part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					part.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
				end)
				part.CFrame = cframe
				if part == Trunk then
					part.Anchored = true
				end
			end
			
			chopsLeft = maxChops
			isFallen = false
		end)
	end
end)
