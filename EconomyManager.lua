--[[
    AURA STRIKERS - ECONOMY MANAGER
    3-Currency System:
    1. Energy (Regenerates over time, used for rolls)
    2. Void Shards (Earned from duplicates, used for crafting)
    3. Luck Boosts (Robux-purchased, temporary multiplier)
]]

local EconomyManager = {}

-- -----------------------------------------------------------
-- CONSTANTS
-- -----------------------------------------------------------

EconomyManager.ENERGY_PER_ROLL = 10
EconomyManager.MAX_ENERGY = 100
EconomyManager.ENERGY_REGEN_RATE = 1 -- Per 60 seconds
EconomyManager.DUPLICATE_SHARD_VALUE = {
	Common = 5,
	Rare = 25,
	Epic = 100,
	Mythic = 500,
	Celestial = 2000,
	Ethereal = 10000
}

-- -----------------------------------------------------------
-- ENERGY MANAGEMENT
-- -----------------------------------------------------------

function EconomyManager:CanAffordRoll(currentEnergy)
	return currentEnergy >= self.ENERGY_PER_ROLL
end

function EconomyManager:DeductEnergy(currentEnergy)
	return currentEnergy - self.ENERGY_PER_ROLL
end

function EconomyManager:RegenerateEnergy(currentEnergy, lastRegenTime)
	local now = os.time()
	local timePassed = now - lastRegenTime
	local energyToAdd = math.floor(timePassed / 60) * self.ENERGY_REGEN_RATE

	local newEnergy = math.min(currentEnergy + energyToAdd, self.MAX_ENERGY)
	return newEnergy, now
end

-- -----------------------------------------------------------
-- VOID SHARDS (From Duplicates)
-- -----------------------------------------------------------

function EconomyManager:CalculateDuplicateReward(auraTier)
	return self.DUPLICATE_SHARD_VALUE[auraTier] or 1
end

function EconomyManager:AddShards(currentShards, amount)
	return currentShards + amount
end

-- -----------------------------------------------------------
-- LUCK BOOST PRODUCTS (Robux)
-- -----------------------------------------------------------

EconomyManager.LuckBoostProducts = {
	{
		ProductID = 1234567890, -- Replace with real Dev Product ID
		Name = "2x Luck (1 Hour)",
		Multiplier = 2.0,
		Duration = 3600, -- seconds
		Price = 99 -- Robux (for display only)
	},
	{
		ProductID = 1234567891,
		Name = "5x Luck (1 Hour)",
		Multiplier = 5.0,
		Duration = 3600,
		Price = 399
	},
	{
		ProductID = 1234567892,
		Name = "10x Luck (24 Hours)",
		Multiplier = 10.0,
		Duration = 86400,
		Price = 1999
	}
}

function EconomyManager:GetLuckBoost(productID)
	for _, product in ipairs(self.LuckBoostProducts) do
		if product.ProductID == productID then
			return product
		end
	end
	return nil
end

function EconomyManager:CalculateActiveLuckBoost(boostData)
	if not boostData then return 1.0 end

	local now = os.time()
	if boostData.ExpiresAt and now < boostData.ExpiresAt then
		return boostData.Multiplier or 1.0
	end

	return 1.0
end

return EconomyManager