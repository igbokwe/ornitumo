-- GameManager.lua  (Script in ServerScriptService)
-- Manages player spawning, respawning, and scoreboard tracking.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Modules.SwordConfig)

-- Leaderboard (IntValues stored in player object – Roblox standard)
local function setupLeaderboard(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local kills = Instance.new("IntValue")
	kills.Name = "Kills"
	kills.Value = 0
	kills.Parent = leaderstats

	local deaths = Instance.new("IntValue")
	deaths.Name = "Deaths"
	deaths.Value = 0
	deaths.Parent = leaderstats
end

-- Use a BindableEvent so SwordServer can signal GameManager without circular deps
local KillSignal = Instance.new("BindableEvent")
KillSignal.Name = "KillSignal"
KillSignal.Parent = ReplicatedStorage

KillSignal.Event:Connect(function(killer, victim)
	if killer then
		local ls = killer:FindFirstChild("leaderstats")
		if ls and ls:FindFirstChild("Kills") then
			ls.Kills.Value += 1
		end
	end
	if victim then
		local ls = victim:FindFirstChild("leaderstats")
		if ls and ls:FindFirstChild("Deaths") then
			ls.Deaths.Value += 1
		end
	end
end)

-- Respawn: Roblox handles automatic respawn via Players.RespawnTime.
-- We set a custom delay and give the player their sword back on spawn.
Players.RespawnTime = Config.KillRespawnDelay

Players.PlayerAdded:Connect(function(player)
	setupLeaderboard(player)

	player.CharacterAdded:Connect(function(character)
		-- Ensure health is full on spawn (Roblox default, but explicit is safer)
		local humanoid = character:WaitForChild("Humanoid")
		humanoid.MaxHealth = 100
		humanoid.Health = 100

	end)
end)
