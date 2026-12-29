---
name: roblox-lighting-and-atmosphere
description: >-
  Use when configuring Roblox Lighting, Atmosphere, BloomEffect,
  ColorCorrectionEffect, eye-comfort exposure ceilings, Domain Expansion sky
  transitions, or leak-free lighting save/restore stacks in Roblox Studio.
---

# Roblox Lighting, Eye-Comfort Exposure & Domain Atmosphere Skill

Craft dramatic, high-contrast Roblox lighting and Domain Expansion sky transitions that look **rich, crisp, and cinema-grade** while **never blinding the player** and **always restoring the original map lighting 100% cleanly**.

## When to Use
- Tuning `Lighting`, `Atmosphere`, `BloomEffect`, `ColorCorrectionEffect`, and `PointLight` budgets for VFX or maps.
- Creating temporary Domain Expansion skies (Dark Storm Night, Blood-Crimson Apocalypse, Cosmic Galaxy Void).
- Fixing over-bright white-out scenes or lighting/tint that stays stuck after a skill ends.

---

## Core Lighting & Eye-Comfort Rules

1. **Eye-Comfort Exposure Ceiling (Mandatory Anti-Glare Budget!):**
   - Never stack high `BloomEffect.Intensity` + ultra-bright `PointLight`s + `LightEmission = 1` simultaneously — it causes harsh white-out and eye strain!
   - **Strict Ceilings:**
     - **Sustained `BloomEffect.Intensity`:** `0.40 – 0.75` (brief impact flash `<= 1.15` for `<0.12s` only, never sustained `1.5–3.4`!).
     - **`BloomEffect.Threshold`:** `0.95 – 1.25` (so only true hot cores bloom, not the entire baseplate!).
     - **`PointLight.Brightness`:** `3 – 8` (never `16–20` on ground/vortex lights, which blows out the floor texture!).
     - **`ColorCorrectionEffect.Brightness`:** Keep between `-0.18` and `+0.10` during normal VFX playback (only drop to `-0.98` for `<0.7s` intentional pitch-black silhouette blackouts).
2. **Session-Owned Post-Processing & Safe State Restore Stack:**
   - **Never** permanently mutate shared `Lighting` properties without saving `origClock`, `origBright`, `origAtmColor`, `origAtmDecay`, `origAtmDensity`, `origAtmHaze`, and `createdAtm`.
   - Always spawn **session-owned temporary** `ColorCorrectionEffect` and `BloomEffect` instances (`Enabled = isLocalCaster`), track every lighting `Tween` in `activeTweens`, and on cleanup (`end` OR `Humanoid.Died`):
     1. Cancel all `activeTweens` (`pcall(function() tw:Cancel() end)`).
     2. Smoothly tween `Lighting` & `Atmosphere` back to saved originals (and destroy `atm` if `createdAtm`).
     3. Fade temporary `CC` & `Bloom` to `0` and **`:Destroy()` them** so zero orphan effects ever remain in `Lighting`.
3. **Proven Domain Expansion Atmosphere Presets:**
   - **Dark Storm Night (Sword Rain / Dragon):** `ClockTime = 0`, `Brightness = 0.55`, `Atmosphere.Color = RGB(26, 40, 76)`, `Decay = RGB(10, 14, 28)`, `Density = 0.36`, `Haze = 2.6`.
   - **Apocalyptic Blood-Crimson (Cruel Sun Detonation):** `Atmosphere.Color = RGB(165, 20, 12)`, `Decay = RGB(58, 6, 6)`, `Density = 0.44`, `Haze = 6.5`, `CC.TintColor = RGB(255, 128, 95)`.
   - **Deep Cosmic Void (Spiral Galaxy Domain):** `ClockTime = 0`, `Brightness = 0.4`, `Atmosphere.Color = RGB(18, 12, 42)`, `Decay = RGB(6, 4, 18)`, `Density = 0.28`, `Haze = 1.8`, `Bloom.Intensity = 0.68`.

## Verification Checklist
- Visually verify with `screen_capture` that floor tiles and dark silhouettes remain crisp and readable (zero blown-out white floor!).
- Confirm `Lighting` has **zero** leftover temporary `ColorCorrectionEffect` / `BloomEffect` after the skill finishes.
