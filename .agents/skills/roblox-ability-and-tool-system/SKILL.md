---
name: roblox-ability-and-tool-system
description: >-
  Use when building equippable StarterPack Tools, 3D MeshPart weapon handles
  with Grip orientation math, conflict-free skill hotbars, aiming reticles,
  cooldown debounces, or Server-validated ability dispatch in Roblox Studio.
---

# Roblox Ability, Equippable Tool & Hotbar System Skill

Build clean, conflict-free Roblox abilities and equippable `StarterPack` `Tool`s with **sculpted 3D `MeshPart` handles**, **zero hotkey collisions**, **server-authoritative cooldowns**, and **smooth aiming/casting state machines**.

## When to Use
- Turning an ultimate VFX or combat skill into an equippable hotbar item (`StarterPack` `Tool`, select + left-click to cast).
- Adding multiple skills to the same place without `Q`/`E`/`R`/`F` keybind collisions.
- Wiring `Tool.Activated`, aiming reticles, cooldown bars, and `UnreliableRemoteEvent` / `RemoteEvent` dispatch.

---

## Core Ability & Tool Standards

1. **Tool-First vs. Conflict-Free Hotkey Audit:**
   - **Prefer Equippable `StarterPack` `Tool`s (`tool.Activated`)** for showcase ultimates and multi-skill sandboxes — players simply pick the item from their hotbar and left-click, eliminating hotkey collisions (e.g., two skills both binding `R` and fighting over the camera!).
   - If a keyboard shortcut (`Q`, `E`, `R`, `F`) IS requested, **mandatory pre-check**: run `script_grep` on `StarterPlayerScripts` for `Enum.KeyCode` first and never reuse an occupied key.
2. **Sculpted 3D `MeshPart` Tool Handle & Exact `Grip` Math:**
   - Set `tool.CanBeDropped = false`, `tool.RequiresHandle = true`, and on `Handle` (plus any welded decorative parts): `Anchored = false`, `CanCollide = false`, `Massless = true`.
   - Inspect the `MeshPart`'s `Grip` and `Tip` `Attachment`s before setting `GripPos` / `GripForward` / `GripUp`:
     - If the blade runs along **`-Z` (Tip) to `+Z` (Grip)**: set `tool.GripPos = Vector3.new(0, 0, gripZ)`, `tool.GripForward = Vector3.new(0, 1, 0)`, `tool.GripUp = Vector3.new(0, 0, 1)`, `tool.GripRight = Vector3.new(1, 0, 0)` so the blade extends cleanly forward/upward from the hand!
3. **Clean Client-Server Ability Dispatch:**
   - **Inside `Tool` (`LocalScript`):** Listen to `tool.Activated`, enforce a client-side `localDebounce` matching server cooldown, and fire `ReplicatedStorage.Remotes.<AbilityEvent>:FireServer(...)`.
   - **Server (`ServerScriptService`):** Validate `player.Character`, alive `Humanoid`, per-player `os.clock()` cooldown table (cleaned up on `Players.PlayerRemoving`), and distance/target sanity, then broadcast `FireAllClients(player, ...)` (using `UnreliableRemoteEvent` for pure VFX, `RemoteEvent` for gameplay state/damage).
   - **Client Listener (`StarterPlayerScripts`):** Keep the VFX listener separate from the Tool's `Activated` script so **all players** see the caster's VFX, while only `caster == localPlayer` runs the cutscene camera and local lighting!
4. **Ability State Machine (`Idle → Summon → Aim → Cast → Cooldown`):**
   - For aimed skills (e.g., Cruel Sun throw), use `Mouse.Hit` / `workspace:Raycast` clamped to `MAX_RANGE` with a glowing 3D range ring + ground reticle, and always destroy reticle parts on cast, unequip (`tool.Unequipped`), or `Humanoid.Died`.

## Verification Checklist
- Verify the Tool appears in the hotbar on Play, sits naturally in the right hand when equipped, activates cleanly on left-click, respects cooldown, and never triggers any other skill's hotkey.
