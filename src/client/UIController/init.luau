--!strict
local CollectionService = game:GetService("CollectionService")

local Tabs = require(script:WaitForChild("Tabs") :: ModuleScript) :: any

type ButtonInfo = {
	ButtonName: string,
	Button: GuiButton,
	Arg1: string?,
}

type ButtonAction = (info: ButtonInfo) -> ()

type ActionConnectionMap = {
	[GuiButton]: {
		[string]: RBXScriptConnection,
	},
}

local UIController = {}
UIController.Connections = {
	ActionConnections = {} :: ActionConnectionMap,
}

UIController.ButtonFunctions = {
	MainButton = function(info: ButtonInfo)
		Tabs.ToggleTab(info.Arg1 or info.ButtonName)
	end,

	CloseButton = function(info: ButtonInfo)
		Tabs.CloseActive(info.Arg1 or info.ButtonName)
	end,
} :: {[string]: ButtonAction}

UIController.SoundOnPress = nil :: Sound?

function UIController.ConnectButton(Button: Instance, Tag: string, Action: ButtonAction)
	if not Button:IsA("GuiButton") then
		warn("Object to be tagged is not a button:", Button)
		return
	end

	local connection = Button.Activated:Connect(function()
		local info: ButtonInfo = {
			ButtonName = Button.Name,
			Button = Button,
			Arg1 = Button:GetAttribute("ButtonArg1") :: string?,
		}

		local sound = UIController.SoundOnPress
		if sound then
			sound:Play()
		end

		Action(info)
	end)

	local actionConnections = UIController.Connections.ActionConnections
	if not actionConnections[Button] then
		actionConnections[Button] = {}
	end

	local oldConnection = actionConnections[Button][Tag]
	if oldConnection then
		oldConnection:Disconnect()
	end

	actionConnections[Button][Tag] = connection
end

function UIController.DisconnectButton(Button: Instance, Tag: string)
	if not Button:IsA("GuiButton") then
		return
	end

	local actionConnections = UIController.Connections.ActionConnections
	local buttonConnections = actionConnections[Button]
	if not buttonConnections then
		return
	end

	local tagConnection = buttonConnections[Tag]
	if tagConnection then
		tagConnection:Disconnect()
		buttonConnections[Tag] = nil
	end
end

function UIController.Init()
	for Tag, Action in pairs(UIController.ButtonFunctions) do
		for _, Button in ipairs(CollectionService:GetTagged(Tag)) do
			UIController.ConnectButton(Button, Tag, Action)
		end

		CollectionService:GetInstanceAddedSignal(Tag):Connect(function(Button: Instance)
			UIController.ConnectButton(Button, Tag, Action)
		end)

		CollectionService:GetInstanceRemovedSignal(Tag):Connect(function(Button: Instance)
			UIController.DisconnectButton(Button, Tag)
		end)
	end
end

UIController.Init()

return UIController