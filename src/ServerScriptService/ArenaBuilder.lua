-- ArenaBuilder.lua  (Script in ServerScriptService)
-- Procedurally generates a simple circular arena at game start.
-- You can replace this entirely with a hand-built Roblox Studio map.

local Workspace = game:GetService("Workspace")

local ARENA_RADIUS = 60
local WALL_HEIGHT = 15
local WALL_THICKNESS = 4
local PLATFORM_HEIGHT = 0.5
local WALL_SEGMENTS = 24
local PILLAR_COUNT = 8
local PILLAR_HEIGHT = 12
local SPAWN_RADIUS = 20

local function makePart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CastShadow = true
	for k, v in pairs(props) do
		p[k] = v
	end
	p.Parent = Workspace
	return p
end

local function buildArena()
	local arenaFolder = Instance.new("Folder")
	arenaFolder.Name = "Arena"
	arenaFolder.Parent = Workspace

	-- Floor
	local floor = makePart({
		Name = "ArenaFloor",
		Size = Vector3.new(ARENA_RADIUS * 2, PLATFORM_HEIGHT, ARENA_RADIUS * 2),
		Position = Vector3.new(0, -PLATFORM_HEIGHT / 2, 0),
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(80, 80, 90),
		Shape = Enum.PartType.Cylinder, -- cylinders aren't box, so use block + round visually
	})
	-- Override: make it a flat box (cylinders stand upright)
	floor.Shape = Enum.PartType.Block
	floor.Parent = arenaFolder

	-- Circular wall (made from many flat wall segments)
	for i = 1, WALL_SEGMENTS do
		local angle = (i / WALL_SEGMENTS) * math.pi * 2
		local x = math.cos(angle) * ARENA_RADIUS
		local z = math.sin(angle) * ARENA_RADIUS
		local segmentWidth = 2 * math.pi * ARENA_RADIUS / WALL_SEGMENTS + 0.5

		local wall = makePart({
			Name = "Wall_" .. i,
			Size = Vector3.new(WALL_THICKNESS, WALL_HEIGHT, segmentWidth),
			Position = Vector3.new(x, WALL_HEIGHT / 2, z),
			Material = Enum.Material.SmoothPlastic,
			Color = Color3.fromRGB(60, 60, 70),
		})
		wall.CFrame = CFrame.new(Vector3.new(x, WALL_HEIGHT / 2, z))
			* CFrame.Angles(0, angle + math.pi / 2, 0)
		wall.Parent = arenaFolder
	end

	-- Decorative pillars
	for i = 1, PILLAR_COUNT do
		local angle = (i / PILLAR_COUNT) * math.pi * 2
		local r = ARENA_RADIUS * 0.7
		local x = math.cos(angle) * r
		local z = math.sin(angle) * r

		local pillar = makePart({
			Name = "Pillar_" .. i,
			Size = Vector3.new(3, PILLAR_HEIGHT, 3),
			Position = Vector3.new(x, PILLAR_HEIGHT / 2, z),
			Material = Enum.Material.Marble,
			Color = Color3.fromRGB(200, 190, 170),
		})
		pillar.Parent = arenaFolder

		-- Pillar cap
		local cap = makePart({
			Name = "PillarCap_" .. i,
			Size = Vector3.new(4, 1, 4),
			Position = Vector3.new(x, PILLAR_HEIGHT + 0.5, z),
			Material = Enum.Material.Marble,
			Color = Color3.fromRGB(210, 200, 180),
		})
		cap.Parent = arenaFolder
	end

	-- Center platform (raised dais)
	local center = makePart({
		Name = "CenterPlatform",
		Size = Vector3.new(10, 1.5, 10),
		Position = Vector3.new(0, 0.75, 0),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(100, 80, 200),
	})
	center.Parent = arenaFolder

	-- Spawn locations (SpawnLocation parts)
	for i = 1, 8 do
		local angle = (i / 8) * math.pi * 2
		local x = math.cos(angle) * SPAWN_RADIUS
		local z = math.sin(angle) * SPAWN_RADIUS

		local spawn = Instance.new("SpawnLocation")
		spawn.Size = Vector3.new(6, 1, 6)
		spawn.Position = Vector3.new(x, 0.5, z)
		spawn.Anchored = true
		spawn.Neutral = true
		spawn.Duration = 0
		spawn.Material = Enum.Material.SmoothPlastic
		spawn.Color = Color3.fromRGB(0, 170, 255)
		spawn.Name = "SpawnLocation_" .. i
		spawn.Parent = Workspace
	end

	-- Ambient lighting tweaks (set via Lighting service ideally, but we script basics)
	local lighting = game:GetService("Lighting")
	lighting.Ambient = Color3.fromRGB(80, 80, 100)
	lighting.Brightness = 1.5
	lighting.ClockTime = 14
	lighting.FogEnd = 500

	print("[ArenaBuilder] Arena constructed.")
end

buildArena()
