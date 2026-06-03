--!strict
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local DATA_STORE_NAME = "PlayerData_v1"
local dataStore = DataStoreService:GetDataStore(DATA_STORE_NAME)
local DEFAULT_DATA = {
	Data = {
		coins = 0,
		level = 1,
		xp = 0,
		vip = false,
	}
}

local SYNC_TO_VALUES = {
	coins = true,  
	level = true,   
	xp = true,  
	vip = true,
}

local cache: { [number]: { [string]: any } } = {}

local DataManager = {}

local function saveData(userId: number, data: { [string]: any })
	local saveTable = { Data = data }
	local attempts = 3
	for i = 1, attempts do
		local success, err = pcall(function()
			return dataStore:SetAsync(tostring(userId), saveTable)
		end)
		if success then
			return true
		end
		warn(`[DataManager] Save failed for {userId}, attempt {i}: {err}`)
		task.wait(1)
	end
	return false
end

local function syncValue(player: Player, key: string, value: any)
	if not SYNC_TO_VALUES[key] then
		return 
	end

	local folder = player:FindFirstChild("PlayerData")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "PlayerData"
		folder.Parent = player
	end
	folder = folder :: Folder

	local existing = folder:FindFirstChild(key)
	if existing then
		if existing:IsA("IntValue") and type(value) == "number" then
			existing.Value = value
			return
		elseif existing:IsA("StringValue") and type(value) == "string" then
			existing.Value = value
			return
		elseif existing:IsA("BoolValue") and type(value) == "boolean" then
			existing.Value = value
			return
		else
			existing:Destroy()
		end
	end

	local newValue: Instance
	if type(value) == "number" then
		newValue = Instance.new("IntValue")
		newValue.Value = value
	elseif type(value) == "string" then
		newValue = Instance.new("StringValue")
		newValue.Value = value
	elseif type(value) == "boolean" then
		newValue = Instance.new("BoolValue")
		newValue.Value = value
	else
		warn(`[DataManager] Unsupported type for key '{key}': {type(value)}`)
		return
	end
	newValue.Name = key
	newValue.Parent = folder
end

local function onPlayerAdded(player: Player)
	local userId = player.UserId
	if userId <= 0 then return end

	local data: { [string]: any }
	local success, stored = pcall(function()
		return dataStore:GetAsync(tostring(userId))
	end)
	if success and stored then
		data = stored.Data or table.clone(DEFAULT_DATA.Data)
	else
		warn(`[DataManager] Failed to load data for {player.Name}, using defaults.`)
		data = table.clone(DEFAULT_DATA.Data)
	end

	for key, defaultValue in pairs(DEFAULT_DATA.Data) do
		if data[key] == nil then
			data[key] = defaultValue
		end
	end

	cache[userId] = data

	for key, value in pairs(data) do
		syncValue(player, key, value)
	end
end

local function onPlayerRemoving(player: Player)
	local userId = player.UserId
	if userId <= 0 then return end

	local data = cache[userId]
	if data then
		saveData(userId, data)
		cache[userId] = nil
	end
end

function DataManager:Get(player: Player, key: string)
	local data = cache[player.UserId]
	return data and data[key]
end

function DataManager:Set(player: Player, key: string, value: any): boolean
	local userId = player.UserId
	local data = cache[userId]
	if not data then return false end

	data[key] = value
	syncValue(player, key, value)

	task.spawn(saveData, userId, data)
	return true
end

function DataManager:Increment(player: Player, key: string, amount: number): boolean
	local current = self:Get(player, key)
	if type(current) ~= "number" then return false end
	return self:Set(player, key, current + amount) 
end

function DataManager.Init()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)

	for _, player in ipairs(Players:GetPlayers()) do
		if not cache[player.UserId] then
			task.spawn(onPlayerAdded, player)
		end
	end
end
return DataManager