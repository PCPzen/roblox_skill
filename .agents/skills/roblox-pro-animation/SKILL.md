---
name: roblox-pro-animation
description: >-
  Use when creating, polishing, or previewing ultra-smooth, expressive,
  AAA/anime-quality Roblox character animations (R15 or R6) using procedural
  KeyframeSequence authoring, easing curves, KeyframeMarkers, or preparing
  AnimSaves clips compatible with Eclipse Animator and Roblox Clip Editor.
---

# Roblox Pro Animation Skill (Smooth, Expressive & Eclipse Animator Ready)

Author fluid, weighty, anime/AAA-grade animations in Roblox Studio by combining **full-body `KeyframeSequence` Pose authoring (R15 & R6)**, **12 Principles of Animation**, **High-Levitation Aerial Cutscenes**, **`KeyframeMarker` combat/VFX events**, and clean **`AnimSaves`** output compatible with **Eclipse Animator** and Roblox's **Animation Clip Editor**.

## When to Use
- Creating combat combos, anime skill casts (e.g., Giant Rasengan, beam attacks, sword slashes, dashes), aerial levitation cutscenes, idles, or boss attacks in Roblox Studio.
- Polishing stiff or robotic animations into smooth, expressive motion.
- Generating `KeyframeSequence` clips with `KeyframeMarker` events saved into `Rig.AnimSaves` for editing/export in **Eclipse Animator** or **Clip Editor**.

---

## Core Quality Rules (Zero "Robotic Arm" Syndrome)

1. **Full-Body Engagement (Never Animate Arms Alone):**
   - **R15:** Engage the full spine chain (`LowerTorso` dip/rise + hip twist → `UpperTorso` counter-twist/lean → `Head` tracking) and leg weight shift (`UpperLeg`, `LowerLeg`, `Foot`).
   - **R6:** Engage `HumanoidRootPart` → `Torso` tilt/twist + `Head` tracking + `Left Leg` / `Right Leg` stance shift alongside `Left Arm` / `Right Arm`.
2. **Valid `Enum.PoseEasingStyle` Curves (Critical API Rule!):**
   - **Never** leave `Pose.EasingStyle` as `Linear` for organic motion.
   - **Never** pass `Enum.PoseEasingStyle.Exponential` or `Enum.PoseEasingStyle.Back` — those belong to `Enum.EasingStyle` (`TweenService`) and will throw a runtime error on `Pose`!
   - Valid `Enum.PoseEasingStyle` values: **`Cubic`**, **`CubicV2`**, **`Elastic`**, **`Bounce`**, **`Constant`**, **`Linear`**.
   - Use **`Cubic` + `InOut`** for smooth wind-ups, levitation hovers, idles, and recoveries.
   - Use **`CubicV2` + `Out` / `In`** for explosive anime snaps (punches, slashes, overhead raises) and sharp anticipation coils.
   - Use **`Elastic` + `Out`** sparingly for stylized overshoot.
3. **Anticipation → Action → Impact Hold (Hitstop) → Follow-Through:**
   - **Anticipation (`0.12–0.35s`):** Coil opposite to the attack direction (dip `LowerTorso`/`Torso`, pull shoulders back). For dramatic anime ultimates, give creation phases `3.5–4.5s` of deliberate pacing rather than rushing in `<2s`.
   - **Snappy Action (`0.06–0.14s`):** Fast transition into the peak silhouette (`CubicV2 + Out`).
   - **Impact Hold / Micro-Tremble (`0.08–0.20s`):** Hold the apex pose with `±1.5°` power tremble so the eye reads the silhouette clearly.
   - **Overlapping Follow-Through:** Offset secondary joints (`LowerArm`, `Hand`, `Head`) by `0.03–0.06s` after the torso reaches its peak.
4. **High-Levitation Aerial Cutscene Pattern:**
   - For god-tier/anime flight skills, anchor `HumanoidRootPart` (`hrp.Anchored = true`) during the cutscene & aerial aim phase to lift smoothly `+20–30 studs` with a gentle sine hover bob (`math.sin(t * 2.6) * 0.75`), pose one knee bent and one leg trailing downward, and pair with a wide camera pan (`camRadius = orbDiameter * 1.6 + 6`) so both the character and any overhead VFX fit in frame. Always restore `hrp.Anchored = false` on completion or death.
5. **Loop Continuity & `KeyframeMarker` Sync:**
   - For looping animations (`Idle`, `Walk`, `Run`, `AimHold`), set `kfs.Loop = true` with identical `t = 0` and `t = duration` poses.
   - Attach named `KeyframeMarker`s (`LevitateStart`, `KarmaFlare`, `ChargeStart`, `MaxExpand`, `Release`, `HitStart`, `HitEnd`, `VFX_Burst`) so `roblox-combat-and-hitboxes` and `roblox-map-and-vfx` sync frame-accurately via `track:GetMarkerReachedSignal(name)`.

---

## Workflow Steps

### 1. Author Full-Body `KeyframeSequence` (R15 or R6)
- Use the R15/R6 builder helper and `addMarker` utility in [keyframe-builder-template.md](./references/keyframe-builder-template.md).
- Wrap Studio authoring scripts in `ChangeHistoryService:TryBeginRecording()` / `FinishRecording()` so the user can undo cleanly.

### 2. Save in Eclipse Animator & Clip Editor Format
- Save every generated `KeyframeSequence` inside:
  - `ReplicatedStorage.Animations.<AnimName>` (for runtime playback), AND
  - `<TargetRig>.AnimSaves.<AnimName>` (so the user can immediately open/load the `KeyframeSequence` inside **Eclipse Animator** or **Roblox Animation Clip Editor** for visual timeline tweaking and publishing).
- Set `kfs.Priority` appropriately (`Enum.AnimationPriority.Action` / `Action2` / `Action3` / `Action4` for skills & cutscenes, `Idle` / `Movement` for locomotion).

### 3. Instant Live Preview & Motion Verification
- Test animations immediately in Studio Playtest using `KeyframeSequenceProvider:RegisterKeyframeSequence(kfs)` to get a local preview ID, load onto `Humanoid.Animator:LoadAnimation(anim)` with smooth blend-in (`track:Play(0.12)`), and avoid ambiguous Luau syntax (assign track to a local variable before calling `:Play()`).
- Confirm zero errors via `get_console_output` (`Roblox_Studio`) or `get_runtime_logs` (`roblox-studio`).
- Verify silhouette with `screen_capture` (`Roblox_Studio`) and motion fluidity with `capture_video` (`roblox-studio`, `action="record"` or `"storyboard"`).

## References
- Ready-to-use Luau R15 & R6 `KeyframeSequence` Builder, `KeyframeMarker` helper & Instant Preview snippet: [keyframe-builder-template.md](./references/keyframe-builder-template.md)
