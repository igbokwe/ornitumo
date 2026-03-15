# Roblox Swordfight Game

A multiplayer sword-fighting arena game for Roblox Studio.

## Features

- **Click to Slash** – Quick AoE melee attack (25 damage, 0.4s cooldown)
- **Q to Lunge** – Powerful forward dash-strike (50 damage, 1.5s cooldown)
- **Blade Trail** – Visual swing effect on every attack
- **Procedural Arena** – Circular arena with pillars, walls, and 8 spawn points auto-generated at runtime
- **Kill Feed** – Scrolling HUD showing recent eliminations
- **Custom Health Bar** – Color-coded bar (green → yellow → red) at bottom of screen
- **Leaderboard** – Kills / Deaths tracked via Roblox's built-in leaderstats system
- **Server-side hit validation** – Damage is applied server-side; client only sends intent

## Project Structure

```
src/
├── ReplicatedStorage/
│   └── Modules/
│       └── SwordConfig.lua          ← Tune damage, cooldowns, etc.
├── ServerScriptService/
│   ├── GameManager.lua              ← Player setup, leaderboard, respawn
│   └── ArenaBuilder.lua             ← Generates the arena at runtime
├── StarterGui/
│   └── KillFeedGui.lua              ← HUD: health bar + kill feed
└── StarterPack/
    └── Sword/
        ├── init.lua                 ← Structure notes
        ├── SwordServer.lua          ← Server: hit detection & damage
        └── SwordClient.lua          ← Client: input, animations, effects
```

## Setup in Roblox Studio

### 1. Import the scripts

Use **Rojo** (recommended) or copy scripts manually:

#### With Rojo
1. Install [Rojo](https://rojo.space/) VS Code extension and the Studio plugin.
2. Run `rojo serve` in this folder.
3. Click **Connect** in Studio.

#### Manual
Copy each `.lua` file into the matching Roblox service:

| File | Service / Location |
|------|--------------------|
| `SwordConfig.lua` | `ReplicatedStorage > Modules > SwordConfig` (ModuleScript) |
| `GameManager.lua` | `ServerScriptService > GameManager` (Script) |
| `ArenaBuilder.lua` | `ServerScriptService > ArenaBuilder` (Script) |
| `KillFeedGui.lua` | `StarterGui > KillFeedGui` (LocalScript) |
| `SwordServer.lua` | Inside the Sword Tool (Script) |
| `SwordClient.lua` | Inside the Sword Tool (LocalScript) |

### 2. Create the Sword Tool

1. In the Explorer, right-click **StarterPack → Insert Object → Tool**.
2. Name it **Sword**.
3. Insert a **Part** named **Handle** inside the Tool.
   - Optionally add a `SpecialMesh` or swap for a `MeshPart` with a sword asset ID.
4. Add `SwordServer` as a **Script** and `SwordClient` as a **LocalScript** inside the Tool.

### 3. Configure (optional)

Edit `SwordConfig.lua` to tune:

```lua
BaseDamage    = 25   -- slash damage
LungeDamage   = 50   -- lunge damage
SlashCooldown = 0.4  -- seconds between slashes
LungeCooldown = 1.5  -- seconds between lunges
HitRadius     = 5    -- studs, AoE detection radius
```

Replace `Animations.*` asset IDs with your own R15 animation IDs to get custom swing animations.

### 4. Game Settings

- Set **Players.RespawnTime** in `GameManager.lua` (`Config.KillRespawnDelay`, default 3 s).
- The arena is fully procedural — delete `ArenaBuilder.lua` and build your own map in Studio if preferred; just keep the **SpawnLocation** parts.

## Controls

| Input | Action |
|-------|--------|
| Left Click | Slash (25 dmg) |
| Q | Lunge (50 dmg, dash forward) |

## License

MIT — free to use and modify for your Roblox games.
