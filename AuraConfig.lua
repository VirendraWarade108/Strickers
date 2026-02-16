--[[
    AURA STRIKERS - AURA DATABASE
    Account #1 - Core Architecture
    
    RARITY TIERS:
    Common:    1 in 2     to 1 in 100
    Rare:      1 in 101   to 1 in 10,000
    Epic:      1 in 10K   to 1 in 100K
    Mythic:    1 in 100K  to 1 in 1M
    Celestial: 1 in 1M    to 1 in 10M
    Ethereal:  1 in 10M   to 1 in 100M
]]

local AuraConfig = {}

AuraConfig.Auras = {
	-- -----------------------------------------------------------
	-- COMMON TIER (10 Auras) - Days 1-2
	-- -----------------------------------------------------------
	{
		ID = 1,
		Name = "Ember Wisp",
		Tier = "Common",
		Rarity = 2,
		CombatMultiplier = 1.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152", -- Fire sparkles
			PrimaryColor = Color3.fromRGB(255, 100, 50),
			SecondaryColor = Color3.fromRGB(255, 200, 100),
			AnimationSpeed = 0.8,
			Brightness = 1.2
		}
	},
	{
		ID = 2,
		Name = "Jade Glow",
		Tier = "Common",
		Rarity = 3,
		CombatMultiplier = 1.05,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(100, 255, 150),
			SecondaryColor = Color3.fromRGB(200, 255, 220),
			AnimationSpeed = 1.0,
			Brightness = 1.0
		}
	},
	{
		ID = 3,
		Name = "Frost Halo",
		Tier = "Common",
		Rarity = 5,
		CombatMultiplier = 1.1,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(150, 200, 255),
			SecondaryColor = Color3.fromRGB(220, 240, 255),
			AnimationSpeed = 0.6,
			Brightness = 1.3
		}
	},
	{
		ID = 4,
		Name = "Shadow Veil",
		Tier = "Common",
		Rarity = 8,
		CombatMultiplier = 1.15,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(50, 50, 80),
			SecondaryColor = Color3.fromRGB(100, 100, 120),
			AnimationSpeed = 1.2,
			Brightness = 0.7
		}
	},
	{
		ID = 5,
		Name = "Sunbeam",
		Tier = "Common",
		Rarity = 12,
		CombatMultiplier = 1.2,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 240, 150),
			SecondaryColor = Color3.fromRGB(255, 255, 200),
			AnimationSpeed = 1.5,
			Brightness = 2.0
		}
	},
	{
		ID = 6,
		Name = "Storm Breeze",
		Tier = "Common",
		Rarity = 20,
		CombatMultiplier = 1.25,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(180, 180, 200),
			SecondaryColor = Color3.fromRGB(220, 220, 240),
			AnimationSpeed = 2.0,
			Brightness = 1.1
		}
	},
	{
		ID = 7,
		Name = "Crimson Pulse",
		Tier = "Common",
		Rarity = 30,
		CombatMultiplier = 1.3,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(200, 50, 50),
			SecondaryColor = Color3.fromRGB(255, 100, 100),
			AnimationSpeed = 1.8,
			Brightness = 1.4
		}
	},
	{
		ID = 8,
		Name = "Ocean Shimmer",
		Tier = "Common",
		Rarity = 50,
		CombatMultiplier = 1.35,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(100, 150, 255),
			SecondaryColor = Color3.fromRGB(150, 200, 255),
			AnimationSpeed = 1.3,
			Brightness = 1.5
		}
	},
	{
		ID = 9,
		Name = "Dusk Flicker",
		Tier = "Common",
		Rarity = 75,
		CombatMultiplier = 1.4,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(150, 100, 180),
			SecondaryColor = Color3.fromRGB(200, 150, 220),
			AnimationSpeed = 1.1,
			Brightness = 1.2
		}
	},
	{
		ID = 10,
		Name = "Terra Shield",
		Tier = "Common",
		Rarity = 100,
		CombatMultiplier = 1.5,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(139, 90, 43),
			SecondaryColor = Color3.fromRGB(180, 130, 80),
			AnimationSpeed = 0.7,
			Brightness = 1.0
		}
	},

	-- -----------------------------------------------------------
	-- RARE TIER (15 Auras) - Days 3-5
	-- -----------------------------------------------------------
	{
		ID = 11,
		Name = "Void Fragment",
		Tier = "Rare",
		Rarity = 250,
		CombatMultiplier = 1.8,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(80, 0, 120),
			SecondaryColor = Color3.fromRGB(150, 50, 200),
			AnimationSpeed = 1.5,
			Brightness = 1.6
		}
	},
	{
		ID = 12,
		Name = "Lightning Arc",
		Tier = "Rare",
		Rarity = 500,
		CombatMultiplier = 2.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 255, 100),
			SecondaryColor = Color3.fromRGB(255, 255, 200),
			AnimationSpeed = 3.0,
			Brightness = 2.5
		}
	},
	{
		ID = 13,
		Name = "Blizzard Core",
		Tier = "Rare",
		Rarity = 750,
		CombatMultiplier = 2.2,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(200, 220, 255),
			SecondaryColor = Color3.fromRGB(240, 250, 255),
			AnimationSpeed = 2.5,
			Brightness = 2.0
		}
	},
	{
		ID = 14,
		Name = "Magma Spiral",
		Tier = "Rare",
		Rarity = 1000,
		CombatMultiplier = 2.5,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 80, 0),
			SecondaryColor = Color3.fromRGB(255, 150, 50),
			AnimationSpeed = 2.2,
			Brightness = 2.3
		}
	},
	{
		ID = 15,
		Name = "Phantom Shroud",
		Tier = "Rare",
		Rarity = 1500,
		CombatMultiplier = 2.8,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(100, 100, 150),
			SecondaryColor = Color3.fromRGB(150, 150, 200),
			AnimationSpeed = 1.8,
			Brightness = 1.3
		}
	},
	{
		ID = 16,
		Name = "Inferno Wings",
		Tier = "Rare",
		Rarity = 2000,
		CombatMultiplier = 3.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 100, 0),
			SecondaryColor = Color3.fromRGB(255, 200, 100),
			AnimationSpeed = 2.8,
			Brightness = 2.8
		}
	},
	{
		ID = 17,
		Name = "Toxic Bloom",
		Tier = "Rare",
		Rarity = 2500,
		CombatMultiplier = 3.2,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(150, 255, 100),
			SecondaryColor = Color3.fromRGB(200, 255, 150),
			AnimationSpeed = 1.6,
			Brightness = 1.8
		}
	},
	{
		ID = 18,
		Name = "Crystal Resonance",
		Tier = "Rare",
		Rarity = 3000,
		CombatMultiplier = 3.5,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(200, 150, 255),
			SecondaryColor = Color3.fromRGB(230, 200, 255),
			AnimationSpeed = 1.4,
			Brightness = 2.2
		}
	},
	{
		ID = 19,
		Name = "Starfall Echo",
		Tier = "Rare",
		Rarity = 4000,
		CombatMultiplier = 4.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 255, 255),
			SecondaryColor = Color3.fromRGB(200, 220, 255),
			AnimationSpeed = 2.0,
			Brightness = 3.0
		}
	},
	{
		ID = 20,
		Name = "Blood Moon",
		Tier = "Rare",
		Rarity = 5000,
		CombatMultiplier = 4.5,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(150, 0, 0),
			SecondaryColor = Color3.fromRGB(200, 50, 50),
			AnimationSpeed = 1.2,
			Brightness = 1.9
		}
	},
	{
		ID = 21,
		Name = "Temporal Rift",
		Tier = "Rare",
		Rarity = 6000,
		CombatMultiplier = 5.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(100, 200, 200),
			SecondaryColor = Color3.fromRGB(150, 230, 230),
			AnimationSpeed = 2.5,
			Brightness = 2.4
		}
	},
	{
		ID = 22,
		Name = "Gravity Well",
		Tier = "Rare",
		Rarity = 7000,
		CombatMultiplier = 5.5,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(50, 50, 100),
			SecondaryColor = Color3.fromRGB(100, 100, 150),
			AnimationSpeed = 0.9,
			Brightness = 1.5
		}
	},
	{
		ID = 23,
		Name = "Solar Flare",
		Tier = "Rare",
		Rarity = 8000,
		CombatMultiplier = 6.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 200, 0),
			SecondaryColor = Color3.fromRGB(255, 240, 100),
			AnimationSpeed = 3.5,
			Brightness = 3.5
		}
	},
	{
		ID = 24,
		Name = "Abyssal Depths",
		Tier = "Rare",
		Rarity = 9000,
		CombatMultiplier = 6.5,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(0, 50, 100),
			SecondaryColor = Color3.fromRGB(50, 100, 150),
			AnimationSpeed = 1.1,
			Brightness = 1.4
		}
	},
	{
		ID = 25,
		Name = "Radiant Dawn",
		Tier = "Rare",
		Rarity = 10000,
		CombatMultiplier = 7.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 220, 180),
			SecondaryColor = Color3.fromRGB(255, 240, 220),
			AnimationSpeed = 1.7,
			Brightness = 2.8
		}
	},

	-- -----------------------------------------------------------
	-- EPIC TIER (12 Auras) - Days 6-10
	-- -----------------------------------------------------------
	{
		ID = 26,
		Name = "Chaos Vortex",
		Tier = "Epic",
		Rarity = 15000,
		CombatMultiplier = 10.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(200, 0, 200),
			SecondaryColor = Color3.fromRGB(255, 100, 255),
			AnimationSpeed = 4.0,
			Brightness = 3.2
		}
	},
	{
		ID = 27,
		Name = "Divine Judgment",
		Tier = "Epic",
		Rarity = 20000,
		CombatMultiplier = 12.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 255, 200),
			SecondaryColor = Color3.fromRGB(255, 255, 255),
			AnimationSpeed = 2.3,
			Brightness = 4.0
		}
	},
	{
		ID = 28,
		Name = "Eternal Twilight",
		Tier = "Epic",
		Rarity = 25000,
		CombatMultiplier = 15.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(100, 50, 150),
			SecondaryColor = Color3.fromRGB(180, 100, 220),
			AnimationSpeed = 1.6,
			Brightness = 2.6
		}
	},
	{
		ID = 29,
		Name = "Supernova Burst",
		Tier = "Epic",
		Rarity = 30000,
		CombatMultiplier = 18.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 150, 0),
			SecondaryColor = Color3.fromRGB(255, 220, 100),
			AnimationSpeed = 5.0,
			Brightness = 5.0
		}
	},
	{
		ID = 30,
		Name = "Void Emperor",
		Tier = "Epic",
		Rarity = 40000,
		CombatMultiplier = 22.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(20, 0, 50),
			SecondaryColor = Color3.fromRGB(80, 30, 120),
			AnimationSpeed = 1.3,
			Brightness = 2.0
		}
	},
	{
		ID = 31,
		Name = "Celestial Harmony",
		Tier = "Epic",
		Rarity = 50000,
		CombatMultiplier = 25.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(200, 230, 255),
			SecondaryColor = Color3.fromRGB(240, 250, 255),
			AnimationSpeed = 1.9,
			Brightness = 3.8
		}
	},
	{
		ID = 32,
		Name = "Dragon's Wrath",
		Tier = "Epic",
		Rarity = 60000,
		CombatMultiplier = 28.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 50, 0),
			SecondaryColor = Color3.fromRGB(255, 120, 50),
			AnimationSpeed = 3.8,
			Brightness = 4.5
		}
	},
	{
		ID = 33,
		Name = "Prismatic Cascade",
		Tier = "Epic",
		Rarity = 70000,
		CombatMultiplier = 32.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 150, 200),
			SecondaryColor = Color3.fromRGB(150, 200, 255),
			AnimationSpeed = 2.7,
			Brightness = 3.5
		}
	},
	{
		ID = 34,
		Name = "Quantum Flux",
		Tier = "Epic",
		Rarity = 80000,
		CombatMultiplier = 35.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(100, 255, 200),
			SecondaryColor = Color3.fromRGB(150, 255, 230),
			AnimationSpeed = 4.5,
			Brightness = 4.2
		}
	},
	{
		ID = 35,
		Name = "Oblivion Edge",
		Tier = "Epic",
		Rarity = 90000,
		CombatMultiplier = 40.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(0, 0, 0),
			SecondaryColor = Color3.fromRGB(80, 80, 100),
			AnimationSpeed = 2.1,
			Brightness = 1.8
		}
	},
	{
		ID = 36,
		Name = "Arcane Nexus",
		Tier = "Epic",
		Rarity = 95000,
		CombatMultiplier = 45.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(150, 100, 255),
			SecondaryColor = Color3.fromRGB(200, 150, 255),
			AnimationSpeed = 2.4,
			Brightness = 3.6
		}
	},
	{
		ID = 37,
		Name = "Phoenix Rebirth",
		Tier = "Epic",
		Rarity = 100000,
		CombatMultiplier = 50.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 100, 50),
			SecondaryColor = Color3.fromRGB(255, 200, 100),
			AnimationSpeed = 3.2,
			Brightness = 5.5
		}
	},

	-- -----------------------------------------------------------
	-- MYTHIC TIER (7 Auras) - Days 11-15
	-- -----------------------------------------------------------
	{
		ID = 38,
		Name = "Galactic Sovereign",
		Tier = "Mythic",
		Rarity = 250000,
		CombatMultiplier = 75.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(100, 100, 255),
			SecondaryColor = Color3.fromRGB(200, 200, 255),
			AnimationSpeed = 2.8,
			Brightness = 6.0,
			SpecialEffect = "OrbitingStars" -- Account #5 will implement
		}
	},
	{
		ID = 39,
		Name = "Reality Breaker",
		Tier = "Mythic",
		Rarity = 500000,
		CombatMultiplier = 100.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 0, 255),
			SecondaryColor = Color3.fromRGB(200, 100, 200),
			AnimationSpeed = 5.5,
			Brightness = 7.0,
			SpecialEffect = "ScreenDistortion"
		}
	},
	{
		ID = 40,
		Name = "Infinity Spiral",
		Tier = "Mythic",
		Rarity = 750000,
		CombatMultiplier = 150.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 255, 255),
			SecondaryColor = Color3.fromRGB(180, 220, 255),
			AnimationSpeed = 3.5,
			Brightness = 8.0,
			SpecialEffect = "TimeReversal"
		}
	},
	{
		ID = 41,
		Name = "Astral Convergence",
		Tier = "Mythic",
		Rarity = 1000000,
		CombatMultiplier = 200.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(150, 255, 255),
			SecondaryColor = Color3.fromRGB(200, 255, 255),
			AnimationSpeed = 2.9,
			Brightness = 9.0,
			SpecialEffect = "CosmicBeams"
		}
	},
	{
		ID = 42,
		Name = "Primordial Chaos",
		Tier = "Mythic",
		Rarity = 2500000,
		CombatMultiplier = 300.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(100, 0, 200),
			SecondaryColor = Color3.fromRGB(200, 0, 255),
			AnimationSpeed = 6.0,
			Brightness = 10.0,
			SpecialEffect = "ChaoticFragmentation"
		}
	},
	{
		ID = 43,
		Name = "Omega Eclipse",
		Tier = "Mythic",
		Rarity = 5000000,
		CombatMultiplier = 500.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(0, 0, 0),
			SecondaryColor = Color3.fromRGB(255, 200, 0),
			AnimationSpeed = 1.8,
			Brightness = 12.0,
			SpecialEffect = "EclipsePulse"
		}
	},
	{
		ID = 44,
		Name = "Eternal Godflame",
		Tier = "Mythic",
		Rarity = 10000000,
		CombatMultiplier = 1000.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 255, 100),
			SecondaryColor = Color3.fromRGB(255, 200, 50),
			AnimationSpeed = 4.2,
			Brightness = 15.0,
			SpecialEffect = "DivineImmolation"
		}
	},

	-- -----------------------------------------------------------
	-- CELESTIAL TIER (4 Auras) - Days 16-19
	-- -----------------------------------------------------------
	{
		ID = 45,
		Name = "Universe Architect",
		Tier = "Celestial",
		Rarity = 20000000,
		CombatMultiplier = 2000.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(200, 200, 255),
			SecondaryColor = Color3.fromRGB(255, 255, 255),
			AnimationSpeed = 3.0,
			Brightness = 20.0,
			SpecialEffect = "GalaxyFormation"
		}
	},
	{
		ID = 46,
		Name = "Dimensional Overlord",
		Tier = "Celestial",
		Rarity = 35000000,
		CombatMultiplier = 3500.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(100, 255, 200),
			SecondaryColor = Color3.fromRGB(150, 255, 230),
			AnimationSpeed = 5.8,
			Brightness = 25.0,
			SpecialEffect = "PortalStorm"
		}
	},
	{
		ID = 47,
		Name = "Cosmic Singularity",
		Tier = "Celestial",
		Rarity = 50000000,
		CombatMultiplier = 5000.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(0, 0, 0),
			SecondaryColor = Color3.fromRGB(100, 100, 255),
			AnimationSpeed = 2.5,
			Brightness = 30.0,
			SpecialEffect = "BlackHoleGravity"
		}
	},
	{
		ID = 48,
		Name = "Transcendent Will",
		Tier = "Celestial",
		Rarity = 75000000,
		CombatMultiplier = 7500.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 255, 255),
			SecondaryColor = Color3.fromRGB(255, 240, 200),
			AnimationSpeed = 2.2,
			Brightness = 40.0,
			SpecialEffect = "AscensionLight"
		}
	},

	-- -----------------------------------------------------------
	-- ETHEREAL TIER (2 Auras) - Day 20+ (THE ENDGAME)
	-- -----------------------------------------------------------
	{
		ID = 49,
		Name = "Origin of All",
		Tier = "Ethereal",
		Rarity = 90000000,
		CombatMultiplier = 10000.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 255, 255),
			SecondaryColor = Color3.fromRGB(200, 255, 255),
			AnimationSpeed = 1.5,
			Brightness = 50.0,
			SpecialEffect = "CreationMatrix"
		}
	},
	{
		ID = 50,
		Name = "Beyond Existence",
		Tier = "Ethereal",
		Rarity = 100000000, -- 1 in 100 MILLION
		CombatMultiplier = 25000.0,
		Visual = {
			ParticleID = "rbxassetid://6490035152",
			PrimaryColor = Color3.fromRGB(255, 255, 255),
			SecondaryColor = Color3.fromRGB(255, 255, 255),
			AnimationSpeed = 1.0,
			Brightness = 100.0,
			SpecialEffect = "RealityCollapse"
		}
	}
}

-- -----------------------------------------------------------
-- UTILITY FUNCTIONS
-- -----------------------------------------------------------

function AuraConfig:GetAuraByID(id)
	for _, aura in ipairs(self.Auras) do
		if aura.ID == id then
			return aura
		end
	end
	return nil
end

function AuraConfig:GetAurasByTier(tier)
	local results = {}
	for _, aura in ipairs(self.Auras) do
		if aura.Tier == tier then
			table.insert(results, aura)
		end
	end
	return results
end

function AuraConfig:GetTotalWeight()
	local total = 0
	for _, aura in ipairs(self.Auras) do
		total = total + (1 / aura.Rarity)
	end
	return total
end

return AuraConfig