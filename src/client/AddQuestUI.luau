local AddQuestUI = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local GuiTabs = playerGui:WaitForChild("Tabs")
local AddQuestTab = GuiTabs:WaitForChild("AddQuestTab")

local QuestSystemEvent = ReplicatedStorage.Events.QuestSystemEvent

local Find = require(ReplicatedStorage.Helpers.Find)

local NameOfQuestBox = Find.ByTag("NameOfQuest", AddQuestTab)
local DescriptionBox = Find.ByTag("Description", AddQuestTab)
local NumberOfRewardsBox = Find.ByTag("NumberOfRewards", AddQuestTab)
local RewardBox = Find.ByTag("RewardTag", AddQuestTab)
local AddButton = Find.ByTag("AddButton", AddQuestTab)
local TextWarn = Find.ByTag("TextWarn", AddQuestTab)

local ALLOWED_REWARDS = { coins = true, xp = true, level = true }

local TWEEN_INFO = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local showTween = TweenService:Create(TextWarn, TWEEN_INFO, {TextTransparency = 0})
local hideTween = TweenService:Create(TextWarn, TWEEN_INFO, {TextTransparency = 1})

local function showNotification(text, color, autoHide)
	TextWarn.Visible = true
	TextWarn.Text = text
	TextWarn.TextColor3 = color

	TextWarn.TextTransparency = 1
	local appearTween = TweenService:Create(
		TextWarn,
		TWEEN_INFO,
		{ TextTransparency = 0 }
	)
	appearTween:Play()

	if autoHide then
		task.delay(3, function()
			if TextWarn.Text == text then
				local hideTween = TweenService:Create(
					TextWarn,
					TWEEN_INFO,
					{ TextTransparency = 1 }
				)
				hideTween:Play()
			end
		end)
	end
end

local function clearFields()
	NameOfQuestBox.Text = ""
	DescriptionBox.Text = ""
	NumberOfRewardsBox.Text = ""
	RewardBox.Text = ""
end

AddButton.Activated:Connect(function()
	local nameQuest = NameOfQuestBox.Text
	local descriptionQuest = DescriptionBox.Text
	local numberOfRewardsQuest = tonumber(NumberOfRewardsBox.Text)
	local rewardQuest = string.lower(RewardBox.Text)

	if table.find({nameQuest, descriptionQuest, NumberOfRewardsBox.Text, RewardBox.Text}, "") then
		showNotification("Please fill in all fields!", Color3.fromRGB(255, 75, 75), false)
		return
	end

	if not numberOfRewardsQuest then
		showNotification("Reward amount must be a number!", Color3.fromRGB(255, 75, 75), false)
		return
	end

	if not ALLOWED_REWARDS[rewardQuest] then
		showNotification("Invalid reward type! Use: coins, xp, level", Color3.fromRGB(255, 75, 75), false)
		return
	end

	local questData = {
		name = nameQuest,
		description = descriptionQuest,
		numberOfRewards = numberOfRewardsQuest,
		reward = rewardQuest
	}
	QuestSystemEvent:FireServer("Add", nil, questData)

	clearFields()
	showNotification("Success! New quest has been added.", Color3.fromRGB(75, 255, 75), true)
end)

return AddQuestUI
