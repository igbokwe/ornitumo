-- SwordConfig.lua
-- Shared configuration for sword mechanics

local SwordConfig = {
	-- Damage settings
	BaseDamage = 25,
	SlashDamage = 25,
	LungeDamage = 50,

	-- Timing (seconds)
	SlashCooldown = 0.4,
	LungeCooldown = 1.5,
	ToolEquipTime = 0.5,

	-- Lunge
	LungeSpeed = 80,
	LungeDuration = 0.2,

	-- Hit detection
	HitRadius = 5,
	HitDebounceTime = 0.1,

	-- Animation IDs (use your own or keep as 0 for defaults)
	Animations = {
		Slash = "rbxassetid://0",
		Lunge = "rbxassetid://0",
		Idle  = "rbxassetid://0",
	},

	-- Kill reward
	KillRespawnDelay = 3,
}

return SwordConfig
