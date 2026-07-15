local Tool = script.Parent
local Handle = Tool:WaitForChild("Handle")

local isSwinging = false
local canSwing = true

Tool.Activated:Connect(function()
	if not canSwing then return end
	canSwing = false
	isSwinging = true
	
	task.wait(0.6)
	isSwinging = false
	task.wait(0.2)
	canSwing = true
end)

Handle.Touched:Connect(function(hit)
	if not isSwinging then return end
	
	local model = hit.Parent
	if model and model.Name == "Tree" and hit.Name == "Trunk" then
		isSwinging = false
		local chopEvent = model:FindFirstChild("Chop")
		if chopEvent and chopEvent:IsA("BindableEvent") then
			chopEvent:Fire(Tool)
		end
	end
end)
