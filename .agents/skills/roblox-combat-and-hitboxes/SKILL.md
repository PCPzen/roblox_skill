---
name: roblox-combat-and-hitboxes
description: >-
  Use when building Roblox melee, skill, or boss combat systems that connect
  KeyframeMarker animations, Spatial Query hitboxes (GetPartBoundsInBox /
  Shapecast), server-authoritative damage validation, modern LinearVelocity
  knockback, hitstop, and client-side VFX / camera shake.
---

# Roblox Combat, Hitboxes & Anime Skill Sync Skill

Build crisp, responsive, exploit-resistant combat systems that bridge `roblox-pro-animation` (`KeyframeMarker` events) and `roblox-map-and-vfx` (Client-side 5-layer Hybrid VFX) using modern Roblox Spatial Queries and physics constraints.

## When to Use
- Implementing M1 melee combos, sword slashes, AoE bursts, dashes, or boss attacks.
- Replacing laggy/unreliable `.Touched` hitboxes or deprecated `BodyVelocity` knockback.
- Syncing animation frames (`HitStart` / `VFX_Burst`) with damage windows, hitstop, and camera shake.

---

## Core Combat Standards

1. **Spatial Queries Over `.Touched`:**
   - **Never** use `.Touched` for melee/skill hit detection.
   - Use `workspace:GetPartBoundsInBox(cframe, size, overlapParams)` for AoE/melee boxes, `workspace:GetPartBoundsInRadius` for radial explosions, and `workspace:Shapecast` for fast projectiles or swept sword arcs.
   - Always pass `OverlapParams` / `RaycastParams` with `FilterType = Enum.RaycastFilterType.Exclude` excluding the attacker's character and VFX folders, and deduplicate hit targets per swing (`hitSet[character] = true`).
2. **Server-Authoritative Damage & Anti-Exploit Validation:**
   - Client plays immediate local anticipation/swing feedback, then fires a `RemoteEvent` to request the attack.
   - Server validates **cooldown, stun/alive state, stamina, and distance/cone** before applying damage or knockback.
3. **Modern Physics Knockback (Zero Deprecated BodyMovers):**
   - **Never** use `BodyVelocity`, `BodyForce`, or `BodyGyro`.
   - Use `LinearVelocity` attached to an `Attachment` on `HumanoidRootPart` (`ForceLimitMode = Enum.ForceLimitMode.PerAxis` or `Magnitude`, cleaned up after `0.15–0.30s`).
4. **Anime Game Feel (Hitstop + Camera Shake + Client VFX):**
   - **Hitstop (Impact Freeze):** Briefly pause `AnimationTrack:AdjustSpeed(0)` for `0.04–0.08s` on impact, then restore speed to `1`.
   - **VFX & Camera Shake:** Server fires `UnreliableRemoteEvent` (`VFXSignal`) to Clients on confirmed hit; Clients trigger `playHybridVFX` and a short decaying camera shake.

---

## Workflow Steps

1. **Bind Animation Markers:** Ensure the attack `KeyframeSequence` has `HitStart`, `HitEnd`, and `VFX_Burst` markers (`roblox-pro-animation`).
2. **Author Server Hitbox & Damage Module:** Implement server-side cooldowns, Spatial Query hit detection, hit deduplication, and `LinearVelocity` knockback (see [combat-system-template.md](./references/combat-system-template.md)).
3. **Wire Client Feedback:** Connect `UnreliableRemoteEvent` to client-side Hybrid VFX, impact SFX, and trauma-based camera shake.
4. **Verify Combat Feel:**
   - Run `solo_playtest` or `multiplayer_playtest` (`roblox-studio` MCP) to test client-server hit registration.
   - Record a combat clip with `capture_video(action="record")` to verify hitstop, knockback arc, and VFX sync.
   - Check `get_console_output` / `get_runtime_logs` for zero errors.

## References
- Spatial Query Hitbox, Server Validation, `LinearVelocity` Knockback & Hitstop/Camera Shake templates: [combat-system-template.md](./references/combat-system-template.md)
