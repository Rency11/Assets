--!strict
local module = {}

type ToggleState = "On" | "Off"
type PropertyTable = {[string]: any}

type ToggleTypeData = {
	On: PropertyTable,
	Off: PropertyTable,
}

type ToggleTypes = {
	[string]: ToggleTypeData,
}

module.Types = {
	Default = {
		On = {
			BackgroundColor3 = Color3.fromRGB(58, 230, 55),
			ch_TextLabel = {
				Text = "On",
			},
		},
		Off = {
			BackgroundColor3 = Color3.fromRGB(230, 60, 44),
			ch_TextLabel = {
				Text = "Off",
			},
		},
	},
} :: ToggleTypes

function module.Apply(Obj: Instance?, Prop: string?, Value: any)
	if Obj == nil then
		warn("ToggleButton.Apply: object is nil")
		return
	end

	if Prop ~= nil and string.sub(Prop, 1, 3) == "ch_" then
		local childName = string.sub(Prop, 4)
		local child = Obj:FindFirstChild(childName) or Obj:FindFirstChildOfClass(childName)

		if child then
			module.Apply(child, nil, Value)
		else
			warn("Couldn't find child:", childName, "in", Obj.Name, "(", Obj.ClassName, ")")
		end

		return
	end

	if typeof(Value) == "table" then
		local valueTable = Value :: PropertyTable

		for property, val in pairs(valueTable) do
			module.Apply(Obj, property, val)
		end

		return
	end

	if Prop == nil then
		warn("ToggleButton.Apply: property is nil for", Obj.Name)
		return
	end

	local ok, err = pcall(function()
		local objAny = Obj :: any
		objAny[Prop] = Value
	end)

	if not ok then
		warn(("Couldn't set property: %s in %s (%s) | %s"):format(
			Prop,
			Obj.Name,
			Obj.ClassName,
			tostring(err)
			))
	end
end

function module.Toggle(Button: Instance)
	local currentStateRaw = Button:GetAttribute("ToggleState")
	local currentState: ToggleState = if currentStateRaw == "On" then "On" else "Off"
	local nextState: ToggleState = if currentState == "Off" then "On" else "Off"

	local toggleType = (Button:GetAttribute("ToggleType") :: string?) or "Default"
	local typeData: ToggleTypeData? = module.Types[toggleType]

	if typeData then
		local stateData = if nextState == "On" then typeData.On else typeData.Off
		module.Apply(Button, nil, stateData)
	end

	Button:SetAttribute("ToggleState", nextState)
end

return module