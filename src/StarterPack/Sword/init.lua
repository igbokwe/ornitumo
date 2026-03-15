-- init.lua  (placed inside the Sword Tool as a plain Script)
-- This file documents the Tool's expected structure. Actual logic lives in
-- SwordServer (Script) and SwordClient (LocalScript).

--[[
  Sword (Tool)
  ├── Handle         (Part – the physical sword mesh/model)
  │   └── SpecialMesh or MeshPart with your sword asset
  ├── SwordServer    (Script)      – server-side hit detection & damage
  └── SwordClient    (LocalScript) – input, animations, effects
]]
