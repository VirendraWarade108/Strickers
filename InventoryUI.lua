--[[
    AURA STRIKERS - INVENTORY UI
    VERSION 1.4: Fixed 'I' key zoom using Priority Binding
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")

-- Modules
local AuraConfig = require(ReplicatedStorage.Modules.AuraConfig)

-- Remotes
local EquipAura = ReplicatedStorage.RemoteEvents.EquipAura
local EquipSuccess = ReplicatedStorage.RemoteEvents.EquipSuccess
local EquipError = ReplicatedStorage.RemoteEvents.EquipError
local GetPlayerData = ReplicatedStorage.RemoteFunctions.GetPlayerData

-- Player references
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Player data
local playerInventory = {}
local equippedAuraID = nil

-- -------------------------------------------------------
-- CREATE INVENTORY FRAME
-- -------------------------------------------------------

local inventoryFrame = Instance.new("Frame")
inventoryFrame.Name = "InventoryFrame"
inventoryFrame.Size = UDim2.new(0, 1100, 0, 650)
inventoryFrame.Position = UDim2.new(0.5, -550, 0.5, -325)
inventoryFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
inventoryFrame.BorderSizePixel = 0
inventoryFrame.Visible = false
inventoryFrame.ZIndex = 5
inventoryFrame.Parent = playerGui:WaitForChild("AuraStrikersUI")

local invCorner = Instance.new("UICorner")
invCorner.CornerRadius = UDim.new(0, 15)
invCorner.Parent = inventoryFrame

-- Header
local header = Instance.new("TextLabel")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0.08, 0)
header.Position = UDim2.new(0, 0, 0, 0)
header.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
header.Text = "?? AURA COLLECTION (Press I or ESC to close)"
header.TextColor3 = Color3.fromRGB(255, 255, 255)
header.Font = Enum.Font.GothamBold
header.TextSize = 24
header.Parent = inventoryFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 15)
headerCorner.Parent = header

-- Close button
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 40, 0, 40)
closeButton.Position = UDim2.new(1, -50, 0, 5)
closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeButton.Text = "?"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 24
closeButton.Parent = header

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeButton

-- Scrolling frame for grid
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Name = "ScrollFrame"
scrollFrame.Size = UDim2.new(0.95, 0, 0.88, 0)
scrollFrame.Position = UDim2.new(0.025, 0, 0.1, 0)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 8
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 550)
scrollFrame.Parent = inventoryFrame

-- Grid layout
local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.new(0, 100, 0, 120)
gridLayout.CellPadding = UDim2.new(0, 5, 0, 5)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = scrollFrame

-- -------------------------------------------------------
-- TIER COLORS
-- -------------------------------------------------------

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

-- -------------------------------------------------------
-- CREATE AURA SLOT
-- -------------------------------------------------------

local auraSlots = {}

local function createAuraSlot(auraData, isOwned)
	local slot = Instance.new("Frame")
	slot.Name = "Slot_" .. auraData.ID
	slot.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
	slot.LayoutOrder = auraData.ID

	local slotCorner = Instance.new("UICorner")
	slotCorner.CornerRadius = UDim.new(0, 8)
	slotCorner.Parent = slot

	local border = Instance.new("UIStroke")
	border.Name = "Border"
	border.Color = getTierColor(auraData.Tier)
	border.Thickness = 3
	border.Transparency = isOwned and 0 or 0.7
	border.Parent = slot

	if not isOwned then
		local lockIcon = Instance.new("TextLabel")
		lockIcon.Name = "LockIcon"
		lockIcon.Size = UDim2.new(1, 0, 0.4, 0)
		lockIcon.Position = UDim2.new(0, 0, 0.3, 0)
		lockIcon.BackgroundTransparency = 1
		lockIcon.Text = "??"
		lockIcon.TextSize = 40
		lockIcon.TextTransparency = 0.3
		lockIcon.Parent = slot
	end

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "AuraName"
	nameLabel.Size = UDim2.new(0.9, 0, 0.35, 0)
	nameLabel.Position = UDim2.new(0.05, 0, 0.05, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = auraData.Name
	nameLabel.TextColor3 = isOwned and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(100, 100, 100)
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextSize = 12
	nameLabel.TextScaled = true
	nameLabel.TextWrapped = true
	nameLabel.Parent = slot

	local tierLabel = Instance.new("TextLabel")
	tierLabel.Name = "TierLabel"
	tierLabel.Size = UDim2.new(0.9, 0, 0.18, 0)
	tierLabel.Position = UDim2.new(0.05, 0, 0.42, 0)
	tierLabel.BackgroundTransparency = 1
	tierLabel.Text = auraData.Tier:upper()
	tierLabel.TextColor3 = isOwned and getTierColor(auraData.Tier) or Color3.fromRGB(80, 80, 80)
	tierLabel.Font = Enum.Font.GothamBold
	tierLabel.TextSize = 11
	tierLabel.Parent = slot

	local rarityLabel = Instance.new("TextLabel")
	rarityLabel.Name = "RarityLabel"
	rarityLabel.Size = UDim2.new(0.9, 0, 0.15, 0)
	rarityLabel.Position = UDim2.new(0.05, 0, 0.62, 0)
	rarityLabel.BackgroundTransparency = 1
	rarityLabel.Text = "1 in " .. tostring(auraData.Rarity)
	rarityLabel.TextColor3 = isOwned and Color3.fromRGB(200, 200, 200) or Color3.fromRGB(80, 80, 80)
	rarityLabel.Font = Enum.Font.Gotham
	rarityLabel.TextSize = 9
	rarityLabel.Parent = slot

	if isOwned then
		local equipButton = Instance.new("TextButton")
		equipButton.Name = "EquipButton"
		equipButton.Size = UDim2.new(0.8, 0, 0.18, 0)
		equipButton.Position = UDim2.new(0.1, 0, 0.78, 0)
		equipButton.BackgroundColor3 = Color3.fromRGB(50, 150, 200)
		equipButton.Text = "EQUIP"
		equipButton.TextColor3 = Color3.fromRGB(255, 255, 255)
		equipButton.Font = Enum.Font.GothamBold
		equipButton.TextSize = 10
		equipButton.Parent = slot

		local equipCorner = Instance.new("UICorner")
		equipCorner.CornerRadius = UDim.new(0, 4)
		equipCorner.Parent = equipButton

		equipButton.Activated:Connect(function()
			EquipAura:FireServer(auraData.ID)

			-- Visual feedback
			local tween = TweenService:Create(equipButton, TweenInfo.new(0.1), {
				Size = UDim2.new(0.75, 0, 0.16, 0)
			})
			tween:Play()
			tween.Completed:Wait()
			TweenService:Create(equipButton, TweenInfo.new(0.1), {
				Size = UDim2.new(0.8, 0, 0.18, 0)
			}):Play()
		end)

		slot.equipButton = equipButton
	end

	slot.Parent = scrollFrame
	return slot
end

-- -------------------------------------------------------
-- UPDATE EQUIPPED HIGHLIGHT
-- -------------------------------------------------------

local function updateEquippedHighlight()
	for auraID, slot in pairs(auraSlots) do
		local isEquipped = (auraID == equippedAuraID)
		local border = slot:FindFirstChild("Border")
		local equipButton = slot:FindFirstChild("EquipButton")

		if border then
			if isEquipped then
				border.Thickness = 5

				-- Add glow effect
				if not slot:FindFirstChild("Glow") then
					local glow = Instance.new("ImageLabel")
					glow.Name = "Glow"
					glow.Size = UDim2.new(1.2, 0, 1.2, 0)
					glow.Position = UDim2.new(-0.1, 0, -0.1, 0)
					glow.BackgroundTransparency = 1
					glow.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
					glow.ImageColor3 = border.Color
					glow.ImageTransparency = 0.5
					glow.ZIndex = 0
					glow.Parent = slot
				end

				if equipButton then
					equipButton.Text = "EQUIPPED ?"
					equipButton.BackgroundColor3 = Color3.fromRGB(50, 200, 100)
				end
			else
				border.Thickness = 3

				-- Remove glow
				local glow = slot:FindFirstChild("Glow")
				if glow then glow:Destroy() end

				if equipButton then
					equipButton.Text = "EQUIP"
					equipButton.BackgroundColor3 = Color3.fromRGB(50, 150, 200)
				end
			end
		end
	end
end

-- -------------------------------------------------------
-- POPULATE INVENTORY
-- -------------------------------------------------------

local function populateInventory()
	-- Clear existing slots
	for _, slot in pairs(auraSlots) do
		slot:Destroy()
	end
	auraSlots = {}

	-- Create slots for all 50 auras
	for i = 1, 50 do
		local auraData = AuraConfig:GetAuraByID(i)
		if auraData then
			local isOwned = playerInventory[i] == true
			local slot = createAuraSlot(auraData, isOwned)
			auraSlots[i] = slot
		end
	end

	updateEquippedHighlight()
end

-- -------------------------------------------------------
-- TOGGLE INVENTORY
-- -------------------------------------------------------

local function toggleInventory()
	inventoryFrame.Visible = not inventoryFrame.Visible

	if inventoryFrame.Visible then
		-- Refresh data when opening
		local success, data = pcall(function()
			return GetPlayerData:InvokeServer()
		end)

		if success and data then
			playerInventory = data.Inventory
			equippedAuraID = data.EquippedAura
			populateInventory()
			print("[InventoryUI] ? Inventory opened")
		else
			warn("[InventoryUI] Failed to load inventory data")
		end

		-- Fade in animation
		inventoryFrame.BackgroundTransparency = 1
		TweenService:Create(inventoryFrame, TweenInfo.new(0.2), {
			BackgroundTransparency = 0
		}):Play()
	else
		print("[InventoryUI] Inventory closed")
	end
end

-- -------------------------------------------------------
-- CLOSE BUTTON
-- -------------------------------------------------------

closeButton.Activated:Connect(function()
	inventoryFrame.Visible = false
	print("[InventoryUI] Inventory closed via button")
end)

-- -------------------------------------------------------
-- KEYBOARD SHORTCUTS (FIXED)
-- -------------------------------------------------------

local TOGGLE_ACTION_NAME = "ToggleInventory"
local ZOOM_OVERRIDE_PRIORITY = 3000 -- Higher than default Roblox Camera (which is usually 2000)

local function handleInput(actionName, inputState, inputObject)
	if actionName == TOGGLE_ACTION_NAME then
		if inputState == Enum.UserInputState.Begin then
			toggleInventory()
			print("[InventoryUI] 'I' key pressed - toggling inventory")
		end
		-- RETURN SINK: This stops the input from passing to the Camera Controller
		return Enum.ContextActionResult.Sink
	end
end

-- Bind 'I' with High Priority to override Zoom
ContextActionService:BindActionAtPriority(
	TOGGLE_ACTION_NAME,
	handleInput,
	false,
	ZOOM_OVERRIDE_PRIORITY,
	Enum.KeyCode.I
)

-- Secondary: ESC key to close (Standard priority is fine here)
ContextActionService:BindAction(
	"CloseInventory",
	function(actionName, inputState, inputObject)
		if inputState == Enum.UserInputState.Begin and inventoryFrame.Visible then
			inventoryFrame.Visible = false
			print("[InventoryUI] Inventory closed via ESC")
			return Enum.ContextActionResult.Sink
		end
		return Enum.ContextActionResult.Pass
	end,
	false,
	Enum.KeyCode.Escape
)

-- -------------------------------------------------------
-- LISTEN TO EQUIP SUCCESS/ERROR
-- -------------------------------------------------------

EquipSuccess.OnClientEvent:Connect(function(result)
	equippedAuraID = result.AuraID
	updateEquippedHighlight()
	print(string.format("[InventoryUI] ? Equipped aura: %s", 
		result.AuraData and result.AuraData.Name or "None"))
end)

EquipError.OnClientEvent:Connect(function(errorMsg)
	warn("[InventoryUI] Equip error:", errorMsg)
end)

-- -------------------------------------------------------
-- INITIALIZE (Event-Based Loading)
-- -------------------------------------------------------

task.spawn(function()
	-- Wait for data loaded event
	local DataLoadedEvent = ReplicatedStorage:WaitForChild("PlayerDataLoaded", 10)

	if DataLoadedEvent then
		local dataReady = false
		local connection
		connection = DataLoadedEvent.OnClientEvent:Connect(function()
			dataReady = true
			connection:Disconnect()
		end)

		local waitStart = tick()
		while not dataReady and (tick() - waitStart) < 5 do
			task.wait(0.1)
		end
	end

	-- Load initial data
	local success, data = pcall(function()
		return GetPlayerData:InvokeServer()
	end)

	if success and data then
		playerInventory = data.Inventory
		equippedAuraID = data.EquippedAura
		print("[InventoryUI] ? Loaded inventory data")
	else
		warn("[InventoryUI] Failed to load initial inventory data")
	end
end)

print("[InventoryUI] ? Inventory system initialized (Press 'I' to open, ESC to close)")