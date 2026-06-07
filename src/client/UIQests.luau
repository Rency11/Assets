local UIQuests = {}

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Find = require(ReplicatedStorage:WaitForChild("Helpers"):WaitForChild("Find"))
local QuestSystemEvent:RemoteEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("QuestSystemEvent")

local PlayerGUI = player:WaitForChild("PlayerGui")
local TabsGUI = PlayerGUI:WaitForChild("Tabs")

local QuestTab = Find.ByTag("QuestTab", TabsGUI)
local ScrollQuest = QuestTab:WaitForChild("Frame"):WaitForChild("ScrollingFrame")
local template = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Template")

local function addTemp(data)
    for _, child in ScrollQuest:GetChildren() do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    
	for _, v in data do
        local newTemp = template:Clone()
        newTemp.Parent = ScrollQuest
        newTemp:FindFirstChild("Name").Text = v.name
        newTemp:FindFirstChild("Description").Text = v.description
		newTemp:FindFirstChild("Reward").Text = v.reward ..": ".. v.numberOfRewards
		
		newTemp:FindFirstChild("TextButton").Activated:Connect(function()
			QuestSystemEvent:FireServer("Complete", v.name)
		end)
    end
end

local function setLoading(isLoading: boolean)
	local loadingLabel = QuestTab:FindFirstChild("Frame"):FindFirstChild("LoadingLabel") 
    if loadingLabel then
        loadingLabel.Visible = isLoading
    end
    ScrollQuest.Visible = not isLoading
end

local function onQuestTabEnabled()
    if QuestTab.Enabled == true then
        setLoading(true)
        QuestSystemEvent:FireServer()
    end
end

QuestSystemEvent.OnClientEvent:Connect(function(data)
    setLoading(false)
    
    if not data then return end
    addTemp(data)
end)

QuestTab:GetPropertyChangedSignal("Enabled"):Connect(onQuestTabEnabled)

onQuestTabEnabled()


return UIQuests
