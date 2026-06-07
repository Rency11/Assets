local CollectionService = game:GetService("CollectionService")

local Find = {}

function Find.ByTag(tag: string, parent: Instance?): Instance?
	if not parent then parent = game end

	for _, item in ipairs(CollectionService:GetTagged(tag)) do
		if item:IsDescendantOf(parent) then
			return item
		end
	end
	warn(`Element with tag {tag} is not found, return nil`)
	return nil
end

return Find
