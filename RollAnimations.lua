--[[
    AURA STRIKERS - ROLL ANIMATIONS
    Account #3 - Client-Side Visual Effects
    
    RESPONSIBILITIES:
    1. Screen flash for rare drops (Epic, Mythic, Celestial, Ethereal)
    2. Particle burst from center of screen
    3. Camera shake for ultra-rare drops
    4. Sound effects (optional)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

-- Remotes
local RollResult = ReplicatedStorage.RemoteEvents.RollResult

-- Player references
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- -------------------------------------------------------
-- TIER FLASH COLORS & INTENSITIES
-- -------------------------------------------------------

local TIER_EFFECTS = {
	Common = {
		Flash = false
	},
	Rare = {
		Flash = false
	},
	Epic = {
		Flash = true,
		Color = Color3.fromRGB(200, 100, 255),
		Intensity = 0.3,
		Duration = 0.4
	},
	Mythic = {
		Flash = true,
		Color = Color3.fromRGB(255, 200, 0),
		Intensity = 0.5,
		Duration = 0.5,
		CameraShake = true
	},
	Celestial = {
		Flash = true,
		Color = Color3.fromRGB(100, 255, 255),
		Intensity = 0.7,
		Duration = 0.6,
		CameraShake = true
	},
	Ethereal = {
		Flash = true,
		Color = Color3.fromRGB(255, 255, 255),
		Intensity = 0.9,
		Duration = 0.8,
		CameraShake = true
	}
}

-- -------------------------------------------------------
-- SCREEN FLASH EFFECT
-- -------------------------------------------------------

local function flashScreen(color, intensity, duration)
	-- Create flash overlay
	local flash = Instance.new("Frame")
	flash.Name = "ScreenFlash"
	flash.Size = UDim2.new(1, 0, 1, 0)
	flash.Position = UDim2.new(0, 0, 0, 0)
	flash.BackgroundColor3 = color
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.ZIndex = 100
	flash.Parent = playerGui:WaitForChild("AuraStrikersUI")

	-- Flash in
	local flashIn = TweenService:Create(flash, 
		TweenInfo.new(duration * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), 
		{BackgroundTransparency = 1 - intensity})
	flashIn:Play()
	flashIn.Completed:Wait()

	-- Hold briefly
	task.wait(duration * 0.2)

	-- Flash out
	local flashOut = TweenService:Create(flash, 
		TweenInfo.new(duration * 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), 
		{BackgroundTransparency = 1})
	flashOut:Play()
	flashOut.Completed:Wait()

	flash:Destroy()
end

-- -------------------------------------------------------
-- PARTICLE BURST EFFECT
-- -------------------------------------------------------

local function createParticleBurst(color, intensity)
	local burstFrame = Instance.new("Frame")
	burstFrame.Name = "ParticleBurst"
	burstFrame.Size = UDim2.new(0, 0, 0, 0)
	burstFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	burstFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	burstFrame.BackgroundTransparency = 1
	burstFrame.ZIndex = 99
	burstFrame.Parent = playerGui:WaitForChild("AuraStrikersUI")

	-- Create multiple particles
	local particleCount = math.floor(20 + (intensity * 30)) -- More particles for rarer drops

	for i = 1, particleCount do
		local particle = Instance.new("Frame")
		particle.Size = UDim2.new(0, 8, 0, 8)
		particle.Position = UDim2.new(0.5, 0, 0.5, 0)
		particle.AnchorPoint = Vector2.new(0.5, 0.5)
		particle.BackgroundColor3 = color
		particle.BorderSizePixel = 0
		particle.ZIndex = 99
		particle.Parent = burstFrame

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = particle

		-- Random direction
		local angle = math.rad(i * (360 / particleCount))
		local distance = 200 + math.random(-50, 50)
		local endX = math.cos(angle) * distance
		local endY = math.sin(angle) * distance

		-- Animate particle
		local tween = TweenService:Create(particle, 
			TweenInfo.new(0.5 + math.random() * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), 
			{
				Position = UDim2.new(0.5, endX, 0.5, endY),
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 4, 0, 4)
			})
		tween:Play()
	end

	-- Cleanup
	task.delay(1, function()
		burstFrame:Destroy()
	end)
end

-- -------------------------------------------------------
-- CAMERA SHAKE EFFECT
-- -------------------------------------------------------

local function cameraShake(intensity, duration)
	local originalCFrame = camera.CFrame
	local elapsed = 0
	local connection

	connection = RunService.RenderStepped:Connect(function(dt)
		elapsed = elapsed + dt

		if elapsed >= duration then
			connection:Disconnect()
			-- Smoothly return to original position
			TweenService:Create(camera, 
				TweenInfo.new(0.2, Enum.EasingStyle.Quad), 
				{CFrame = originalCFrame}):Play()
			return
		end

		-- Calculate shake decay
		local progress = elapsed / duration
		local currentIntensity = intensity * (1 - progress)

		-- Random shake
		local shakeX = (math.random() - 0.5) * currentIntensity
		local shakeY = (math.random() - 0.5) * currentIntensity
		local shakeZ = (math.random() - 0.5) * currentIntensity

		camera.CFrame = originalCFrame * CFrame.new(shakeX, shakeY, shakeZ)
	end)
end

-- -------------------------------------------------------
-- MAIN ANIMATION TRIGGER
-- -------------------------------------------------------

local function playRollAnimation(auraData, isNew)
	local effects = TIER_EFFECTS[auraData.Tier]
	if not effects then return end

	-- Screen flash
	if effects.Flash then
		task.spawn(function()
			flashScreen(effects.Color, effects.Intensity, effects.Duration)
		end)
	end

	-- Particle burst (only for new auras)
	if isNew and effects.Flash then
		task.spawn(function()
			createParticleBurst(effects.Color, effects.Intensity)
		end)
	end

	-- Camera shake
	if effects.CameraShake and isNew then
		task.spawn(function()
			local shakeIntensity = 0.5 + (effects.Intensity * 1.5)
			cameraShake(shakeIntensity, 0.5)
		end)
	end

	-- Sound effects (optional - Account #4 will add SoundService)
	-- playSound(auraData.Tier, isNew)
end

-- -------------------------------------------------------
-- LISTEN TO ROLL RESULTS
-- -------------------------------------------------------

RollResult.OnClientEvent:Connect(function(result)
	local aura = result.Aura
	local isNew = result.IsNew

	-- Play animations
	playRollAnimation(aura, isNew)

	-- Log for debugging
	local rarity = ""
	if aura.Tier == "Mythic" or aura.Tier == "Celestial" or aura.Tier == "Ethereal" then
		rarity = "?? "
	end

	print(string.format("[RollAnimations] %s%s rolled %s (%s) - %s", 
		rarity,
		player.Name,
		aura.Name, 
		aura.Tier,
		isNew and "NEW!" or "Duplicate"))
end)

-- -------------------------------------------------------
-- SOUND EFFECTS (Placeholder for Account #4)
-- -------------------------------------------------------

local function playSound(tier, isNew)
	-- TODO: Account #4 will implement sound effects
	-- Example:
	-- local soundId = TIER_SOUNDS[tier]
	-- local sound = Instance.new("Sound")
	-- sound.SoundId = soundId
	-- sound.Volume = 0.5
	-- sound.Parent = workspace
	-- sound:Play()
	-- sound.Ended:Wait()
	-- sound:Destroy()
end

print("[RollAnimations] ? Animation system initialized")