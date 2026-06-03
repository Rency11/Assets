--!strict
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

export type ReceiptInfo = {
	PlayerId: number,
	ProductId: number,
	PurchaseId: string,
	CurrencySpent: number,
	CurrencyType: Enum.CurrencyType,
}

type ProductHandler = (player: Player, receiptInfo: ReceiptInfo) -> ()
type PassHandler = (player: Player) -> ()

local ServerPurchaseController = {}

local productHandlers: { [number]: ProductHandler } = {}
local passHandlers: { [number]: PassHandler } = {}

MarketplaceService.ProcessReceipt = function(receiptInfo: ReceiptInfo): Enum.ProductPurchaseDecision
	local player: Player? = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local handler: ProductHandler? = productHandlers[receiptInfo.ProductId]
	if handler then
		local success, err = pcall(function()
			handler(player :: Player, receiptInfo)
		end)
		if success then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		else
			warn(`[Purchase] Error processing product {receiptInfo.ProductId}: {err}`)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
	end

	return Enum.ProductPurchaseDecision.NotProcessedYet
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(playerInstance: Instance, passId: number, wasPurchased: boolean): ()
	if not wasPurchased then return end

	local player: Player = playerInstance :: Player

	local handler: PassHandler? = passHandlers[passId]
	if handler ~= nil then
		(handler :: PassHandler)(player)
	end
end)

function ServerPurchaseController.RegisterProduct(productId: number, handler: ProductHandler): ()
	productHandlers[productId] = handler
end

function ServerPurchaseController.RegisterPass(passId: number, handler: PassHandler): ()
	passHandlers[passId] = handler
end

return ServerPurchaseController