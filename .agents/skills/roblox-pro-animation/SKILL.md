---
name: roblox-pro-animation
description: >-
  Use when creating, polishing, or previewing ultra-smooth, expressive,
  AAA/anime-quality Roblox character animations (R15 or R6) using procedural
  KeyframeSequence authoring, easing curves, generate_animation, or preparing
  AnimSaves clips compatible with Eclipse Animator and Roblox Clip Editor.
---

# Roblox Pro Animation Skill (Smooth, Expressive & Eclipse Animator Ready)

Author fluid, weighty, anime/AAA-grade animations in Roblox Studio by combining **full-body `KeyframeSequence` Pose authoring**, **12 Principles of Animation**, **`generate_animation`**, and clean **`AnimSaves`** output compatible with **Eclipse Animator** and Roblox's **Animation Clip Editor**.

## When to Use
- Creating combat combos, anime skill casts (e.g., Kamehameha, Megumin chant, sword slashes), dashes, idles, or boss attacks in Roblox Studio.
- Polishing stiff or robotic animations into smooth, expressive motion.
- Generating `KeyframeSequence` clips saved into `Rig.AnimSaves` for further editing/export in **Eclipse Animator** or **Clip Editor**.

---

## Core Quality Rules (Zero "Robotic Arm" Syndrome)

1. **Full-Body Engagement (Never Animate Arms Alone):**
   - Every pose must engage the spine chain (`LowerTorso` dip/rise + hip twist → `UpperTorso` counter-twist/lean → `Head` tracking) and leg weight shift (`UpperLeg`, `LowerLeg`, `Foot`), not just `UpperArm`/`LowerArm`.
2. **Smooth Easing Curves (No Linear Stiffness):**
   - **Never** leave `Pose.EasingStyle` as `Linear` for organic motion.
   - Use **`Cubic` + `InOut`** for smooth wind-ups, idles, and recoveries.
   - Use **`Cubic` or `Exponential` + `Out`** for explosive anime snaps (punches, slashes, beam thrust).
   - Use **`Back` + `Out`** for subtle heroic overshoot and settle.
3. **Anticipation → Action → Impact Hold (Hitstop) → Follow-Through:**
   - **Anticipation (`0.12–0.28s`):** Pull opposite to the attack direction (coil hips, dip `LowerTorso` by `-0.25` to `-0.45` studs, pull shoulders back).
   - **Snappy Action (`0.06–0.14s`):** Fast transition into the peak silhouette (1–2 frames faster than feels intuitive = crisp anime punch!).
   - **Impact Hold / Micro-Tremble (`0.08–0.18s`):** Hold the apex pose with `±1.5°` power tremble so the eye reads the silhouette clearly.
   - **Overlapping Follow-Through:** Offset secondary joints (`LowerArm`, `Hand`, `Head`) by `0.03–0.06s` after `UpperTorso` reaches its peak.
4. **Loop Continuity:**
   - For looping animations (`Idle`, `Walk`, `Run`, `ChargeLoop`), set `kfs.Loop = true` and ensure `t = 0` and `t = duration` share identical `Pose.CFrame` values.

---

## Workflow Steps

### 1. Choose the Right Authoring Method
- **Precision Anime / Stylized Combat / Skill Casts:** Author a `KeyframeSequence` directly in Luau with exact `Pose` hierarchy and `EasingStyle`/`EasingDirection` (see [keyframe-builder-template.md](./references/keyframe-builder-template.md)).
- **Natural Human Locomotion / Emotes:** Load Roblox's built-in `rbx-generate-animation` skill and use `generate_animation`, then polish timing or blend layers.

### 2. Save in Eclipse Animator & Clip Editor Format
- Save every generated `KeyframeSequence` inside:
  - `ReplicatedStorage.Animations.<AnimName>` (for runtime playback), AND
  - `<TargetRig>.AnimSaves.<AnimName>` (so the user can immediately open/load the `KeyframeSequence` inside **Eclipse Animator** or **Roblox Animation Clip Editor** for visual timeline tweaking and publishing).
- Set `kfs.Priority` appropriately (`Enum.AnimationPriority.Action` / `Action2` / `Action3` for skills & attacks, `Idle` / `Movement` for locomotion).

### 3. Instant Live Preview (Zero Upload Required)
- Test animations immediately in Studio Playtest using `KeyframeSequenceProvider:RegisterKeyframeSequence(kfs)` to get a local `rbxassetid://` preview ID, then load onto `Humanoid.Animator:LoadAnimation(anim)` with smooth blend-in (`track:Play(0.12)`).
- Always check `get_console_output` (0 errors) and visually verify the silhouette with `screen_capture` (or `video_capture` if checking motion smoothness).

## References
- Ready-to-use Luau `KeyframeSequence` R15 builder helper & instant preview playback snippet: [keyframe-builder-template.md](./references/keyframe-builder-template.md)
