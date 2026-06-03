--!strict
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local ClientPurchaseController = {}

local player: Player = Players.LocalPlayer::Player

local function initButton(button: GuiButton): ()
	local purchaseType = button:GetAttribute("PurchaseType")
	local purchaseId = button:GetAttribute("PurchaseId")

	if typeof(purchaseType) ~= "string" then
		warn(`[Purchase] GuiButton {button:GetFullName()} missing valid "PurchaseType" string`)
		return
	end
	if typeof(purchaseId) ~= "number" then
		warn(`[Purchase] GuiButton {button:GetFullName()} missing valid "PurchaseId" number`)
		return
	end
	
	button.Activated:Connect(function()
		if purchaseType == "Pass" then
			MarketplaceService:PromptGamePassPurchase(player, purchaseId)
		elseif purchaseType == "Product" then
			MarketplaceService:PromptProductPurchase(player, purchaseId)
		else
			warn(`[Purchase] Unknown PurchaseType: {purchaseType}`)
		end
	end)
end

for _, instance: Instance in ipairs(CollectionService:GetTagged("PurchaseButton")) do
	if instance:IsA("GuiButton") then
		initButton(instance)
	end
end

CollectionService:GetInstanceAddedSignal("PurchaseButton"):Connect(function(instance: Instance)
	if instance:IsA("GuiButton") then
		initButton(instance)
	end
end)

return ClientPurchaseController