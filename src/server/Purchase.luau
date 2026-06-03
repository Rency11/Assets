--!strict
local ServerScriptService = game:GetService("ServerScriptService")

local ServerPurchaseController = require(ServerScriptService.Main.ServerPurchaseController)
type ReceiptInfo = ServerPurchaseController.ReceiptInfo

local DataManager = require(ServerScriptService.Main.DataManager)

ServerPurchaseController.RegisterProduct(3598017194, function(player: Player, receiptInfo: ReceiptInfo)
	DataManager:Increment(player, "coins", 12)
	print(`12 coins were given to the player {player.Name}`)
end)

ServerPurchaseController.RegisterPass(1852928894, function(player: Player)
	if DataManager:Get(player, "vip") then return end
	DataManager:Set(player, "vip", true)
	print(`VIP is activated for {player.Name}`)
end)

local Purchase = {}
return Purchase