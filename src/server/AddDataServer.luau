--!strict
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")

local DataManager = require(ServerScriptService.Main.DataManager)

local AddDataServer = {} 

local parts: { [number]: Instance } = {}
local playerCds: { [Player]: boolean } = {}

local function ConnectPart(part: BasePart)
	if table.find(parts, part) then return end
	table.insert(parts, part)
	part.Touched:Connect(function(hit: BasePart)
		local player = Players:GetPlayerFromCharacter(hit.Parent::Model)
		if not player then return end
		if playerCds[player] then return end
		playerCds[player] = true
		
		local key = part:GetAttribute("Key")
		local value = part:GetAttribute("Value") or 1
		if typeof(key) == "string" and typeof(value) == "number" then
			DataManager:Increment(player, key, value)
			print("Incremented"..key.." for "..player.Name.." by "..value)
		end
		
		task.delay(2, function()
			playerCds[player] = nil
		end)
	end)
end

local function RemoveConnections(part: BasePart)
	local index = table.find(parts, part)
	if index then
		table.remove(parts, index)
	end
end

CollectionService:GetInstanceAddedSignal("AddData"):Connect(ConnectPart)
CollectionService:GetInstanceRemovedSignal("AddData"):Connect(RemoveConnections)

for _, instance: Instance in CollectionService:GetTagged("AddData") do
	if instance:IsA("BasePart") then
		ConnectPart(instance :: BasePart)
	end
end

Players.PlayerRemoving:Connect(function(player)
	playerCds[player] = nil
end)

return AddDataServer
