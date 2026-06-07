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
        questLog = {},
    }
}

local SYNC_TO_VALUES = {
    coins = true,  
    level = true,   
    xp = true,  
    vip = true,
}

local cache: { [number]: { [string]: any } } = {}
local saving: { [number]: boolean } = {}

local DataManager = {}

local function saveData(userId: number, data: { [string]: any })
    local saveTable = { Data = data }
    local attempts = 3
    for i = 1, attempts do
        local success, err = pcall(function()
			return dataStore:SetAsync(tostring(userId), saveTable)
		end)
		print("Saved data for", userId, "attempt", i)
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
	local playerFolder = Instance.new("Folder")
	playerFolder.Name = "PlayerData"
	playerFolder.Parent = player
	warn("TUT!!1!")
    for key, value in pairs(data) do
        syncValue(player, key, value)
    end
    local dataLoaded = Instance.new("BoolValue")
    dataLoaded.Name = "DataLoaded"
    dataLoaded.Value = true
	dataLoaded.Parent = playerFolder
end

local function onPlayerRemoving(player: Player)
	local userId = player.UserId
	if userId <= 0 then return end

	local data = cache[userId]
	if data then
		saving[userId] = true
		saveData(userId, data)
		cache[userId] = nil
		saving[userId] = nil
	end
end
function DataManager:Get(player: Player, key: string)
    warn(player)
    local data = cache[player.UserId]
	warn(data)
    return data and data[key]
end

function DataManager:Set(player: Player, key: string, value: any): boolean
    local userId = player.UserId
    local data = cache[userId]
    if not data then return false end

    data[key] = value
    syncValue(player, key, value)

    return true
end

function DataManager:Increment(player: Player, key: string, amount: number): boolean
    local current = self:Get(player, key)
    if type(current) ~= "number" then return false end
    return self:Set(player, key, current + amount) 
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

function DataManager.Init()
    for _, player in ipairs(Players:GetPlayers()) do
        if not cache[player.UserId] then
            task.spawn(onPlayerAdded, player)
        end
    end
end

game:BindToClose(function()
	for userId, data in pairs(cache) do
		if not saving[userId] then
			saving[userId] = true
			task.spawn(function()
				saveData(userId, data)
				saving[userId] = nil
			end)
		end
	end
	while next(saving) ~= nil do
		task.wait()
	end
end)
return DataManager