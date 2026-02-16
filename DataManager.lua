--[[
    AURA STRIKERS - DATA MANAGER
    Account #2 - Server-Side Core
    
    CRITICAL: This handles ALL player data persistence using ProfileService
    
    DATA STRUCTURE:
    - Inventory: {[auraID] = true} for owned auras
    - EquippedAura: Currently active aura ID
    - Energy: 0-100, regenerates 1 per minute
    - VoidShards: Currency from duplicates
    - AscensionLevel: Rebirth count (0-5)
    - TotalRolls: Lifetime statistics
    - RollsSinceEpic: Pity system counter
    - ActiveLuckBoost: Temporary Robux multiplier
]]

-- DataManager ModuleScript
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create event for when data loads
local DataLoadedEvent = Instance.new("RemoteEvent")
DataLoadedEvent.Name = "PlayerDataLoaded"
DataLoadedEvent.Parent = ReplicatedStorage

local ProfileService = require(script.Parent.Parent.ProfileService)
local Players = game:GetService("Players")

local DataManager = {}

-- -----------------------------------------------------------
-- PLAYER DATA TEMPLATE (CRITICAL - DO NOT MODIFY)
-- -----------------------------------------------------------

local PlayerDataTemplate = {
	Inventory = {}, -- [AuraID] = true (e.g., [1]=true, [5]=true, [38]=true)
	EquippedAura = nil, -- Number (Aura ID) or nil
	Energy = 100, -- Current energy (0-100)
	LastEnergyRegen = 0, -- Unix timestamp (os.time())
	VoidShards = 0, -- Currency from duplicates
	AscensionLevel = 0, -- Rebirth count (0-5)
	TotalRolls = 0, -- Lifetime roll count
	RollsSinceEpic = 0, -- For pity system (resets on Epic+ drop)
	ActiveLuckBoost = {
		Multiplier = 1.0, -- 1.0, 2.0, 5.0, or 10.0
		ExpiresAt = nil -- Unix timestamp or nil
	}
}

-- -----------------------------------------------------------
-- PROFILE STORE CONFIGURATION
-- -----------------------------------------------------------

local ProfileStore = ProfileService.GetProfileStore(
	"PlayerData_v1", -- Store name (increment version if you change template!)
	PlayerDataTemplate
)

local Profiles = {} -- [player] = profile

-- -----------------------------------------------------------
-- PUBLIC API
-- -----------------------------------------------------------

function DataManager:GetPlayerProfile(player)
	return Profiles[player]
end

function DataManager:GetPlayerData(player)
	local profile = Profiles[player]
	if profile then
		return profile.Data
	end
	return nil
end

-- -----------------------------------------------------------
-- LOAD DATA ON JOIN
-- -----------------------------------------------------------

Players.PlayerAdded:Connect(function(player)
	local profileKey = "Player_" .. player.UserId
	local profile = ProfileStore:LoadProfileAsync(profileKey)

	if profile then
		-- GDPR compliance
		profile:AddUserId(player.UserId)

		-- Fill in missing keys from template
		profile:Reconcile()

		-- Handle profile release (session locked by another server)
		profile:ListenToRelease(function()
			Profiles[player] = nil
			player:Kick("Data session released. Please rejoin.")
		end)

		-- Verify player is still in game
		if player:IsDescendantOf(Players) then
			Profiles[player] = profile
			print(string.format("[DataManager] ? Loaded data for %s (Auras: %d, Shards: %d)", 
				player.Name, 
				DataManager:CountInventory(player),
				profile.Data.VoidShards
				))

			-- Initialize LastEnergyRegen if zero
			if profile.Data.LastEnergyRegen == 0 then
				profile.Data.LastEnergyRegen = os.time()
			end
			
			DataLoadedEvent:FireClient(player)
			
		else
			-- Player left before profile loaded
			profile:Release()
		end
	else
		-- Profile locked by another server (session stealing prevention)
		player:Kick("Your data is currently locked by another server. Please wait 30 seconds and rejoin.")
		warn(string.format("[DataManager] ? Failed to load profile for %s (Session locked)", player.Name))
	end
end)

-- -----------------------------------------------------------
-- SAVE DATA ON LEAVE
-- -----------------------------------------------------------

Players.PlayerRemoving:Connect(function(player)
	local profile = Profiles[player]
	if profile then
		profile:Release()
		Profiles[player] = nil
		print(string.format("[DataManager] ? Saved data for %s", player.Name))
	end
end)

-- -----------------------------------------------------------
-- AUTO-SAVE SYSTEM (Every 5 minutes)
-- -----------------------------------------------------------

task.spawn(function()
	while true do
		task.wait(300) -- 5 minutes

		local playerCount = 0
		for player, profile in pairs(Profiles) do
			if profile then
				-- ProfileService auto-saves, but we log for monitoring
				playerCount = playerCount + 1
			end
		end

		if playerCount > 0 then
			print(string.format("[DataManager] ? Auto-save checkpoint (%d players)", playerCount))
		end
	end
end)

-- -----------------------------------------------------------
-- UTILITY FUNCTIONS
-- -----------------------------------------------------------

function DataManager:CountInventory(player)
	local profile = Profiles[player]
	if not profile then return 0 end

	local count = 0
	for auraID, owned in pairs(profile.Data.Inventory) do
		if owned then
			count = count + 1
		end
	end
	return count
end

function DataManager:HasAura(player, auraID)
	local profile = Profiles[player]
	if not profile then return false end

	return profile.Data.Inventory[auraID] == true
end

function DataManager:AddAura(player, auraID)
	local profile = Profiles[player]
	if not profile then return false end

	profile.Data.Inventory[auraID] = true
	return true
end

-- -----------------------------------------------------------
-- GRACEFUL SHUTDOWN (BindToClose)
-- -----------------------------------------------------------

game:BindToClose(function()
	print("[DataManager] Server shutting down, saving all profiles...")

	for player, profile in pairs(Profiles) do
		if profile then
			profile:Release()
			print(string.format("[DataManager] ? Emergency save for %s", player.Name))
		end
	end

	-- Wait for ProfileService to finish writing
	task.wait(2)
	print("[DataManager] ? All profiles saved, shutdown complete")
end)

return DataManager