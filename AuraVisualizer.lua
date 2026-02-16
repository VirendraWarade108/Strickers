--[[
    AURA STRIKERS - AURA VISUALIZER
    Account #3 - Client-Side Visual Effects
    
    RESPONSIBILITIES:
    1. Listen for aura equip events
    2. Apply particle effects to player character
    3. Handle character respawn (reapply aura)
    4. Remove old effects before applying new ones
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Modules
local VisualEffects = require(ReplicatedStorage.Modules.VisualEffects)
local AuraConfig = require(ReplicatedStorage.Modules.AuraConfig)

-- Remotes
local EquipSuccess = ReplicatedStorage.RemoteEvents.EquipSuccess
local GetPlayerData = ReplicatedStorage.RemoteFunctions.GetPlayerData

-- Player references
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

-- Current equipped aura
local currentEquippedAura = nil

-- -------------------------------------------------------
-- APPLY AURA VISUAL
-- -------------------------------------------------------

local function applyAura(auraID)
	if not auraID then
		-- Remove aura if nil
		if character then
			VisualEffects:RemoveAuraEffect(character)
			print("[AuraVisualizer] Removed aura effect")
		end
		currentEquippedAura = nil
		return
	end

	-- Get character
	character = player.Character
	if not character then
		warn("[AuraVisualizer] Character not found")
		return
	end

	-- Wait for HumanoidRootPart to load
	local hrp = character:WaitForChild("HumanoidRootPart", 5)
	if not hrp then
		warn("[AuraVisualizer] HumanoidRootPart not found")
		return
	end

	-- Get aura data
	local auraData = AuraConfig:GetAuraByID(auraID)
	if not auraData then
		warn("[AuraVisualizer] Aura ID not found:", auraID)
		return
	end

	-- Remove old effect
	VisualEffects:RemoveAuraEffect(character)

	-- Apply new effect
	task.wait(0.1) -- Small delay to ensure old effect is removed
	VisualEffects:CreateAuraEffect(character, auraData)

	currentEquippedAura = auraID
	print(string.format("[AuraVisualizer] ? Applied aura: %s (%s)", 
		auraData.Name, auraData.Tier))
end

-- -------------------------------------------------------
-- HANDLE CHARACTER RESPAWN
-- -------------------------------------------------------

player.CharacterAdded:Connect(function(newCharacter)
	character = newCharacter

	-- Wait for character to fully load
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid then return end

	local hrp = character:WaitForChild("HumanoidRootPart", 10)
	if not hrp then return end

	print("[AuraVisualizer] Character respawned")

	-- Reapply equipped aura after a short delay
	task.wait(1)

	if currentEquippedAura then
		applyAura(currentEquippedAura)
		print("[AuraVisualizer] Reapplied aura after respawn")
	else
		-- Check server for equipped aura
		task.spawn(function()
			local data = GetPlayerData:InvokeServer()
			if data and data.EquippedAura then
				applyAura(data.EquippedAura)
				print("[AuraVisualizer] Loaded and applied aura from server")
			end
		end)
	end
end)

-- -------------------------------------------------------
-- LISTEN FOR EQUIP EVENTS
-- -------------------------------------------------------

EquipSuccess.OnClientEvent:Connect(function(result)
	applyAura(result.AuraID)
end)

-- -------------------------------------------------------
-- INITIALIZE ON JOIN
-- -------------------------------------------------------

task.spawn(function()
	-- Wait for character to fully load
	task.wait(2)

	-- Check if player has an equipped aura
	local data = GetPlayerData:InvokeServer()
	if data and data.EquippedAura then
		applyAura(data.EquippedAura)
		print("[AuraVisualizer] ? Loaded initial aura")
	else
		print("[AuraVisualizer] No aura equipped on join")
	end
end)

-- -------------------------------------------------------
-- HANDLE PLAYER DEATH
-- -------------------------------------------------------

-- Clean up effects when player dies
local function onDeath()
	if character then
		VisualEffects:RemoveAuraEffect(character)
	end
end

-- Connect to humanoid death
if character then
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Died:Connect(onDeath)
	end
end

-- Reconnect on new character
player.CharacterAdded:Connect(function(newChar)
	local humanoid = newChar:WaitForChild("Humanoid", 10)
	if humanoid then
		humanoid.Died:Connect(onDeath)
	end
end)

print("[AuraVisualizer] ? Visual system initialized")