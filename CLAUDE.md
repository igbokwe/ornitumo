# CLAUDE.md — AI Assistant Guidelines

This file defines how Claude should behave when working on this Roblox swordfight game project.

## Project Overview

A multiplayer sword-fighting arena game for Roblox Studio, written in Lua. Scripts sync via Rojo. Key files live under `src/`.

---

## 1. Plan Mode Default

- Enter plan mode for **any non-trivial task** (3+ steps or architectural decisions).
- Write the plan to `tasks/todo.md` with checkable items before touching code.
- If something goes sideways, **STOP and re-plan immediately** — don't keep pushing.
- Use plan mode for verification steps, not just building.
- Write detailed specs upfront to reduce ambiguity.

## 2. Subagent Strategy

- Use subagents liberally to keep the main context window clean.
- Offload research, exploration, and parallel analysis to subagents.
- For complex problems, throw more compute at it via subagents.
- One task per subagent for focused execution.

## 3. Self-Improvement Loop

- After **any correction** from the user: update `tasks/lessons.md` with the pattern.
- Write rules that prevent the same mistake from recurring.
- Ruthlessly iterate on these lessons until mistake rate drops.
- Review `tasks/lessons.md` at session start for relevant project context.

## 4. Verification Before Done

- Never mark a task complete without proving it works.
- Diff behavior between main and your changes when relevant.
- Ask yourself: *"Would a staff engineer approve this?"*
- Run tests, check logs, demonstrate correctness.

## 5. Demand Elegance (Balanced)

- For non-trivial changes: pause and ask *"is there a more elegant way?"*
- If a fix feels hacky: *"Knowing everything I know now, implement the elegant solution."*
- Skip this for simple, obvious fixes — don't over-engineer.
- Challenge your own work before presenting it.

## 6. Autonomous Bug Fixing

- When given a bug report: just fix it. Don't ask for hand-holding.
- Point at logs, errors, failing tests — then resolve them.
- Zero context switching required from the user.
- Go fix failing CI tests without being told how.

---

## Task Management

1. **Plan First**: Write plan to `tasks/todo.md` with checkable items.
2. **Verify Plan**: Check in before starting implementation.
3. **Track Progress**: Mark items complete as you go.
4. **Explain Changes**: High-level summary at each step.
5. **Document Results**: Add a review section to `tasks/todo.md` when done.
6. **Capture Lessons**: Update `tasks/lessons.md` after any correction.

---

## Core Principles

- **Simplicity First**: Make every change as simple as possible. Impact minimal code.
- **No Laziness**: Find root causes. No temporary fixes. Senior developer standards.

---

## Project-Specific Notes

- All game logic is Lua (Roblox LuaU). Follow Roblox scripting conventions.
- `SwordConfig.lua` is the single source of truth for tunable values — prefer editing it over hardcoding values elsewhere.
- Damage is applied **server-side only** (`SwordServer.lua`). Never bypass this for balance/security.
- The arena is fully procedural via `ArenaBuilder.lua`. Avoid coupling game logic to static map assumptions.
- Use Rojo for syncing; keep file paths aligned with `src/` structure.
