for _, module in script:GetDescendants() do
	if not module:IsA("ModuleScript") then continue end
	local Required
	task.spawn(function()
		local suc, err = pcall(function()
			Required = require(module)
		end)
		if not suc then warn(err, module.Name) end
	end)
end