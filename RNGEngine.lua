--[[
    AURA STRIKERS - RNG ENGINE
    Weighted randomness with Luck multipliers
]]

local RNGEngine = {}
local AuraConfig = require(script.Parent.AuraConfig)

-- -----------------------------------------------------------
-- CORE ROLL FUNCTION
-- -----------------------------------------------------------

function RNGEngine:Roll(luckMultiplier)
	luckMultiplier = luckMultiplier or 1.0

	-- Build weighted table
	local weightedPool = {}
	for _, aura in ipairs(AuraConfig.Auras) do
		local adjustedWeight = (1 / aura.Rarity) * luckMultiplier
		table.insert(weightedPool, {
			Aura = aura,
			Weight = adjustedWeight
		})
	end

	-- Calculate total weight
	local totalWeight = 0
	for _, entry in ipairs(weightedPool) do
		totalWeight = totalWeight + entry.Weight
	end

	-- Random selection
	local randomValue = math.random() * totalWeight
	local cumulative = 0

	for _, entry in ipairs(weightedPool) do
		cumulative = cumulative + entry.Weight
		if randomValue <= cumulative then
			return entry.Aura
		end
	end

	-- Fallback (should never happen)
	return AuraConfig.Auras[1]
end

-- -----------------------------------------------------------
-- LUCK CALCULATION (Based on Ascensions)
-- -----------------------------------------------------------

function RNGEngine:CalculateLuck(ascensionCount, temporaryBoosts)
	temporaryBoosts = temporaryBoosts or 0
	local baseLuck = 1.0
	local ascensionMultiplier = math.pow(2, ascensionCount) -- 2x per ascension
	local totalLuck = baseLuck * ascensionMultiplier * (1 + temporaryBoosts)
	return totalLuck
end

-- -----------------------------------------------------------
-- PITY SYSTEM (Every 100 rolls guarantees Epic+)
-- -----------------------------------------------------------

function RNGEngine:CheckPity(rollsSinceEpic)
	if rollsSinceEpic >= 100 then
		-- Force an Epic or higher
		local epicTiers = {}
		for _, aura in ipairs(AuraConfig.Auras) do
			if aura.Tier == "Epic" or aura.Tier == "Mythic" or 
				aura.Tier == "Celestial" or aura.Tier == "Ethereal" then
				table.insert(epicTiers, aura)
			end
		end
		return epicTiers[math.random(1, #epicTiers)]
	end
	return nil
end

return RNGEngine