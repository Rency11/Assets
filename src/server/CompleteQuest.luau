local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")

local DataManager = require(ServerScriptService.Main.DataManager)
local QuestSystem = require(ServerScriptService.Classes.QuestSystem)

local CompleteQuest = {} 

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
        if Quest then
            QuestSystem:CompleteQuest(player, Quest)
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

CollectionService:GetInstanceAddedSignal("CompleteQuest"):Connect(ConnectPart)
CollectionService:GetInstanceRemovedSignal("CompleteQuest"):Connect(RemoveConnections)

for _, instance: Instance in CollectionService:GetTagged("CompleteQuest") do
    if instance:IsA("BasePart") then
        ConnectPart(instance :: BasePart)
    end
end

Players.PlayerRemoving:Connect(function(player)
    playerCds[player] = nil
end)

return CompleteQuest