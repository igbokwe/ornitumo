-- KillFeedGui.lua  (LocalScript in StarterGui)
-- Displays a scrolling kill feed and a custom health bar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ── Build ScreenGui ──────────────────────────────────────────────────────────
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SwordfightHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = false
screenGui.Parent = playerGui

-- ── Kill Feed ────────────────────────────────────────────────────────────────
local feedFrame = Instance.new("Frame")
feedFrame.Name = "KillFeed"
feedFrame.Size = UDim2.new(0, 320, 0, 200)
feedFrame.Position = UDim2.new(1, -330, 0, 10)
feedFrame.BackgroundTransparency = 1
feedFrame.Parent = screenGui

local feedLayout = Instance.new("UIListLayout")
feedLayout.SortOrder = Enum.SortOrder.LayoutOrder
feedLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
feedLayout.Padding = UDim.new(0, 4)
feedLayout.Parent = feedFrame

local MAX_FEED_ENTRIES = 6
local feedEntries = {}

local function addKillEntry(killerName, victimName)
	-- Remove oldest if over limit
	if #feedEntries >= MAX_FEED_ENTRIES then
		local oldest = table.remove(feedEntries, 1)
		if oldest and oldest.Parent then oldest:Destroy() end
	end

	local isLocalKill = killerName == player.Name
	local isLocalDeath = victimName == player.Name

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 28)
	label.BackgroundColor3 = isLocalKill
		and Color3.fromRGB(0, 80, 0)
		or (isLocalDeath and Color3.fromRGB(120, 0, 0) or Color3.fromRGB(20, 20, 30))
	label.BackgroundTransparency = 0.3
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.Text = ("⚔  %s  eliminated  %s"):format(killerName, victimName)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.BorderSizePixel = 0
	label.LayoutOrder = os.clock() * 1000
	label.Parent = feedFrame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = label

	table.insert(feedEntries, label)

	-- Fade out after 4 seconds
	task.delay(3.5, function()
		if label and label.Parent then
			TweenService:Create(label, TweenInfo.new(0.5), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
			task.delay(0.6, function()
				if label and label.Parent then label:Destroy() end
				local idx = table.find(feedEntries, label)
				if idx then table.remove(feedEntries, idx) end
			end)
		end
	end)
end

-- ── Health Bar ───────────────────────────────────────────────────────────────
local healthBarContainer = Instance.new("Frame")
healthBarContainer.Name = "HealthBarContainer"
healthBarContainer.Size = UDim2.new(0, 300, 0, 28)
healthBarContainer.Position = UDim2.new(0.5, -150, 1, -50)
healthBarContainer.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
healthBarContainer.BackgroundTransparency = 0.3
healthBarContainer.BorderSizePixel = 0
healthBarContainer.Parent = screenGui

local hbCorner = Instance.new("UICorner")
hbCorner.CornerRadius = UDim.new(0, 8)
hbCorner.Parent = healthBarContainer

local healthBar = Instance.new("Frame")
healthBar.Name = "HealthBar"
healthBar.Size = UDim2.new(1, 0, 1, 0)
healthBar.BackgroundColor3 = Color3.fromRGB(50, 200, 80)
healthBar.BorderSizePixel = 0
healthBar.Parent = healthBarContainer

local hbFillCorner = Instance.new("UICorner")
hbFillCorner.CornerRadius = UDim.new(0, 8)
hbFillCorner.Parent = healthBar

local healthLabel = Instance.new("TextLabel")
healthLabel.Size = UDim2.new(1, 0, 1, 0)
healthLabel.BackgroundTransparency = 1
healthLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
healthLabel.Font = Enum.Font.GothamBold
healthLabel.TextSize = 14
healthLabel.Text = "100 / 100"
healthLabel.ZIndex = 2
healthLabel.Parent = healthBarContainer

-- Controls label
local controlsLabel = Instance.new("TextLabel")
controlsLabel.Size = UDim2.new(0, 300, 0, 20)
controlsLabel.Position = UDim2.new(0.5, -150, 1, -24)
controlsLabel.BackgroundTransparency = 1
controlsLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
controlsLabel.Font = Enum.Font.Gotham
controlsLabel.TextSize = 12
controlsLabel.Text = "Click: Slash  |  Q: Lunge"
controlsLabel.Parent = screenGui

-- ── Wire up health tracking ──────────────────────────────────────────────────
local function connectHealth(character)
	local humanoid = character:WaitForChild("Humanoid")

	local function updateBar()
		local pct = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
		TweenService:Create(healthBar, TweenInfo.new(0.15), { Size = UDim2.new(pct, 0, 1, 0) }):Play()
		healthLabel.Text = ("%d / %d"):format(math.ceil(humanoid.Health), humanoid.MaxHealth)

		-- Color shift: green → yellow → red
		local r = math.floor((1 - pct) * 200)
		local g = math.floor(pct * 200)
		healthBar.BackgroundColor3 = Color3.fromRGB(r + 50, g + 50, 50)
	end

	humanoid.HealthChanged:Connect(updateBar)
	updateBar()
end

if player.Character then connectHealth(player.Character) end
player.CharacterAdded:Connect(connectHealth)

-- ── Listen for kill events ───────────────────────────────────────────────────
local Remotes = ReplicatedStorage:WaitForChild("SwordRemotes", 15)
if Remotes then
	local KillEvent = Remotes:WaitForChild("KillEvent", 15)
	if KillEvent then
		KillEvent.OnClientEvent:Connect(function(killerName, victimName)
			addKillEntry(killerName, victimName)
		end)
	end
end
