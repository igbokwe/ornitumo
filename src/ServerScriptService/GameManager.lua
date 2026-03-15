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

-- Wait for remotes folder (created by SwordServer when first sword loads)
local function getRemotes()
	local r = ReplicatedStorage:FindFirstChild("SwordRemotes")
	if not r then
		r = Instance.new("Folder")
		r.Name = "SwordRemotes"
		r.Parent = ReplicatedStorage
	end
	return r
end

local Remotes = getRemotes()

-- KillEvent is broadcast by SwordServer; listen here to update scores
local function waitForKillEvent()
	local ke = Remotes:WaitForChild("KillEvent", 30)
	if not ke then return end

	ke.OnServerEvent:Connect(function() end) -- server-side stub (clients fire AllClients)
	-- Actually KillEvent is FireAllClients from SwordServer, so we listen differently:
	-- SwordServer fires FireAllClients; GameManager listens via BindableEvent bridge.
end

-- Use a BindableEvent so SwordServer can signal GameManager without circular deps
local KillSignal = Instance.new("BindableEvent")
KillSignal.Name = "KillSignal"
KillSignal.Parent = ReplicatedStorage

KillSignal.Event:Connect(function(killerName, victimName)
	local killer = Players:FindFirstChild(killerName)
	local victim = Players:FindFirstChild(victimName)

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

		humanoid.Died:Connect(function()
			-- Stats are updated via KillSignal from SwordServer
		end)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	-- Clean up if needed
end)
