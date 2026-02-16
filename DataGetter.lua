--[[
    AURA STRIKERS - DATA GETTER
    Account #2 - Client Data Requests
    
    PURPOSE:
    Allows client to request their current data (inventory, energy, shards, etc.)
    Used by UI to display stats and inventory grid
    
    SECURITY:
    - Only sends data for the requesting player
    - Sanitizes data (removes sensitive fields)
    - Smart rate limiting (allows initial UI load, prevents spam)
    
    VERSION 2.1: Smart rate limiting for multi-script initialization
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Load dependencies
local DataManager = require(ServerScriptService.Core.DataManager)
local EconomyManager = require(ReplicatedStorage.Modules.EconomyManager)

-- RemoteFunction
local GetPlayerData = ReplicatedStorage.RemoteFunctions.GetPlayerData

-- Rate limiting storage
local PlayerRequestData = {} -- [userId] = {FirstRequest, RequestCount, LastRequest}

-- -----------------------------------------------------------
-- MAIN DATA REQUEST HANDLER
-- -----------------------------------------------------------

GetPlayerData.OnServerInvoke = function(player)
	local userId = player.UserId
	local now = tick() -- Use tick() for millisecond precision

	-- Initialize request tracking for new players
	if not PlayerRequestData[userId] then
		PlayerRequestData[userId] = {
			FirstRequest = now,
			RequestCount = 0,
			LastRequest = 0
		}
	end

	local requestData = PlayerRequestData[userId]
	local timeSinceFirst = now - requestData.FirstRequest

	-- ? SMART RATE LIMITING LOGIC:
	-- Phase 1: Initial UI Load (first 3 seconds)
	-- Allow up to 5 rapid requests for UI initialization
	if timeSinceFirst < 3 then
		requestData.RequestCount = requestData.RequestCount + 1

		if requestData.RequestCount > 5 then
			warn(string.format("[DataGetter] %s requesting data too frequently during initialization (Request #%d)", 
				player.Name, 
				requestData.RequestCount))
			return nil
		end

		-- Allow these initial requests without strict cooldown
		requestData.LastRequest = now

		-- Phase 2: Normal Operation (after 3 seconds)
		-- Enforce 0.5 second cooldown between requests
	else
		local timeSinceLastRequest = now - requestData.LastRequest

		if timeSinceLastRequest < 0.5 then
			warn(string.format("[DataGetter] %s requesting data too frequently (%.2fs since last request)", 
				player.Name, 
				timeSinceLastRequest))
			return nil
		end

		requestData.RequestCount = requestData.RequestCount + 1
		requestData.LastRequest = now
	end

	-- Get profile (with optional wait for slow loads)
	local profile = DataManager:GetPlayerProfile(player)

	-- ? Brief retry if profile not ready (shouldn't happen with events, but safe)
	if not profile then
		local attempts = 0
		while not profile and attempts < 10 do
			attempts = attempts + 1
			task.wait(0.1)
			profile = DataManager:GetPlayerProfile(player)
		end
	end

	-- Final check
	if not profile then
		warn(string.format("[DataGetter] %s has no loaded profile after retry", player.Name))
		-- Return safe defaults instead of nil
		return {
			Inventory = {},
			EquippedAura = nil,
			Energy = 100,
			VoidShards = 0,
			AscensionLevel = 0,
			TotalRolls = 0,
			RollsSinceEpic = 0,
			ActiveBoost = nil
		}
	end

	local data = profile.Data

	-- Regenerate energy before sending (ensure client has up-to-date value)
	local newEnergy, newTime = EconomyManager:RegenerateEnergy(data.Energy, data.LastEnergyRegen)
	data.Energy = newEnergy
	data.LastEnergyRegen = newTime

	-- Build sanitized data copy
	local sanitizedData = {
		-- Inventory (dictionary of owned aura IDs)
		Inventory = {},

		-- Currently equipped aura
		EquippedAura = data.EquippedAura,

		-- Resources
		Energy = data.Energy,
		VoidShards = data.VoidShards,

		-- Progression
		AscensionLevel = data.AscensionLevel,
		TotalRolls = data.TotalRolls,
		RollsSinceEpic = data.RollsSinceEpic,

		-- Active boost info
		ActiveBoost = nil
	}

	-- Copy inventory (don't send raw profile!)
	for auraID, owned in pairs(data.Inventory) do
		sanitizedData.Inventory[auraID] = owned
	end

	-- Calculate active boost time remaining
	local nowTime = os.time()
	if data.ActiveLuckBoost.ExpiresAt and nowTime < data.ActiveLuckBoost.ExpiresAt then
		sanitizedData.ActiveBoost = {
			Multiplier = data.ActiveLuckBoost.Multiplier,
			ExpiresAt = data.ActiveLuckBoost.ExpiresAt,
			TimeRemaining = data.ActiveLuckBoost.ExpiresAt - nowTime
		}
	end

	-- ? LOG SUCCESS (only during initial load to avoid spam)
	if requestData.RequestCount <= 5 then
		print(string.format("[DataGetter] ? Served data to %s (Request #%d, Auras: %d, Energy: %d)", 
			player.Name,
			requestData.RequestCount,
			DataManager:CountInventory(player), 
			sanitizedData.Energy
			))
	end

	return sanitizedData
end

-- -----------------------------------------------------------
-- CLEANUP ON PLAYER LEAVE
-- -----------------------------------------------------------

game.Players.PlayerRemoving:Connect(function(player)
	PlayerRequestData[player.UserId] = nil
end)

-- -----------------------------------------------------------
-- UTILITY: BROADCAST DATA UPDATE (Optional)
-- -----------------------------------------------------------

local DataUpdated = ReplicatedStorage.RemoteEvents:FindFirstChild("DataUpdated")

local function broadcastDataUpdate(player, field, value)
	if not DataUpdated then return end
	-- Send incremental update instead of full data
	DataUpdated:FireClient(player, {
		Field = field,
		Value = value
	})
end

-- Expose utility function (other scripts can require this and use it)
local DataGetter = {}
DataGetter.BroadcastUpdate = broadcastDataUpdate

-- Example usage (from other scripts):
-- local DataGetter = require(ServerScriptService.Systems.DataGetter)
-- DataGetter.BroadcastUpdate(player, "VoidShards", newShardCount)

print("[DataGetter] ? Data request system initialized")

return DataGetter -- ? Now exportable as module if needed