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

1. **Ban Direct `Motor6D.C0` Tweening (Critical Rig Compatibility Rule!):**
   - **Never** animate character skills by tweening `RightShoulder.C0` / `LeftShoulder.C0` directly — modern R15 rigs throw `property named 'C0' on object 'RightShoulder' is read only` and abort the entire skill.
   - Always author a `KeyframeSequence` and play it via `KeyframeSequenceProvider:RegisterKeyframeSequence(kfs)` + `Humanoid.Animator:LoadAnimation(anim)`.
2. **Full-15-Joint Engagement (Never Animate Upper Body Alone):**
   - **R15 (All 15 Joints):** Engage grounded leg weight transfer (`Left/RightUpperLeg`, `LowerLeg`, `Foot`), deep hip dip & `50–70°` spine coil (`LowerTorso` + `UpperTorso`), **Head Counter-Rotation Lock** (counter-rotate `Head` so eyes stay locked dead-ahead on the target during torso twists), overlapping arm/forearm/hand timing, and **opposite-arm momentum counterbalance**.
   - **R6:** Engage `HumanoidRootPart` → `Torso` tilt/twist + `Head` tracking + `Left Leg` / `Right Leg` stance shift alongside `Left Arm` / `Right Arm`.
3. **Valid `Enum.PoseEasingStyle` Curves (Critical API Rule!):**
   - **Never** leave `Pose.EasingStyle` as `Linear` for organic motion.
   - **Never** pass `Enum.PoseEasingStyle.Exponential` or `Enum.PoseEasingStyle.Back` — those belong to `Enum.EasingStyle` (`TweenService`) and will throw a runtime error on `Pose`!
   - Valid `Enum.PoseEasingStyle` values: **`Cubic`**, **`CubicV2`**, **`Elastic`**, **`Bounce`**, **`Constant`**, **`Linear`**.
   - Use **`Cubic` + `InOut`** for slow majestic wind-ups, living breathing aim loops, idles, and recoveries.
   - Use **`CubicV2` + `Out` / `In`** for explosive anime snaps (punches, slashes, heavy throws) and sharp anticipation coils.
4. **Cinematic Pacing Benchmarks (Never Rush Ultimates!):**
   - **Ultimate Summon / Awakening:** `3.5 – 4.5s` (deliberate, heavy, regal pacing — never rush in `<2s`).
   - **Living Aim / Charge Loop:** `2.0 – 2.5s` (`Loop = true`, breathing `UpperTorso` rise/fall + subtle shoulder/off-hand sway so the caster never looks frozen).
   - **Heavy Throw / Finisher:** `1.5 – 2.0s` (`0.5–0.65s` deep anticipation wind-up → snappy `CubicV2 + Out` release → `0.7–0.9s` weighty follow-through & proud recovery).
   - **Impact Hold / Micro-Tremble (`0.08–0.20s`):** Hold apex pose with `±1.5°` power tremble for silhouette clarity.
5. **Movie Cutscene Camera & Letterbox Director:**
   - Pair dramatic ultimates with **Movie Letterbox Bars** (`ScreenGui`, `IgnoreGuiInset = true`, top/bottom `11%` black frames tweened in/out) and a **4-Cut Scriptable Camera** (`Cut 1: Low-Angle Close-Up FOV 48–54` → `Cut 2: Pull-Back Orbit` → `Cut 3: Elevated Over-The-Shoulder Tactical Aim` → `Cut 4: Wide Detonation FOV 82–88`, scaling `distBack` proportionally to blast radius, e.g. `175` studs for a `270`-stud shockwave).
   - Always guard `Camera.CameraType` with a guaranteed `restoreCamera()` cleanup on completion AND `Humanoid.Died`.
6. **High-Levitation Aerial Cutscene Pattern, Tool Compatibility & `KeyframeMarker` Sync:**
   - For flight skills, anchor `HumanoidRootPart` during the cutscene (`+20–30 studs`, sine hover `math.sin(t * 2.6) * 0.75`) and always restore `hrp.Anchored = false` on completion or death.
   - **Equippable `Tool` Override:** When animating skills triggered by an equippable `StarterPack` `Tool`, set `track.Priority = Enum.AnimationPriority.Action4` so the cast/sword-plant pose cleanly overrides Roblox's default `ToolNone` right-arm hold pose!
   - **Lower-Center Player Framing:** Keep the character's stance readable from behind (`16–22 studs` low-angle) so the player anchors the scale of massive sky VFX.
   - Attach named `KeyframeMarker`s (`SwordPlant`, `SunIgnite`, `SunFullSize`, `ThrowRelease`, `LevitateStart`, `HitStart`, `HitEnd`, `VFX_Burst`) so `roblox-combat-and-hitboxes`, `roblox-sfx-and-audio`, and `roblox-map-and-vfx` sync frame-accurately via `track:GetMarkerReachedSignal(name)`.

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
