-- SwordClient.lua  (LocalScript inside the Sword Tool)
-- Handles input, animations, visual effects, and fires server events.

local Tool = script.Parent
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Modules.SwordConfig)

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local animator = humanoid:WaitForChild("Animator")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Wait for remotes (server-side SwordServer.lua creates them)
local Remotes = ReplicatedStorage:WaitForChild("SwordRemotes", 10)
local SlashEvent = Remotes:WaitForChild("SlashEvent")
local LungeEvent = Remotes:WaitForChild("LungeEvent")

-- Blade handle (expected child of Tool named "Handle")
local handle = Tool:WaitForChild("Handle")

local slashCooldown = false
local lungeCooldown = false
local equipped = false

-- ── Animations ──────────────────────────────────────────────────────────────
local slashAnim, lungeAnim

local function loadAnim(id, name, priority, loop)
	local anim = Instance.new("Animation")
	anim.AnimationId = id ~= "rbxassetid://0" and id or ""
	local track = animator:LoadAnimation(anim)
	track.Priority = priority or Enum.AnimationPriority.Action
	track.Looped = loop or false
	return track
end

-- ── Swing trail effect ───────────────────────────────────────────────────────
local function createTrail()
	-- Attach an Attachment at blade tip if not present
	local tip = handle:FindFirstChild("BladeAttachment")
	if not tip then
		tip = Instance.new("Attachment")
		tip.Name = "BladeAttachment"
		tip.Position = Vector3.new(0, 2.5, 0) -- adjust to your sword mesh
		tip.Parent = handle
	end
	local base = handle:FindFirstChild("HiltAttachment")
	if not base then
		base = Instance.new("Attachment")
		base.Name = "HiltAttachment"
		base.Position = Vector3.new(0, -0.5, 0)
		base.Parent = handle
	end

	local trail = Instance.new("Trail")
	trail.Attachment0 = tip
	trail.Attachment1 = base
	trail.Lifetime = 0.15
	trail.MinLength = 0
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 220, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
	})
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.Parent = handle
	trail.Enabled = false
	return trail
end

local swingTrail = createTrail()

local function flashTrail(duration)
	swingTrail.Enabled = true
	task.delay(duration, function()
		swingTrail.Enabled = false
	end)
end

-- ── Sword tip world position ─────────────────────────────────────────────────
local function getSwordTipPosition()
	local tipAttachment = handle:FindFirstChild("BladeAttachment")
	if tipAttachment then
		return tipAttachment.WorldPosition
	end
	return handle.Position + handle.CFrame.UpVector * 2.5
end

-- ── Slash ────────────────────────────────────────────────────────────────────
local function doSlash()
	if slashCooldown or not equipped then return end
	slashCooldown = true

	flashTrail(0.25)
	if slashAnim then slashAnim:Play() end

	SlashEvent:FireServer(getSwordTipPosition())

	task.delay(Config.SlashCooldown, function()
		slashCooldown = false
	end)
end

-- ── Lunge ────────────────────────────────────────────────────────────────────
local function doLunge()
	if lungeCooldown or not equipped then return end
	lungeCooldown = true

	flashTrail(0.3)
	if lungeAnim then lungeAnim:Play() end

	-- Propel character forward
	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Velocity = rootPart.CFrame.LookVector * Config.LungeSpeed
	bodyVelocity.MaxForce = Vector3.new(1e4, 1e4, 1e4)
	bodyVelocity.Parent = rootPart

	task.delay(Config.LungeDuration, function()
		bodyVelocity:Destroy()
	end)

	LungeEvent:FireServer()

	task.delay(Config.LungeCooldown, function()
		lungeCooldown = false
	end)
end

-- ── Input ────────────────────────────────────────────────────────────────────
Tool.Equipped:Connect(function()
	equipped = true
	character = player.Character
	humanoid = character and character:FindFirstChildOfClass("Humanoid")
	animator = humanoid and humanoid:FindFirstChildOfClass("Animator")

	if animator then
		slashAnim = loadAnim(Config.Animations.Slash, "Slash", Enum.AnimationPriority.Action)
		lungeAnim = loadAnim(Config.Animations.Lunge, "Lunge", Enum.AnimationPriority.Action)
	end
end)

Tool.Unequipped:Connect(function()
	equipped = false
	if slashAnim then slashAnim:Stop() end
	if lungeAnim then lungeAnim:Stop() end
	swingTrail.Enabled = false
end)

Tool.Activated:Connect(doSlash) -- left-click / tap

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if not equipped then return end
	if input.KeyCode == Enum.KeyCode.Q then
		doLunge()
	end
end)
