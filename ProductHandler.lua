--[[
    AURA STRIKERS - ROLL HANDLER
    Account #2 - Server-Side Core Logic
    
    THIS IS THE HEART OF THE GAME
    
    FLOW:
    1. Client fires RollAura event
    2. Check rate limiting (anti-cheat)
    3. Regenerate energy based on time passed
    4. Check if player can afford roll
    5. Deduct energy
    6. Calculate total luck (ascension + boosts)
    7. Check pity system (100 rolls = guaranteed Epic+)
    8. Perform RNG roll
    9. Check if aura is new or duplicate
    10. Update inventory or add shards
    11. Send result to client
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Load dependencies
local DataManager = require(ServerScriptService.Core.DataManager)
local AntiCheat = require(ServerScriptService.Core.AntiCheat)
local RNGEngine = require(ReplicatedStorage.Modules.RNGEngine)
local EconomyManager = require(ReplicatedStorage.Modules.EconomyManager)
local AuraConfig = require(ReplicatedStorage.Modules.AuraConfig)

-- Remote Events
local RollAura = ReplicatedStorage.RemoteEvents.RollAura
local RollResult = ReplicatedStorage.RemoteEvents.RollResult
local RollError = ReplicatedStorage.RemoteEvents.RollError

-- -----------------------------------------------------------
-- MAIN ROLL LOGIC
-- -----------------------------------------------------------

RollAura.OnServerEvent:Connect(function(player)
	-- STEP 1: Anti-cheat rate limiting
	if not AntiCheat:CheckRollRateLimit(player) then
		return -- Player was kicked for rate limiting
	end

	-- STEP 2: Get player profile
	local profile = DataManager:GetPlayerProfile(player)
	if not profile then
		RollError:FireClient(player, "Data not loaded. Please rejoin.")
		warn(string.format("[Roll] %s tried to roll without loaded profile", player.Name))
		return
	end

	local data = profile.Data

	-- STEP 3: Regenerate energy (time-based)
	local newEnergy, newTime = EconomyManager:RegenerateEnergy(data.Energy, data.LastEnergyRegen)
	data.Energy = newEnergy
	data.LastEnergyRegen = newTime

	-- STEP 4: Check if can afford roll
	if not EconomyManager:CanAffordRoll(data.Energy) then
		RollError:FireClient(player, string.format("Not enough Energy! (%d/10)", data.Energy))
		return
	end

	-- STEP 5: Deduct energy
	data.Energy = EconomyManager:DeductEnergy(data.Energy)

	-- STEP 6: Calculate total luck
	local baseLuck = RNGEngine:CalculateLuck(data.AscensionLevel, 0)
	local boostLuck = EconomyManager:CalculateActiveLuckBoost(data.ActiveLuckBoost)
	local totalLuck = baseLuck * boostLuck

	-- STEP 7: Check pity system
	local aura = RNGEngine:CheckPity(data.RollsSinceEpic)

	-- STEP 8: If no pity, do normal roll
	if not aura then
		aura = RNGEngine:Roll(totalLuck)
	end

	-- STEP 9: Check if duplicate
	local isNew = not data.Inventory[aura.ID]
	local shardsGained = 0

	if isNew then
		-- NEW AURA!
		data.Inventory[aura.ID] = true

		-- Reset pity counter if Epic or higher
		if aura.Tier == "Epic" or aura.Tier == "Mythic" or 
			aura.Tier == "Celestial" or aura.Tier == "Ethereal" then
			data.RollsSinceEpic = 0
		end
	else
		-- DUPLICATE!
		shardsGained = EconomyManager:CalculateDuplicateReward(aura.Tier)
		data.VoidShards = data.VoidShards + shardsGained

		-- Only increment pity if NOT Epic+
		if aura.Tier ~= "Epic" and aura.Tier ~= "Mythic" and 
			aura.Tier ~= "Celestial" and aura.Tier ~= "Ethereal" then
			data.RollsSinceEpic = data.RollsSinceEpic + 1
		else
			-- Even duplicates of Epic+ reset pity
			data.RollsSinceEpic = 0
		end
	end

	-- STEP 10: Increment total rolls
	data.TotalRolls = data.TotalRolls + 1

	-- STEP 11: Send result to client
	RollResult:FireClient(player, {
		Aura = aura,
		IsNew = isNew,
		ShardsGained = shardsGained,
		NewEnergy = data.Energy,
		NewShards = data.VoidShards,
		TotalRolls = data.TotalRolls,
		RollsSinceEpic = data.RollsSinceEpic
	})

	-- Logging
	local statusIcon = isNew and "? NEW" or "?? DUP"
	local rarityIcon = ""
	if aura.Tier == "Mythic" or aura.Tier == "Celestial" or aura.Tier == "Ethereal" then
		rarityIcon = "?? "
	end

	print(string.format("[Roll] %s%s rolled %s (%s, 1/%s) - %s%s", 
		rarityIcon,
		player.Name, 
		aura.Name, 
		aura.Tier,
		tostring(aura.Rarity),
		statusIcon,
		isNew and "" or string.format(" (+%d shards)", shardsGained)
		))

	-- Server announcement for ultra-rare drops
	if (aura.Tier == "Mythic" or aura.Tier == "Celestial" or aura.Tier == "Ethereal") and isNew then
		-- TODO: Account #3 will implement server-wide announcements
		print(string.format("?? SERVER ANNOUNCEMENT: %s obtained %s! (1 in %s)", 
			player.Name, aura.Name, tostring(aura.Rarity)))
	end
end)

-- -----------------------------------------------------------
-- ERROR HANDLING WRAPPER
-- -----------------------------------------------------------

local function safeRollHandler(player)
	local success, errorMessage = pcall(function()
		-- Roll logic here (already in OnServerEvent)
	end)

	if not success then
		warn(string.format("[Roll] Error for %s: %s", player.Name, tostring(errorMessage)))
		RollError:FireClient(player, "An error occurred. Please try again.")
	end
end

print("[RollHandler] ? Roll system initialized")