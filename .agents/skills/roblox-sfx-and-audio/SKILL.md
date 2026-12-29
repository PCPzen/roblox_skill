---
name: roblox-sfx-and-audio
description: >-
  Use when designing, sourcing, verifying, or wiring 3-layer anime SFX, spatial
  3D Sound instances, SoundGroup mixing/ducking, or KeyframeMarker-synced audio
  in Roblox Studio without broken ContentIds.
---

# Roblox 3-Layer SFX & Spatial Audio Skill

Elevate Roblox VFX, combat, and animations from silent visuals to visceral AAA experiences using **3-Layer Anime Sound Design**, **verified Creator Store Audio IDs**, **3D spatial rolloff**, and **`SoundGroup` mixing/ducking**.

## When to Use
- Adding sound effects to anime ultimates, explosions, sword rains, beam attacks, melee combos, or UI interactions.
- Syncing audio bursts to `AnimationTrack:GetMarkerReachedSignal(markerName)` or multi-act VFX timelines.
- Auditing broken/silent `SoundId`s via `get_console_output`.

---

## Core Audio Architecture Rules

1. **The 3-Layer Anime Skill Audio Formula (Never Use Just 1 Flat Sound!):**
   - **Layer 1 — Charge / Anticipation (`0.0s–Cast`):** Rising energy hum, wind swell, or crystalline chime (`Looped = true` during charge, tween `Volume` & `PlaybackSpeed` upward as power builds).
   - **Layer 2 — Impact / Transient (`Hit / Detonation`):** Punchy sub-bass boom, metallic sword clang, or thunder crack (`Volume = 0.85–1.2`, slight pitch jitter `PlaybackSpeed = 0.92 + math.random() * 0.16` so rapid hits never sound robotic).
   - **Layer 3 — Tail / Aftermath (`1.0s–6.0s`):** Deep rolling thunder, crackling embers, or cosmic reverb drone (`Volume` fades cleanly to `0` before destroying the host `Part`/`Attachment`).
2. **Spatial 3D Sound vs. Global 2D Cutscene Audio:**
   - **World SFX (Impacts, Swords, Explosions):** Parent `Sound` to an anchored world `Attachment` or `BasePart` at the impact position with `RollOffMode = Enum.RollOffMode.InverseTapered`, `RollOffMinDistance = 18`, `RollOffMaxDistance = 260` (scale `MaxDistance` to shockwave radius!).
   - **Local Caster Cutscene / UI SFX:** Parent to `SoundService` (plays 2D in stereo for the local caster only).
3. **`SoundGroup` Mixing & Impact Ducking:**
   - Route sounds into `SoundService.SFXGroup` and `SoundService.MusicGroup` (`SoundGroup`).
   - During a massive Ultimate Impact Frame (`0.08–0.3s`), briefly duck `MusicGroup.Volume` down by `60%` then tween back up so the explosion hits with cinematic weight!
4. **Zero-Broken-Audio Sourcing & Audit Gate:**
   - Search free public audio via `search_asset(assetType="Audio", scope="creator_store", priceFilter="free")` or user inventory.
   - Always verify with `get_console_output` after staging/playing: **zero** `Failed to load sound rbxassetid://...` errors!
   - Never hardcode unverified/guessed Audio IDs from memory.
5. **Memory-Safe One-Shot Playback Helper:**
   - Clone template `Sound`, set `Parent`, call `s:Play()`, and connect `s.Ended:Once(function() s:Destroy() end)` (plus a `task.delay(math.max(s.TimeLength, 4) + 1, ...)` fallback destroy in case the sound is stopped early).

## Verification Checklist
- Confirm `get_console_output` shows **0** `Failed to load sound` warnings.
- Verify charge loops stop cleanly when the skill finishes or the caster dies (`Trove` cleanup).
