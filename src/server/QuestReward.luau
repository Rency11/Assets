local QuestReward = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local DataManager = require(ServerScriptService:WaitForChild("Main"):WaitForChild("DataManager"))

local QuestRewardEvent:BindableEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("QuestReward")

local ALLOWED_REWARDS = { coins = true, xp = true, level = true }

QuestRewardEvent.Event:Connect(function(player, data)
	if not ALLOWED_REWARDS[data.reward] then
		warn("Invalid reward key: " .. tostring(data.reward))
		return
	end
	local result = DataManager:Increment(player, data.reward, data.numberOfRewards)
	if result then
		print("Reward given to player: " .. player.Name)
	else
		warn("Failed to give reward to player: " .. player.Name)
	end
end)

return QuestReward