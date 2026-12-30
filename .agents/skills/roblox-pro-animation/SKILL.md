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

## Core Quality Rules (v7 — Mandatory AI/Video Motion First, Anatomical Clamps & Close-Up Playtest Audit)

0. **Mandatory 3-Tier Motion Source Hierarchy (STOP Writing Raw `CFrame.Angles` From Scratch!):**
   - **Tier 1 (Video-to-Animation — Mandatory When Full-Body `.mp4` Exists & `mcp_uploads` Approved):** Copy the clean `.mp4`/`.mov` clip into `e:\boring\mcp_uploads\` and call **`Roblox_Studio:generate_animation_from_video`** to extract real human weight transfer & foot planting into a Roblox `KeyframeSequence`, then post-process in Luau to add exact `KeyframeMarker`s and anime hitstop holds.
   - **Tier 2 (AI R15 Base Motion — Mandatory Default When No `.mp4` / Upload Folder Not Set):** Call **`Roblox_Studio:generate_animation(textPrompt=...)`** (`Roblox_Studio` MCP) FIRST to generate an organic R15 base clip with natural weight shift and foot planting, then post-process its keyframes in Luau (`KeyframeMarker`s, `CubicV2` impact snaps, and anime exaggeration).
   - **Tier 3 (Anatomically-Clamped Procedural R15 Solver — Fallback / Fine-Tuning ONLY):** Only author procedural `CFrame.Angles` from scratch if Tier 1 & Tier 2 are unavailable or fail moderation/generation. Whenever editing or authoring procedural poses, **strictly enforce** the **R15 Joint Sign & Limit Table** + **Cosine Ground-Pinning Math** in [keyframe-builder-template.md](./references/keyframe-builder-template.md):
     - **`Left/RightLowerLeg` (Knees):** Bend **ONLY backward (`-X`, `-130°..0°`)** — never positive `+X`!
     - **`Left/RightLowerArm` (Elbows):** Bend **ONLY forward (`+X`, `0°..+135°`)** — never negative `-X`!
     - **`LowerTorso` / `UpperTorso`:** Clamp twist per joint to `±45°` (`90°` combined) and counter-rotate `Head` so eyes stay locked on target.
     - **Cosine Ground-Pinning (`computeCrouchHipOffset`):** Always lower `LowerTorso.Position.Y` using `-(standing - (upperLen*cos(hipRad) + lowerLen*cos(hipRad*0.85)))` whenever bending legs so feet stay planted on the ground instead of floating or sinking!
   - **Close-Up Character Motion Audit:** Always include a close-up (`dist = 14 studs`) Playtest `video_capture` pass extracted via `ref_tools.ps1 strip` to verify knees, elbows, shoulders, and foot-floor contact separately from wide VFX framing!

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

### 3. Mandatory Live Playtest Video Audit (Zero Edit-Mode Blindness!)
- Never ship an animation based on static Edit-Mode screenshots alone!
- Start a live Playtest (`start_stop_play(is_start=true)`), record the skill in motion with **`Roblox_Studio:video_capture(datamodel_type="Client", is_start=true/false)`**, extract an **8-frame 4×2 motion strip** with `ffmpeg`, and visually inspect EVERY frame via `read_file` for inverted knees/elbows, floating/sinking feet, shoulder clipping, or awkward transitions.
- Fix any awkward pose immediately and re-verify before presenting to the user.
- Confirm zero errors via `get_console_output` (`Roblox_Studio`).

## References
- Ready-to-use Luau R15 & R6 `KeyframeSequence` Builder, `KeyframeMarker` helper & Instant Preview snippet: [keyframe-builder-template.md](./references/keyframe-builder-template.md)
