--[[
    AURA STRIKERS - ASCENSION SYSTEM
    "Rebirth" mechanic that resets inventory for permanent 2x Luck
]]

local AscensionSystem = {}

-- -----------------------------------------------------------
-- ASCENSION REQUIREMENTS
-- -----------------------------------------------------------

AscensionSystem.REQUIREMENTS = {
	{
		Level = 1,
		RequiredAuras = 10, -- Must own 10 unique auras
		MinimumTier = "Common",
		LuckBonus = 2.0 -- 2x total luck
	},
	{
		Level = 2,
		RequiredAuras = 25,
		MinimumTier = "Rare",
		LuckBonus = 4.0 -- Cumulative: 2^2
	},
	{
		Level = 3,
		RequiredAuras = 40,
		MinimumTier = "Epic",
		LuckBonus = 8.0
	},
	{
		Level = 4,
		RequiredAuras = 48,
		MinimumTier = "Mythic",
		LuckBonus = 16.0
	},
	{
		Level = 5,
		RequiredAuras = 50, -- All auras
		MinimumTier = "Ethereal",
		LuckBonus = 32.0 -- Insane 32x multiplier
	}
}

-- -----------------------------------------------------------
-- CHECK ELIGIBILITY
-- -----------------------------------------------------------

function AscensionSystem:CanAscend(playerInventory, currentAscensionLevel)
	local nextLevel = currentAscensionLevel + 1
	local requirement = self.REQUIREMENTS[nextLevel]

	if not requirement then
		return false, "Max ascension reached"
	end

	local uniqueAuras = 0
	local hasMindiumTier = false

	for auraID, owned in pairs(playerInventory) do
		if owned then
			uniqueAuras = uniqueAuras + 1
			-- Check tier logic here (Account #2 will handle)
		end
	end

	if uniqueAuras < requirement.RequiredAuras then
		return false, string.format("Need %d auras (you have %d)", 
			requirement.RequiredAuras, uniqueAuras)
	end

	return true, requirement.LuckBonus
end

return AscensionSystem