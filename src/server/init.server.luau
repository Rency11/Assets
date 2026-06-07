for _, module in script:GetDescendants() do
	if not module:IsA("ModuleScript") then continue end
	local suc, err = pcall(function()
		local Required = require(module)
		if Required.Init then
			Required.Init()
		end
	end)
	if not suc then warn(err, module.Name) end
end