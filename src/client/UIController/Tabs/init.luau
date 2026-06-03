--!strict
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer
if not localPlayer then
	error("Tabs module must run on the client")
end

local Anims = require(script:WaitForChild("Anims") :: ModuleScript) :: any

type TabMap = {
	[string]: ScreenGui,
}

type FrameSizeMap = {
	[string]: UDim2,
}

local Tabs = {}

Tabs.TabAddConn = nil :: RBXScriptConnection?
Tabs.TabRemoveConn = nil :: RBXScriptConnection?

Tabs.TabOpenTime = 0.2
Tabs.TabOpenType = "Pop"
Tabs.TabCloseTime = 0.2
Tabs.TabCloseType = "Pop"
Tabs.TabTag = "UITab"
Tabs.ActiveTab = nil :: string?
Tabs.Tabs = {} :: TabMap
Tabs.FrameSizes = {} :: FrameSizeMap
Tabs.EnableCameraEffect = true

local camera: Camera? = workspace.CurrentCamera
local originalFieldOfView = if camera then camera.FieldOfView else 70

local function refreshCamera()
	camera = workspace.CurrentCamera
	if camera then
		originalFieldOfView = camera.FieldOfView
	end
end

local function playCameraTween(targetFieldOfView: number)
	if not Tabs.EnableCameraEffect then
		return
	end

	local currentCamera = camera or workspace.CurrentCamera
	if not currentCamera then
		return
	end

	local tween = TweenService:Create(
		currentCamera,
		TweenInfo.new(0.2),
		{ FieldOfView = targetFieldOfView }
	)
	tween:Play()
end

localPlayer.CharacterAdded:Connect(function()
	refreshCamera()
end)

function Tabs.GetOnlyFrame(Tab: string): Frame?
	local tabGui = Tabs.Tabs[Tab]
	if not tabGui then
		return nil
	end

	local foundFrame: Frame? = nil

	for _, child in ipairs(tabGui:GetChildren()) do
		if child:IsA("Frame") and child.Visible then
			if foundFrame then
				warn("Tab", Tab, "has more than one visible Frame. Group them into one to use animations.")
				return nil
			end
			foundFrame = child
		end
	end

	return foundFrame
end

function Tabs.IsActiveTab(Tab: string): boolean
	local tab = Tabs.Tabs[Tab]
	return tab ~= nil and tab.Enabled
end

function Tabs.ScrollToFrame(tabName: string, targetFrameName: string)
	local tab = Tabs.Tabs[tabName]
	if not tab or not tab.Enabled then
		warn("ScrollToFrame: Tab not found or not open:", tabName)
		return
	end

	local mainFrame = Tabs.GetOnlyFrame(tabName)
	if not mainFrame then
		warn("ScrollToFrame: 'No single visible Frame found in tab", tabName)
		return
	end

	local scrollFrame = mainFrame:FindFirstChildWhichIsA("ScrollingFrame")
	if not scrollFrame then
		warn("ScrollToFrame: ScrollingFrame not found inside Main of", tabName)
		return
	end

	local target = scrollFrame:FindFirstChild(targetFrameName)
	if not target or not target:IsA("GuiObject") then
		warn("ScrollToFrame: Target frame", targetFrameName, "not found in ScrollingFrame")
		return
	end

	local offsetY = target.AbsolutePosition.Y - scrollFrame.AbsolutePosition.Y + scrollFrame.CanvasPosition.Y
	local canvasHeight = scrollFrame.AbsoluteCanvasSize.Y
	local viewHeight = scrollFrame.AbsoluteSize.Y
	local maxScroll = math.max(0, canvasHeight - viewHeight)

	scrollFrame.CanvasPosition = Vector2.new(0, math.clamp(offsetY, 0, maxScroll))
end

function Tabs.ToggleVisible(Tab: string, Visible: boolean?)
	local tab = Tabs.Tabs[Tab]
	if not tab then
		return
	end

	local state = if Visible == nil then not tab.Enabled else Visible
	if state == tab.Enabled then
		return
	end

	local tabFrame = Tabs.GetOnlyFrame(Tab)

	if state then
		for name, other in pairs(Tabs.Tabs) do
			if name ~= Tab and other.Enabled then
				Tabs.ToggleVisible(name, false)
			end
		end

		tab.Enabled = true
		Tabs.ActiveTab = Tab

		playCameraTween(60)

		if tabFrame then
			task.spawn(function()
				Anims.OpenAnimations[Tabs.TabOpenType](tabFrame, Tabs.TabOpenTime, Tabs.FrameSizes[Tab])
			end)
		end
	else
		if Tabs.ActiveTab == Tab then
			Tabs.ActiveTab = nil
		end

		playCameraTween(originalFieldOfView)

		if tabFrame then
			task.spawn(function()
				Anims.CloseAnimations[Tabs.TabCloseType](tabFrame, Tabs.TabCloseTime, Tabs.FrameSizes[Tab])
				tab.Enabled = false
			end)
		else
			tab.Enabled = false
		end
	end
end

function Tabs.CloseTab(Tab: string)
	Tabs.ToggleVisible(Tab, false)
end

function Tabs.CloseActive(optionalTab: string?)
	if Tabs.ActiveTab then
		local tabToClose = Tabs.ActiveTab
		Tabs.CloseTab(tabToClose)
		task.wait(Tabs.TabCloseTime)
	elseif optionalTab and Tabs.Tabs[optionalTab] then
		Tabs.CloseTab(optionalTab)
		task.wait(Tabs.TabCloseTime)
	end
end

local debounce = false

function Tabs.ToggleTab(Tab: string)
	if not Tabs.Tabs[Tab] then
		warn("Tab", Tab, "is not registered")
		return
	end

	if debounce then
		return
	end

	debounce = true
	local state = not Tabs.Tabs[Tab].Enabled
	Tabs.CloseActive()
	Tabs.ToggleVisible(Tab, state)
	debounce = false
end

function Tabs.AddTab(Tab: Instance)
	if not Tab:IsA("ScreenGui") then
		return
	end

	if not Tab:IsDescendantOf(localPlayer) then
		return
	end

	if Tabs.Tabs[Tab.Name] then
		warn("A tab with the same name is already registered:", Tab.Name)
		return
	end

	print("Added tab", Tab.Name)
	Tabs.Tabs[Tab.Name] = Tab

	local fr = Tabs.GetOnlyFrame(Tab.Name)
	if fr then
		Tabs.FrameSizes[Tab.Name] = fr.Size
	end
end

function Tabs.RemoveTab(Tab: ScreenGui)
	if Tabs.Tabs[Tab.Name] then
		Tabs.Tabs[Tab.Name] = nil
		Tabs.FrameSizes[Tab.Name] = nil
	end
end

function Tabs.Init()
	if Tabs.TabAddConn then
		Tabs.TabAddConn:Disconnect()
		Tabs.TabAddConn = nil
	end

	if Tabs.TabRemoveConn then
		Tabs.TabRemoveConn:Disconnect()
		Tabs.TabRemoveConn = nil
	end

	table.clear(Tabs.Tabs)
	table.clear(Tabs.FrameSizes)

	for _, tab in ipairs(CollectionService:GetTagged(Tabs.TabTag)) do
		Tabs.AddTab(tab)
		if tab:IsA("ScreenGui") and tab.Enabled then
			Tabs.ActiveTab = tab.Name
		end
	end

	Tabs.TabAddConn = CollectionService:GetInstanceAddedSignal(Tabs.TabTag):Connect(function(tab: Instance)
		Tabs.AddTab(tab)
	end)

	Tabs.TabRemoveConn = CollectionService:GetInstanceRemovedSignal(Tabs.TabTag):Connect(function(tab: Instance)
		if tab:IsA("ScreenGui") then
			warn("Tab", tab.Name, "was removed")
			Tabs.RemoveTab(tab)
		end
	end)
end

Tabs.Init()

return Tabs