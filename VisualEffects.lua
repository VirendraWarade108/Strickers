--[[
    AURA STRIKERS - VISUAL EFFECTS MANAGER
    Handles particle systems, tweens, and special effects for auras
]]

local VisualEffects = {}
local TweenService = game:GetService("TweenService")

-- -----------------------------------------------------------
-- PARTICLE ATTACHMENT SETUP
-- -----------------------------------------------------------

function VisualEffects:CreateAuraEffect(character, auraData)
	-- Find the character's HumanoidRootPart
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		warn("No HumanoidRootPart found for aura effect")
		return
	end

	-- Remove any existing aura
	self:RemoveAuraEffect(character)

	-- Create attachment point
	local attachment = Instance.new("Attachment")
	attachment.Name = "AuraAttachment"
	attachment.Parent = hrp

	-- Create particle emitter
	local particle = Instance.new("ParticleEmitter")
	particle.Name = "AuraParticle"
	particle.Parent = attachment

	-- Configure based on aura visual data
	local visual = auraData.Visual
	particle.Texture = visual.ParticleID
	particle.Color = ColorSequence.new(visual.PrimaryColor, visual.SecondaryColor)
	particle.Size = NumberSequence.new(1.5, 2.5)
	particle.Transparency = NumberSequence.new(0.3, 1)
	particle.Lifetime = NumberRange.new(1, 2)
	particle.Rate = 20
	particle.Speed = NumberRange.new(2, 4)
	particle.Rotation = NumberRange.new(0, 360)
	particle.RotSpeed = NumberRange.new(-100, 100)
	particle.LightEmission = visual.Brightness or 1.0
	particle.LightInfluence = 0.5

	-- Add glow effect for rare auras
	if auraData.Tier == "Mythic" or auraData.Tier == "Celestial" or auraData.Tier == "Ethereal" then
		local pointLight = Instance.new("PointLight")
		pointLight.Name = "AuraGlow"
		pointLight.Parent = hrp
		pointLight.Color = visual.PrimaryColor
		pointLight.Brightness = visual.Brightness or 2.0
		pointLight.Range = 15

		-- Pulse animation
		local pulseInfo = TweenInfo.new(
			1.5, -- Duration
			Enum.EasingStyle.Sine,
			Enum.EasingDirection.InOut,
			-1, -- Repeat forever
			true -- Reverse
		)
		local pulseTween = TweenService:Create(pointLight, pulseInfo, {
			Brightness = (visual.Brightness or 2.0) * 1.5
		})
		pulseTween:Play()
	end

	-- Rotation animation for character
	if visual.AnimationSpeed and visual.AnimationSpeed > 0 then
		local spinInfo = TweenInfo.new(
			2 / visual.AnimationSpeed,
			Enum.EasingStyle.Linear,
			Enum.EasingDirection.InOut,
			-1, -- Infinite
			false
		)
		local spinTween = TweenService:Create(hrp, spinInfo, {
			CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(360), 0)
		})
		-- Note: This will cause issues, removed for now
		-- Account #5 will implement proper orbital effects
	end

	return attachment
end

-- -----------------------------------------------------------
-- REMOVE AURA EFFECTS
-- -----------------------------------------------------------

function VisualEffects:RemoveAuraEffect(character)
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local existingAttachment = hrp:FindFirstChild("AuraAttachment")
	if existingAttachment then
		existingAttachment:Destroy()
	end

	local existingGlow = hrp:FindFirstChild("AuraGlow")
	if existingGlow then
		existingGlow:Destroy()
	end
end

-- -----------------------------------------------------------
-- ROLL ANIMATION (Screen flash on rare drops)
-- -----------------------------------------------------------

function VisualEffects:PlayRollAnimation(player, auraData)
	-- This will be called from client-side
	-- Account #4 will implement full UI animations
	print(string.format("[VFX] %s rolled %s (%s)", 
		player.Name, 
		auraData.Name, 
		auraData.Tier
		))
end

return VisualEffects