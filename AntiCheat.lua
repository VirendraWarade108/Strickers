--[[
    AURA STRIKERS - ANTI-CHEAT SYSTEM
    Account #2 - Server Security
    
    PROTECTIONS:
    1. Rate Limiting: 10 rolls per minute per player
    2. Invalid Input Validation: Check all remote parameters
    3. Ownership Verification: Ensure players own auras before equipping
    
    FUTURE (Account #4-5):
    - Speed hack detection
    - Teleport detection
    - Impossible roll detection (client-side manipulation)
]]

local Players = game:GetService("Players")

local AntiCheat = {}

-- -----------------------------------------------------------
-- RATE LIMITING STORAGE
-- -----------------------------------------------------------

local RollAttempts = {} -- [player] = {count, resetTime}
local EquipAttempts = {} -- [player] = {count, resetTime}

-- -----------------------------------------------------------
-- CONSTANTS
-- -----------------------------------------------------------

local MAX_ROLLS_PER_MINUTE = 10
local MAX_EQUIPS_PER_MINUTE = 20
local RATE_LIMIT_WINDOW = 60 -- seconds

-- -----------------------------------------------------------
-- ROLL RATE LIMITING
-- -----------------------------------------------------------

function AntiCheat:CheckRollRateLimit(player)
	local now = os.time()
	local data = RollAttempts[player]

	if not data then
		-- First roll attempt
		RollAttempts[player] = {count = 1, resetTime = now + RATE_LIMIT_WINDOW}
		return true
	end

	-- Reset counter if window expired
	if now >= data.resetTime then
		data.count = 1
		data.resetTime = now + RATE_LIMIT_WINDOW
		return true
	end

	-- Check if over limit
	if data.count >= MAX_ROLLS_PER_MINUTE then
		warn(string.format("[AntiCheat] ?? %s exceeded roll rate limit (%d/%d)", 
			player.Name, data.count, MAX_ROLLS_PER_MINUTE))

		player:Kick("Rate limit exceeded: You're clicking too fast! (10 rolls/minute max)")
		return false
	end

	-- Increment counter
	data.count = data.count + 1
	return true
end

-- -----------------------------------------------------------
-- EQUIP RATE LIMITING
-- -----------------------------------------------------------

function AntiCheat:CheckEquipRateLimit(player)
	local now = os.time()
	local data = EquipAttempts[player]

	if not data then
		EquipAttempts[player] = {count = 1, resetTime = now + RATE_LIMIT_WINDOW}
		return true
	end

	if now >= data.resetTime then
		data.count = 1
		data.resetTime = now + RATE_LIMIT_WINDOW
		return true
	end

	if data.count >= MAX_EQUIPS_PER_MINUTE then
		warn(string.format("[AntiCheat] ?? %s exceeded equip rate limit", player.Name))
		player:Kick("Rate limit exceeded: Stop spamming equip!")
		return false
	end

	data.count = data.count + 1
	return true
end

-- -----------------------------------------------------------
-- INPUT VALIDATION
-- -----------------------------------------------------------

function AntiCheat:ValidateAuraID(auraID)
	-- Must be a number between 1-50
	if type(auraID) ~= "number" then
		return false, "Invalid aura ID type"
	end

	if auraID < 1 or auraID > 50 then
		return false, "Aura ID out of range"
	end

	if auraID ~= math.floor(auraID) then
		return false, "Aura ID must be an integer"
	end

	return true
end

function AntiCheat:ValidateProductID(productID)
	if type(productID) ~= "number" then
		return false, "Invalid product ID type"
	end

	return true
end

-- -----------------------------------------------------------
-- SUSPICIOUS ACTIVITY LOGGING
-- -----------------------------------------------------------

function AntiCheat:LogSuspiciousActivity(player, reason, details)
	warn(string.format("[AntiCheat] ?? SUSPICIOUS: %s | Reason: %s | Details: %s", 
		player.Name, 
		reason, 
		tostring(details)
		))

	-- Future: Send to analytics/logging service
	-- Future: Implement temporary bans for repeat offenders
end

-- -----------------------------------------------------------
-- CLEANUP ON PLAYER LEAVE
-- -----------------------------------------------------------

Players.PlayerRemoving:Connect(function(player)
	RollAttempts[player] = nil
	EquipAttempts[player] = nil
end)

-- -----------------------------------------------------------
-- ADMIN COMMANDS (Future)
-- -----------------------------------------------------------

function AntiCheat:ResetRateLimit(player)
	RollAttempts[player] = nil
	EquipAttempts[player] = nil
	print(string.format("[AntiCheat] Reset rate limits for %s", player.Name))
end

function AntiCheat:GetPlayerStats(player)
	return {
		RollAttempts = RollAttempts[player],
		EquipAttempts = EquipAttempts[player]
	}
end

return AntiCheat