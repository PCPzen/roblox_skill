---
name: roblox-architecture-and-netcode
description: >-
  Use when designing or refactoring Roblox game architecture, --!strict Luau
  modules, Client-Server security, RemoteEvent / UnreliableRemoteEvent
  protocols, DataStore persistence, or memory-leak-free lifecycle management.
---

# Roblox Game Architecture, Netcode & Anti-Exploit Skill

Design clean, scalable, exploit-resistant Roblox systems using **`--!strict` Luau**, **Server Authority**, proper **Remote selection**, and deterministic **cleanup** to eliminate memory leaks and spaghetti scripts.

## When to Use
- Setting up a new Roblox game folder structure (`ServerScriptService`, `ReplicatedStorage`, `StarterPlayerScripts`).
- Writing `RemoteEvent` / `UnreliableRemoteEvent` networking or server-side validation.
- Fixing memory leaks (`RBXScriptConnection` / orphan instances), race conditions, or DataStore data-loss bugs.

---

## Core Architecture Standards

1. **Standard Service Layout:**
   - `ServerScriptService/Services/` — Authoritative server `ModuleScript`s + single `ServerBootstrap.server.luau`.
   - `ReplicatedStorage/Shared/` — Shared constants, types, math/utility modules (`Config`, `Types`, `Net`).
   - `ReplicatedStorage/Remotes/` — All `RemoteEvent`, `UnreliableRemoteEvent`, and `RemoteFunction` instances created cleanly by the server.
   - `StarterPlayer/StarterPlayerScripts/Controllers/` — Client `ModuleScript`s (UI, VFX, Input, Camera) + single `ClientBootstrap.client.luau`.
2. **`--!strict` Luau & Modern Task Library:**
   - Start every new script/module with `--!strict` and explicit function parameter/return types.
   - Always use `task.wait()`, `task.spawn()`, `task.delay()`, `task.defer()`, `task.cancel()`. Never use legacy `wait()`, `spawn()`, `delay()`, or `Instance.new(className, parent)`.
3. **Zero Trust Client-Server Security (Server Authority):**
   - Treat **every** argument arriving on `RemoteEvent.OnServerEvent` as untrusted user input.
   - Always validate: `typeof(arg)`, numeric finite range (`arg == arg and math.abs(arg) < math.huge` to block `NaN`/`inf`), rate limits/cooldowns per `player`, alive/stun state, and world distance.
   - **Never** let the client pass damage amounts, currency deltas, or arbitrary item IDs directly.
4. **Right Remote for the Job:**
   - `RemoteEvent`: Reliable gameplay state (attack request, purchase, inventory update, quest progress).
   - `UnreliableRemoteEvent`: High-frequency or purely cosmetic signals (VFX bursts, footstep sounds, custom movement replication, camera shake) where dropping a stale packet is better than stalling TCP.
   - `RemoteFunction`: Avoid `InvokeClient` on the server (an exploiter can yield forever and hang the server thread).
5. **Bulletproof Session Cleanup (Trove + Active-Tween Cancel + `Humanoid.Died`):**
   - Track every `RBXScriptConnection`, active `Tween`, spawned `thread`, and temporary `Instance` (including session-owned `ColorCorrectionEffect` / `BloomEffect`) inside a per-session `Trove` / `cleanup()` function.
   - On completion, `Players.PlayerRemoving`, or **`Humanoid.Died`**: cancel all active `Tween`s (`pcall(function() tw:Cancel() end)`) BEFORE restoring `CameraType = Enum.CameraType.Custom`, `CameraSubject = hum`, `FieldOfView`, and `Lighting`/`Atmosphere`, then destroy temporary post-processing effects so the screen NEVER freezes or stays tinted.
   - **Modular Split Rule:** Keep each skill/system modular (`Orchestrator` + per-Act or per-Subsystem `--!strict` `ModuleScript`s under `~250–350` lines each) instead of 900-line monoliths.

---

## Workflow Steps

1. **Inspect Existing Hierarchy:** Use `search_game_tree` / `script_search` (`Roblox_Studio`) before creating new folders or remotes.
2. **Apply Architecture Patterns:** Use the `--!strict` Remote Validator, Cleanup/Trove helper, and DataStore `UpdateAsync` template in [architecture-patterns.md](./references/architecture-patterns.md).
3. **Verify APIs & Types:** Look up unfamiliar Engine APIs via `get_roblox_docs` (`roblox-studio`) or `skill(skill_name="rbx-docs-search", studio_id=...)` (`Roblox_Studio`).
4. **Verify Runtime Safety:** Run `get_console_output` (`Roblox_Studio`) or `multiplayer_playtest` + `get_runtime_logs` (`roblox-studio`) to verify zero warnings/errors and clean player leave cleanup.

## References
- Server Remote Validator, Lightweight Cleanup/Trove Class & Safe DataStore Pattern: [architecture-patterns.md](./references/architecture-patterns.md)
