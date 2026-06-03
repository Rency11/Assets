--!strict
local TweenService = game:GetService("TweenService")

local module = {}

type AnimationFn = (Window: GuiObject, Time: number, Size: UDim2, WindowPos: UDim2?) -> ()

module.OpenAnimations = {
	Pop = function(Window: GuiObject, Time: number, size: UDim2, _discard: UDim2?)
		local StartSize = UDim2.new(0, 0, 0, 0)
		local EndSize = size

		Window.Size = StartSize

		local Tween1 = TweenService:Create(
			Window,
			TweenInfo.new(Time, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Size = EndSize }
		)

		Tween1:Play()
		Tween1.Completed:Wait()
	end,

	Slide = function(Window: GuiObject, Time: number, _size: UDim2, WindowStartPos: UDim2?)
		local StartPos = WindowStartPos
		if StartPos == nil then
			StartPos = UDim2.new(-1, 0, 0.5, 0)
		end

		local EndPos = Window.Position
		Window.Position = StartPos::UDim2

		local Tween1 = TweenService:Create(
			Window,
			TweenInfo.new(Time * 1.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Position = EndPos }
		)

		Tween1:Play()
		Tween1.Completed:Wait()
	end,

	SpinPop = function(Window: GuiObject, Time: number, size: UDim2, _discard: UDim2?)
		local StartRot = Window.Rotation - 180
		local EndRot = Window.Rotation
		local StartSize = UDim2.new(0, 0, 0, 0)
		local EndSize = size

		Window.Size = StartSize
		Window.Rotation = StartRot

		local Tween1 = TweenService:Create(
			Window,
			TweenInfo.new(Time * 2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Size = EndSize, Rotation = EndRot }
		)

		Tween1:Play()
		Tween1.Completed:Wait()
	end,
} :: {[string]: AnimationFn}

module.CloseAnimations = {
	Pop = function(Window: GuiObject, Time: number, size: UDim2, _discard: UDim2?)
		local StartSize = size
		local EndSize = UDim2.new(0, 0, 0, 0)

		local Tween1 = TweenService:Create(
			Window,
			TweenInfo.new(Time, Enum.EasingStyle.Back, Enum.EasingDirection.In),
			{ Size = EndSize }
		)

		Tween1:Play()
		Tween1.Completed:Wait()
		Window.Size = StartSize
	end,

	Slide = function(Window: GuiObject, Time: number, _size: UDim2, WindowFinishPos: UDim2?)
		local StartPos = Window.Position
		local EndPos = WindowFinishPos
		if EndPos == nil then
			EndPos = UDim2.new(1, 0, 0.5, 0)
		end

		local Tween1 = TweenService:Create(
			Window,
			TweenInfo.new(Time, Enum.EasingStyle.Back, Enum.EasingDirection.In),
			{ Position = EndPos }
		)

		Tween1:Play()
		Tween1.Completed:Wait()
		Window.Position = StartPos
	end,
	
	SpinPop = function(Window: GuiObject, Time: number, size: UDim2, _discard: UDim2?)
		local StartRot = Window.Rotation
		local StartSize = size
		local EndSize = UDim2.new(0, 0, 0, 0)

		local Tween1 = TweenService:Create(
			Window,
			TweenInfo.new(Time * 2, Enum.EasingStyle.Back, Enum.EasingDirection.In),
			{ Size = EndSize, Rotation = StartRot + 180 }
		)

		Tween1:Play()
		Tween1.Completed:Wait()
		Window.Size = StartSize
		Window.Rotation = StartRot
	end,
} :: {[string]: AnimationFn}

return module