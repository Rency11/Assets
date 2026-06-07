local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")

local DataManager = require(ServerScriptService.Main.DataManager)
local QuestSystem = require(ServerScriptService.Classes.QuestSystem)

local AddQuest = {} 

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
        
        local Quest = part:GetAttribute("QuestName")
        local QuestDescription = part:GetAttribute("QuestDescription")
        local QuestReward = part:GetAttribute("QuestReward")
        local QuestNumberOfRewards = part:GetAttribute("QuestNumberOfRewards")
        if Quest and QuestDescription and QuestReward and QuestNumberOfRewards then
            QuestSystem.QuestClass.new(player, Quest, QuestDescription, QuestNumberOfRewards, QuestReward)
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

CollectionService:GetInstanceAddedSignal("AddQuest"):Connect(ConnectPart)
CollectionService:GetInstanceRemovedSignal("AddQuest"):Connect(RemoveConnections)

for _, instance: Instance in CollectionService:GetTagged("AddQuest") do
    if instance:IsA("BasePart") then
        ConnectPart(instance :: BasePart)
    end
end

Players.PlayerRemoving:Connect(function(player)
    playerCds[player] = nil
end)

Players.PlayerAdded:Connect(function(player)
    warn(player)
    local folder = player:WaitForChild("PlayerData")
    local dataLoaded = folder:WaitForChild("DataLoaded")
    repeat task.wait() until dataLoaded.Value == true
    
    QuestSystem:LoadQuest(player)
end)

return AddQuest