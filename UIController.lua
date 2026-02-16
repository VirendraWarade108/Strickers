--[[
    AURA STRIKERS - UI CONTROLLER
    Account #3 - Client-Side Main Interface
    
    RESPONSIBILITIES:
    1. Roll button with energy check
    2. Energy bar with real-time regeneration
    3. Void shards display
    4. Roll result popup (NEW! or Duplicate)
    5. Error toast notifications
    6. Screen animations for rare drops
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

-- Modules
local AuraConfig = require(ReplicatedStorage.Modules.AuraConfig)

-- Remotes
local RollAura = ReplicatedStorage.RemoteEvents.RollAura
local RollResult = ReplicatedStorage.RemoteEvents.RollResult
local RollError = ReplicatedStorage.RemoteEvents.RollError
local GetPlayerData = ReplicatedStorage.RemoteFunctions.GetPlayerData

-- Player references
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Create main UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AuraStrikersUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- -------------------------------------------------------
-- PLAYER DATA STORAGE
-- -------------------------------------------------------

local playerData = {
	Energy = 100,
	MaxEnergy = 100,
	LastEnergyUpdate = os.time(),
	VoidShards = 0,
	TotalRolls = 0,
	RollsSinceEpic = 0,
	AscensionLevel = 0,
	EquippedAura = nil,
	Inventory = {},
	ActiveBoost = nil
}

-- -------------------------------------------------------
-- CREATE ROLL BUTTON
-- -------------------------------------------------------

local rollButton = Instance.new("TextButton")
rollButton.Name = "RollButton"
rollButton.Size = UDim2.new(0, 250, 0, 80)
rollButton.Position = UDim2.new(0.5, -125, 0.8, 0)
rollButton.BackgroundColor3 = Color3.fromRGB(100, 50, 200)
rollButton.Text = "Roll Aura (10 Energy)"
rollButton.TextColor3 = Color3.fromRGB(255, 255, 255)
rollButton.Font = Enum.Font.GothamBold
rollButton.TextSize = 24
rollButton.Parent = screenGui

local rollCorner = Instance.new("UICorner")
rollCorner.CornerRadius = UDim.new(0, 12)
rollCorner.Parent = rollButton

local rollStroke = Instance.new("UIStroke")
rollStroke.Color = Color3.fromRGB(150, 100, 255)
rollStroke.Thickness = 3
rollStroke.Parent = rollButton

-- -------------------------------------------------------
-- CREATE ENERGY DISPLAY
-- -------------------------------------------------------

local energyFrame = Instance.new("Frame")
energyFrame.Name = "EnergyFrame"
energyFrame.Size = UDim2.new(0, 300, 0, 60)
energyFrame.Position = UDim2.new(0.5, -150, 0.7, 0)
energyFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
energyFrame.BackgroundTransparency = 0.3
energyFrame.Parent = screenGui

local energyCorner = Instance.new("UICorner")
energyCorner.CornerRadius = UDim.new(0, 10)
energyCorner.Parent = energyFrame

-- Energy bar background
local energyBarBg = Instance.new("Frame")
energyBarBg.Name = "BarBackground"
energyBarBg.Size = UDim2.new(0.9, 0, 0.35, 0)
energyBarBg.Position = UDim2.new(0.05, 0, 0.5, 0)
energyBarBg.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
energyBarBg.Parent = energyFrame

local barBgCorner = Instance.new("UICorner")
barBgCorner.CornerRadius = UDim.new(0, 6)
barBgCorner.Parent = energyBarBg

-- Energy bar fill
local energyBar = Instance.new("Frame")
energyBar.Name = "BarFill"
energyBar.Size = UDim2.new(1, 0, 1, 0)
energyBar.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
energyBar.BorderSizePixel = 0
energyBar.Parent = energyBarBg

local barFillCorner = Instance.new("UICorner")
barFillCorner.CornerRadius = UDim.new(0, 6)
barFillCorner.Parent = energyBar

-- Energy gradient
local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 200, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 150, 255))
}
gradient.Parent = energyBar

-- Energy label
local energyLabel = Instance.new("TextLabel")
energyLabel.Name = "EnergyLabel"
energyLabel.Size = UDim2.new(1, 0, 0.4, 0)
energyLabel.Position = UDim2.new(0, 0, 0.05, 0)
energyLabel.BackgroundTransparency = 1
energyLabel.Text = "Energy: 100/100"
energyLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
energyLabel.Font = Enum.Font.GothamBold
energyLabel.TextSize = 18
energyLabel.Parent = energyFrame

-- -------------------------------------------------------
-- CREATE SHARDS DISPLAY
-- -------------------------------------------------------

local shardsFrame = Instance.new("Frame")
shardsFrame.Name = "ShardsFrame"
shardsFrame.Size = UDim2.new(0, 200, 0, 50)
shardsFrame.Position = UDim2.new(0.02, 0, 0.02, 0)
shardsFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
shardsFrame.BackgroundTransparency = 0.3
shardsFrame.Parent = screenGui

local shardsCorner = Instance.new("UICorner")
shardsCorner.CornerRadius = UDim.new(0, 10)
shardsCorner.Parent = shardsFrame

local shardsLabel = Instance.new("TextLabel")
shardsLabel.Name = "ShardsLabel"
shardsLabel.Size = UDim2.new(1, 0, 1, 0)
shardsLabel.BackgroundTransparency = 1
shardsLabel.Text = "?? Void Shards: 0"
shardsLabel.TextColor3 = Color3.fromRGB(200, 100, 255)
shardsLabel.Font = Enum.Font.GothamBold
shardsLabel.TextSize = 16
shardsLabel.Parent = shardsFrame

-- -------------------------------------------------------
-- CREATE ROLL RESULT POPUP
-- -------------------------------------------------------

local resultPopup = Instance.new("Frame")
resultPopup.Name = "RollResultPopup"
resultPopup.Size = UDim2.new(0, 400, 0, 300)
resultPopup.Position = UDim2.new(0.5, -200, -0.5, 0) -- Start off-screen
resultPopup.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
resultPopup.BorderSizePixel = 0
resultPopup.Visible = false
resultPopup.ZIndex = 10
resultPopup.Parent = screenGui

local popupCorner = Instance.new("UICorner")
popupCorner.CornerRadius = UDim.new(0, 15)
popupCorner.Parent = resultPopup

local popupStroke = Instance.new("UIStroke")
popupStroke.Color = Color3.fromRGB(150, 150, 200)
popupStroke.Thickness = 4
popupStroke.Parent = resultPopup

-- Aura name label
local auraNameLabel = Instance.new("TextLabel")
auraNameLabel.Name = "AuraName"
auraNameLabel.Size = UDim2.new(0.9, 0, 0.2, 0)
auraNameLabel.Position = UDim2.new(0.05, 0, 0.1, 0)
auraNameLabel.BackgroundTransparency = 1
auraNameLabel.Text = "Aura Name"
auraNameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
auraNameLabel.Font = Enum.Font.GothamBold
auraNameLabel.TextSize = 28
auraNameLabel.TextScaled = true
auraNameLabel.Parent = resultPopup

-- Tier label
local tierLabel = Instance.new("TextLabel")
tierLabel.Name = "TierLabel"
tierLabel.Size = UDim2.new(0.9, 0, 0.15, 0)
tierLabel.Position = UDim2.new(0.05, 0, 0.35, 0)
tierLabel.BackgroundTransparency = 1
tierLabel.Text = "MYTHIC"
tierLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
tierLabel.Font = Enum.Font.GothamBold
tierLabel.TextSize = 24
tierLabel.Parent = resultPopup

-- Rarity label
local rarityLabel = Instance.new("TextLabel")
rarityLabel.Name = "RarityLabel"
rarityLabel.Size = UDim2.new(0.9, 0, 0.12, 0)
rarityLabel.Position = UDim2.new(0.05, 0, 0.52, 0)
rarityLabel.BackgroundTransparency = 1
rarityLabel.Text = "1 in 250,000"
rarityLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
rarityLabel.Font = Enum.Font.Gotham
rarityLabel.TextSize = 18
rarityLabel.Parent = resultPopup

-- Status badge (NEW! or Duplicate)
local statusBadge = Instance.new("TextLabel")
statusBadge.Name = "StatusBadge"
statusBadge.Size = UDim2.new(0.6, 0, 0.15, 0)
statusBadge.Position = UDim2.new(0.2, 0, 0.7, 0)
statusBadge.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
statusBadge.Text = "? NEW!"
statusBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
statusBadge.Font = Enum.Font.GothamBold
statusBadge.TextSize = 22
statusBadge.Parent = resultPopup

local badgeCorner = Instance.new("UICorner")
badgeCorner.CornerRadius = UDim.new(0, 10)
badgeCorner.Parent = statusBadge

-- -------------------------------------------------------
-- CREATE ERROR TOAST
-- -------------------------------------------------------

local errorToast = Instance.new("Frame")
errorToast.Name = "ErrorToast"
errorToast.Size = UDim2.new(0, 400, 0, 60)
errorToast.Position = UDim2.new(0.5, -200, 0, -80) -- Start off-screen
errorToast.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
errorToast.Visible = false
errorToast.ZIndex = 15
errorToast.Parent = screenGui

local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(0, 10)
toastCorner.Parent = errorToast

local errorLabel = Instance.new("TextLabel")
errorLabel.Name = "ErrorLabel"
errorLabel.Size = UDim2.new(1, 0, 1, 0)
errorLabel.BackgroundTransparency = 1
errorLabel.Text = "Error message"
errorLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
errorLabel.Font = Enum.Font.GothamBold
errorLabel.TextSize = 18
errorLabel.Parent = errorToast

-- -------------------------------------------------------
-- FUNCTIONS
-- -------------------------------------------------------

local function updateEnergyDisplay()
	local percentage = playerData.Energy / playerData.MaxEnergy
	energyBar.Size = UDim2.new(percentage, 0, 1, 0)
	energyLabel.Text = string.format("Energy: %d/%d", 
		math.floor(playerData.Energy), 
		playerData.MaxEnergy)

	-- Update button state
	local canRoll = playerData.Energy >= 10
	rollButton.BackgroundColor3 = canRoll and 
		Color3.fromRGB(100, 50, 200) or 
		Color3.fromRGB(100, 100, 100)
	rollButton.TextColor3 = canRoll and 
		Color3.fromRGB(255, 255, 255) or 
		Color3.fromRGB(150, 150, 150)
end

local function updateShardsDisplay()
	shardsLabel.Text = string.format("?? Void Shards: %s", 
		tostring(playerData.VoidShards))

	-- Animate on change
	local tween = TweenService:Create(shardsLabel, TweenInfo.new(0.3), {
		TextSize = 20
	})
	tween:Play()
	tween.Completed:Wait()
	TweenService:Create(shardsLabel, TweenInfo.new(0.2), {
		TextSize = 16
	}):Play()
end

local function getTierColor(tier)
	local colors = {
		Common = Color3.fromRGB(150, 150, 150),
		Rare = Color3.fromRGB(100, 150, 255),
		Epic = Color3.fromRGB(200, 100, 255),
		Mythic = Color3.fromRGB(255, 200, 0),
		Celestial = Color3.fromRGB(100, 255, 255),
		Ethereal = Color3.fromRGB(255, 255, 255)
	}
	return colors[tier] or Color3.fromRGB(255, 255, 255)
end

local function showRollResult(result)
	local aura = result.Aura

	-- Update popup content
	auraNameLabel.Text = aura.Name
	tierLabel.Text = aura.Tier:upper()
	tierLabel.TextColor3 = getTierColor(aura.Tier)
	rarityLabel.Text = string.format("1 in %s", tostring(aura.Rarity))

	-- Update border color
	popupStroke.Color = getTierColor(aura.Tier)

	-- Status badge
	if result.IsNew then
		statusBadge.Text = "? NEW!"
		statusBadge.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
	else
		statusBadge.Text = string.format("?? Duplicate! +%d Shards", result.ShardsGained)
		statusBadge.BackgroundColor3 = Color3.fromRGB(150, 100, 200)
	end

	-- Animate popup
	resultPopup.Visible = true
	resultPopup.Position = UDim2.new(0.5, -200, -0.5, 0)

	local slideIn = TweenService:Create(resultPopup, 
		TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), 
		{Position = UDim2.new(0.5, -200, 0.3, 0)})
	slideIn:Play()

	-- Auto-hide after 5 seconds
	task.delay(5, function()
		local slideOut = TweenService:Create(resultPopup, 
			TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), 
			{Position = UDim2.new(0.5, -200, -0.5, 0)})
		slideOut:Play()
		slideOut.Completed:Wait()
		resultPopup.Visible = false
	end)

	-- Update local data
	playerData.Energy = result.NewEnergy
	playerData.VoidShards = result.NewShards
	playerData.TotalRolls = result.TotalRolls
	updateEnergyDisplay()
	updateShardsDisplay()
end

local function showError(message)
	errorLabel.Text = "?? " .. message
	errorToast.Visible = true

	-- Slide in
	local slideIn = TweenService:Create(errorToast, 
		TweenInfo.new(0.3), 
		{Position = UDim2.new(0.5, -200, 0.05, 0)})
	slideIn:Play()

	-- Auto-hide after 3 seconds
	task.delay(3, function()
		local slideOut = TweenService:Create(errorToast, 
			TweenInfo.new(0.3), 
			{Position = UDim2.new(0.5, -200, 0, -80)})
		slideOut:Play()
		slideOut.Completed:Wait()
		errorToast.Visible = false
	end)
end

-- -------------------------------------------------------
-- ROLL BUTTON HANDLER
-- -------------------------------------------------------

local isRolling = false

rollButton.Activated:Connect(function()
	if isRolling then return end
	if playerData.Energy < 10 then
		showError("Not enough Energy!")
		return
	end

	isRolling = true

	-- Button animation
	local shrink = TweenService:Create(rollButton, TweenInfo.new(0.1), {
		Size = UDim2.new(0, 240, 0, 75)
	})
	shrink:Play()
	shrink.Completed:Wait()

	-- Fire to server
	RollAura:FireServer()

	-- Grow back
	TweenService:Create(rollButton, TweenInfo.new(0.1), {
		Size = UDim2.new(0, 250, 0, 80)
	}):Play()

	task.wait(0.5) -- Cooldown
	isRolling = false
end)

-- -------------------------------------------------------
-- LISTEN TO SERVER EVENTS
-- -------------------------------------------------------

RollResult.OnClientEvent:Connect(function(result)
	showRollResult(result)
end)

RollError.OnClientEvent:Connect(function(errorMsg)
	showError(errorMsg)
	isRolling = false
end)

-- -------------------------------------------------------
-- ENERGY REGENERATION (Client-Side Prediction)
-- -------------------------------------------------------

RunService.Heartbeat:Connect(function()
	local now = os.time()
	local timePassed = now - playerData.LastEnergyUpdate

	if timePassed >= 60 and playerData.Energy < playerData.MaxEnergy then
		playerData.Energy = math.min(playerData.Energy + 1, playerData.MaxEnergy)
		playerData.LastEnergyUpdate = now
		updateEnergyDisplay()
	end
end)

-- -------------------------------------------------------
-- INITIALIZE DATA (Event-Based Loading)
-- -------------------------------------------------------

task.spawn(function()
	-- ? WAIT FOR DATA LOADED EVENT
	local DataLoadedEvent = ReplicatedStorage:WaitForChild("PlayerDataLoaded", 10)

	if not DataLoadedEvent then
		warn("[UIController] PlayerDataLoaded event not found!")
		return
	end

	print("[UIController] Waiting for server to load data...")

	-- Wait for the signal (with 10 second timeout)
	local dataReady = false
	local connection
	connection = DataLoadedEvent.OnClientEvent:Connect(function()
		dataReady = true
		connection:Disconnect()
	end)

	-- Wait up to 10 seconds
	local waitStart = tick()
	while not dataReady and (tick() - waitStart) < 10 do
		task.wait(0.1)
	end

	if not dataReady then
		warn("[UIController] Data load timeout after 10 seconds!")
		-- Continue anyway with defaults
	end

	print("[UIController] Data ready, requesting player data...")

	-- Now request the data
	local success, data = pcall(function()
		return GetPlayerData:InvokeServer()
	end)

	if success and data then
		playerData.Energy = data.Energy
		playerData.VoidShards = data.VoidShards
		playerData.TotalRolls = data.TotalRolls
		playerData.AscensionLevel = data.AscensionLevel
		playerData.EquippedAura = data.EquippedAura
		playerData.Inventory = data.Inventory
		playerData.ActiveBoost = data.ActiveBoost
		playerData.LastEnergyUpdate = os.time()

		updateEnergyDisplay()
		updateShardsDisplay()

		print("[UIController] ? UI initialized")
	else
		warn("[UIController] Failed to load player data:", data)
	end
end)

print("[UIController] ? UI initialized")