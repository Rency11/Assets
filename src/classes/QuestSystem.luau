type QuestData = {
    name: string,
    description: string,
    numberOfRewards: number,
    reward: string,
}

local QuestSystem = {}
QuestSystem.__index = QuestSystem

local QuestClass = {}
QuestClass.__index = QuestClass

local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local DataManager = require(ServerScriptService.Main.DataManager)

local QuestSystemEvent:RemoteEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("QuestSystemEvent")
local QuestReward:BindableEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("QuestReward")

local activeQuests: { [number]: { [string]: QuestData } } = {}

function QuestClass.new(player: Player, name: string, description: string, numberOfRewards: number, reward: string)
    local userId = player.UserId

    if not activeQuests[userId] then
        activeQuests[userId] = {}
    end

    if activeQuests[userId][name] then
        warn("[QuestSystem] Quest already exists: " .. name)
        return nil
    end

    local data: QuestData = {
        name = name,
        description = description,
        numberOfRewards = numberOfRewards,
        reward = reward,
    }

    activeQuests[userId][name] = data

    local questLog = DataManager:Get(player, "questLog") or {}
    table.insert(questLog, data)
    DataManager:Set(player, "questLog", questLog)

    print("[QuestSystem] Quest added: " .. name)

    local self = setmetatable(data, QuestClass)
    return self
end

function QuestClass.fromSave(data: QuestData)
    return setmetatable(data, QuestClass)
end

function QuestSystem:LoadQuest(player: Player)
    local userId = player.UserId
    activeQuests[userId] = {}

    local questLog = DataManager:Get(player, "questLog") or {}
    for _, data in ipairs(questLog) do
        if data.name then
            local quest = QuestClass.fromSave(data)
            activeQuests[userId][data.name] = quest  
            warn("[QuestSystem] Loaded quest:", data.name)
        end
    end
end

function QuestSystem:GetQuestLog(player: Player): { QuestData }
    local userId = player.UserId
    if not activeQuests[userId] then return {} end

    local result = {}
    for _, quest in pairs(activeQuests[userId]) do
        table.insert(result, quest)
    end
    return result
end

function QuestSystem:HasQuest(player: Player, name: string): boolean
    local log = activeQuests[player.UserId]
    return log ~= nil and log[name] ~= nil
end

function QuestSystem:CompleteQuest(player: Player, name: string)
    local userId = player.UserId

    if not activeQuests[userId] or not activeQuests[userId][name] then
        warn("[QuestSystem] Quest not found: " .. name)
        return false
	end
	
	local dataQuest = activeQuests[userId][name]

    activeQuests[userId][name] = nil

    local questLog = DataManager:Get(player, "questLog") or {}
    for i = #questLog, 1, -1 do
        if questLog[i].name == name then
            table.remove(questLog, i)
            break
        end
    end
    DataManager:Set(player, "questLog", questLog)
	
	QuestReward:Fire(player, dataQuest)
	
    print("[QuestSystem] Quest completed: " .. name)
    return true
end

function QuestSystem:GetQuest(player: Player, name: string): QuestData?
    local log = activeQuests[player.UserId]
    if not log then return nil end
    return log[name]
end

function QuestSystem:UnloadPlayer(player: Player)
    activeQuests[player.UserId] = nil
end

Players.PlayerRemoving:Connect(function(player)
    QuestSystem:UnloadPlayer(player)
end)

QuestSystemEvent.OnServerEvent:Connect(function(player, act, name, data)
	local userId = player.UserId

	if act == "Complete" and name then
		QuestSystem:CompleteQuest(player, name)
	elseif act == "Add" and data and data.name then
		QuestClass.new(player, data.name, data.description, data.numberOfRewards, data.reward)
	end

	QuestSystemEvent:FireClient(player, activeQuests[userId] or {})
end)
QuestSystem.QuestClass = QuestClass
return QuestSystem