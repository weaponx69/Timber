local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid")
		
		-- Download the player's real Roblox outfit
		local success, description = pcall(function()
			return Players:GetHumanoidDescriptionFromUserId(player.UserId)
		end)
		
		-- Forcefully unanchor every single part in the body so they don't get stuck!
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = false
			end
		end
		
		-- Apply their outfit to the dummy
		if success and description then
			-- Add a tiny delay to ensure the character has fully spawned
			task.wait(0.1)
			humanoid:ApplyDescription(description)
		end
	end)
end)
