-- SwordServer.lua  (Script inside the Sword Tool)
-- Handles server-side hit validation and damage application.

local Tool = script.Parent
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Modules.SwordConfig)

-- RemoteEvents created at runtime so both sides share the same objects
local Remotes = ReplicatedStorage:FindFirstChild("SwordRemotes")
if not Remotes then
	Remotes = Instance.new("Folder")
	Remotes.Name = "SwordRemotes"
	Remotes.Parent = ReplicatedStorage
end

local function getOrMakeRemote(class, name)
	local r = Remotes:FindFirstChild(name)
	if not r then
		r = Instance.new(class)
		r.Name = name
		r.Parent = Remotes
	end
	return r
end

local SlashEvent  = getOrMakeRemote("RemoteEvent",    "SlashEvent")
local LungeEvent  = getOrMakeRemote("RemoteEvent",    "LungeEvent")
local KillEvent   = getOrMakeRemote("RemoteEvent",    "KillEvent")   -- broadcast kills

-- Track hit debounce per character to prevent spam damage
local hitDebounce = {}

local function getCharacter(player)
	return player and player.Character
end

local function applyDamage(attacker, victimChar, damage)
	if not victimChar then return end
	local humanoid = victimChar:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	-- Don't hit yourself
	local attackerChar = getCharacter(attacker)
	if attackerChar == victimChar then return end

	-- Debounce: prevent same victim being hit twice in short window
	local debounceKey = tostring(attacker) .. tostring(victimChar)
	if hitDebounce[debounceKey] then return end
	hitDebounce[debounceKey] = true
	task.delay(Config.HitDebounceTime, function()
		hitDebounce[debounceKey] = nil
	end)

	local prevHealth = humanoid.Health
	humanoid:TakeDamage(damage)

	-- Detect kill
	if prevHealth > 0 and humanoid.Health <= 0 then
		local victimPlayer = Players:GetPlayerFromCharacter(victimChar)
		KillEvent:FireAllClients(attacker.Name, victimPlayer and victimPlayer.Name or victimChar.Name)

		-- Signal GameManager with player objects to avoid reverse lookup
		local killSignal = ReplicatedStorage:FindFirstChild("KillSignal")
		if killSignal then
			killSignal:Fire(attacker, victimPlayer)
		end
	end
end

local function getHitCharacters(attacker, origin, radius)
	local results = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= attacker and player.Character then
			local root = player.Character:FindFirstChild("HumanoidRootPart")
			if root and (root.Position - origin).Magnitude <= radius then
				table.insert(results, player.Character)
			end
		end
	end
	return results
end

-- Slash: AoE around attacker's sword position
SlashEvent.OnServerEvent:Connect(function(player, swordTipPosition)
	if typeof(swordTipPosition) ~= "Vector3" then return end
	local char = getCharacter(player)
	if not char then return end

	-- Sanity-check: client-reported tip can't be too far from server root
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	if (swordTipPosition - root.Position).Magnitude > Config.HitRadius * 2 then
		swordTipPosition = root.Position -- fall back to server position
	end

	for _, victimChar in ipairs(getHitCharacters(player, swordTipPosition, Config.HitRadius)) do
		applyDamage(player, victimChar, Config.SlashDamage)
	end
end)

-- Lunge: higher damage, uses character root for hit detection
LungeEvent.OnServerEvent:Connect(function(player)
	local char = getCharacter(player)
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	for _, victimChar in ipairs(getHitCharacters(player, root.Position, Config.HitRadius)) do
		applyDamage(player, victimChar, Config.LungeDamage)
	end
end)
