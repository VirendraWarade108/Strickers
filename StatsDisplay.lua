--[[
    AURA STRIKERS - STATS DISPLAY
    Account #3 - Client-Side Statistics Panel
    
    RESPONSIBILITIES:
    1. Display energy bar with regeneration
    2. Show void shards count
    3. Show ascension level
    4. Show total rolls
    5. Show pity counter (X/100)
    6. Show active luck boost timer (if any)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

-- Remotes
local RollResult = ReplicatedStorage.RemoteEvents.RollResult
local GetPlayerData = ReplicatedStorage.RemoteFunctions.GetPlayerData
local PurchaseSuccess = ReplicatedStorage.RemoteEvents.PurchaseSuccess

-- Player references
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Player stats
local stats = {
	Energy = 100,
	MaxEnergy = 100,
	VoidShards = 0,
	AscensionLevel = 0,
	TotalRolls = 0,
	RollsSinceEpic = 0,
	ActiveBoost = nil
}

-- -------------------------------------------------------
-- CREATE STATS PANEL
-- -------------------------------------------------------

local statsPanel = Instance.new("Frame")
statsPanel.Name = "StatsPanel"
statsPanel.Size = UDim2.new(0, 250, 0, 220)
statsPanel.Position = UDim2.new(1, -260, 0, 10)
statsPanel.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
statsPanel.BackgroundTransparency = 0.2
statsPanel.BorderSizePixel = 0
statsPanel.Parent = playerGui:WaitForChild("AuraStrikersUI")

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 12)
panelCorner.Parent = statsPanel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(100, 100, 120)
panelStroke.Thickness = 2
panelStroke.Transparency = 0.5
panelStroke.Parent = statsPanel

-- -------------------------------------------------------
-- CREATE STAT ROWS
-- -------------------------------------------------------

local function createStatRow(name, yPosition, icon, defaultValue)
	local row = Instance.new("Frame")
	row.Name = name .. "Row"
	row.Size = UDim2.new(0.9, 0, 0, 30)
	row.Position = UDim2.new(0.05, 0, 0, yPosition)
	row.BackgroundTransparency = 1
	row.Parent = statsPanel

	local iconLabel = Instance.new("TextLabel")
	iconLabel.Name = "Icon"
	iconLabel.Size = UDim2.new(0, 30, 0, 30)
	iconLabel.Position = UDim2.new(0, 0, 0, 0)
	iconLabel.BackgroundTransparency = 1
	iconLabel.Text = icon
	iconLabel.TextSize = 20
	iconLabel.Parent = row

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Name = "Value"
	valueLabel.Size = UDim2.new(1, -35, 1, 0)
	valueLabel.Position = UDim2.new(0, 35, 0, 0)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Text = defaultValue
	valueLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	valueLabel.Font = Enum.Font.GothamBold
	valueLabel.TextSize = 14
	valueLabel.TextXAlignment = Enum.TextXAlignment.Left
	valueLabel.Parent = row

	return row, valueLabel
end

-- Create stat rows
local _, energyValue = createStatRow("Energy", 10, "?", "Energy: 100/100")
local _, shardsValue = createStatRow("Shards", 45, "??", "Shards: 0")
local _, ascensionValue = createStatRow("Ascension", 80, "?", "Ascension: 0")
local _, rollsValue = createStatRow("Rolls", 115, "??", "Rolls: 0")
local _, pityValue = createStatRow("Pity", 150, "??", "Pity: 0/100")

-- -------------------------------------------------------
-- CREATE BOOST TIMER (Hidden by default)
-- -------------------------------------------------------

local boostTimer = Instance.new("Frame")
boostTimer.Name = "BoostTimer"
boostTimer.Size = UDim2.new(0.9, 0, 0, 30)
boostTimer.Position = UDim2.new(0.05, 0, 0, 185)
boostTimer.BackgroundColor3 = Color3.fromRGB(100, 50, 200)
boostTimer.Visible = false
boostTimer.Parent = statsPanel

local boostCorner = Instance.new("UICorner")
boostCorner.CornerRadius = UDim.new(0, 8)
boostCorner.Parent = boostTimer

local boostLabel = Instance.new("TextLabel")
boostLabel.Name = "Label"
boostLabel.Size = UDim2.new(1, 0, 1, 0)
boostLabel.BackgroundTransparency = 1
boostLabel.Text = "2x Luck - 59:59"
boostLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
boostLabel.Font = Enum.Font.GothamBold
boostLabel.TextSize = 12
boostLabel.Parent = boostTimer

-- -------------------------------------------------------
-- UPDATE FUNCTIONS
-- -------------------------------------------------------

local function updateEnergy()
	energyValue.Text = string.format("Energy: %d/%d", 
		math.floor(stats.Energy), 
		stats.MaxEnergy)
end

local function updateShards()
	shardsValue.Text = string.format("Shards: %s", 
		tostring(stats.VoidShards))

	-- Pulse animation on change
	local originalSize = shardsValue.TextSize
	TweenService:Create(shardsValue, TweenInfo.new(0.2), {
		TextSize = originalSize + 2
	}):Play()
	task.wait(0.2)
	TweenService:Create(shardsValue, TweenInfo.new(0.2), {
		TextSize = originalSize
	}):Play()
end

local function updateAscension()
	ascensionValue.Text = string.format("Ascension: %d", stats.AscensionLevel)

	-- Change color based on level
	local colors = {
		Color3.fromRGB(200, 200, 200), -- Level 0
		Color3.fromRGB(100, 200, 255), -- Level 1
		Color3.fromRGB(150, 100, 255), -- Level 2
		Color3.fromRGB(255, 150, 100), -- Level 3
		Color3.fromRGB(255, 200, 0),   -- Level 4
		Color3.fromRGB(255, 255, 255)  -- Level 5
	}
	ascensionValue.TextColor3 = colors[stats.AscensionLevel + 1] or Color3.fromRGB(255, 255, 255)
end

local function updateRolls()
	rollsValue.Text = string.format("Rolls: %s", tostring(stats.TotalRolls))
end

local function updatePity()
	pityValue.Text = string.format("Pity: %d/100", stats.RollsSinceEpic)

	-- Change color based on pity progress
	local progress = stats.RollsSinceEpic / 100
	if progress >= 0.9 then
		pityValue.TextColor3 = Color3.fromRGB(255, 50, 50) -- Red (close to pity)
	elseif progress >= 0.7 then
		pityValue.TextColor3 = Color3.fromRGB(255, 200, 0) -- Yellow
	else
		pityValue.TextColor3 = Color3.fromRGB(255, 255, 255) -- White
	end
end

local function updateBoostTimer()
	if not stats.ActiveBoost then
		boostTimer.Visible = false
		return
	end

	local now = os.time()
	local remaining = stats.ActiveBoost.ExpiresAt - now

	if remaining <= 0 then
		boostTimer.Visible = false
		stats.ActiveBoost = nil
		return
	end

	boostTimer.Visible = true

	-- Format time
	local hours = math.floor(remaining / 3600)
	local minutes = math.floor((remaining % 3600) / 60)
	local seconds = remaining % 60

	local timeStr
	if hours > 0 then
		timeStr = string.format("%d:%02d:%02d", hours, minutes, seconds)
	else
		timeStr = string.format("%02d:%02d", minutes, seconds)
	end

	boostLabel.Text = string.format("%.1fx Luck - %s", 
		stats.ActiveBoost.Multiplier, 
		timeStr)

	-- Pulse effect when time is low (< 5 minutes)
	if remaining < 300 then
		local pulse = math.sin(os.clock() * 3) * 0.5 + 0.5
		boostTimer.BackgroundColor3 = Color3.fromRGB(
			100 + (155 * pulse),
			50,
			200 - (100 * pulse)
		)
	end
end

-- -------------------------------------------------------
-- LISTEN TO ROLL RESULTS
-- -------------------------------------------------------

RollResult.OnClientEvent:Connect(function(result)
	stats.Energy = result.NewEnergy
	stats.VoidShards = result.NewShards
	stats.TotalRolls = result.TotalRolls
	stats.RollsSinceEpic = result.RollsSinceEpic

	updateEnergy()
	updateShards()
	updateRolls()
	updatePity()
end)

-- -------------------------------------------------------
-- LISTEN TO PURCHASE SUCCESS
-- -------------------------------------------------------

PurchaseSuccess.OnClientEvent:Connect(function(purchaseData)
	stats.ActiveBoost = {
		Multiplier = purchaseData.Multiplier,
		ExpiresAt = purchaseData.ExpiresAt
	}
	updateBoostTimer()

	print(string.format("[StatsDisplay] ? Boost activated: %.1fx for %ds", 
		purchaseData.Multiplier, 
		purchaseData.Duration))
end)

-- -------------------------------------------------------
-- UPDATE LOOP
-- -------------------------------------------------------

RunService.Heartbeat:Connect(function()
	-- Update boost timer every frame (for countdown)
	if stats.ActiveBoost then
		updateBoostTimer()
	end
end)

-- -------------------------------------------------------
-- INITIALIZE (Event-Based Loading)
-- -------------------------------------------------------

task.spawn(function()
	-- ? WAIT FOR DATA LOADED EVENT
	local DataLoadedEvent = ReplicatedStorage:WaitForChild("PlayerDataLoaded", 10)

	if not DataLoadedEvent then
		warn("[StatsDisplay] PlayerDataLoaded event not found!")
		return
	end

	print("[StatsDisplay] Waiting for data...")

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
		warn("[StatsDisplay] Data load timeout!")
	end

	print("[StatsDisplay] Data ready, loading stats...")

	-- Now get the data
	local success, data = pcall(function()
		return GetPlayerData:InvokeServer()
	end)

	if success and data then
		stats.Energy = data.Energy
		stats.VoidShards = data.VoidShards
		stats.AscensionLevel = data.AscensionLevel
		stats.TotalRolls = data.TotalRolls
		stats.RollsSinceEpic = data.RollsSinceEpic
		stats.ActiveBoost = data.ActiveBoost

		updateEnergy()
		updateShards()
		updateAscension()
		updateRolls()
		updatePity()
		updateBoostTimer()

		print("[StatsDisplay] ? Stats panel initialized")
	else
		warn("[StatsDisplay] Failed to load stats data:", data)
	end
end)

print("[StatsDisplay] ? Stats panel initialized")