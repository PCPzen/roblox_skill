---
name: roblox-studio-squad
description: >-
  Master v7 Hub-and-Spoke Team Orchestration skill for building AAA Ref-accurate
  Roblox VFX, Animations, and Maps using 5 stateless specialist subagents, a
  hard Single-Writer Roblox_Studio MCP Bus, Single-Source-of-Truth .luau files
  in e:\boring\roblox_src\, and zero-praise Adversarial Judge verification.
---

# Roblox Studio Squad Skill (v7 — Specialist Team + Single-Writer MCP Bus)

Orchestrate complex Roblox VFX, Animation, and Map builds with a **5-role Specialist Squad** while strictly enforcing a **Single-Writer MCP Lock** on `Roblox_Studio` so parallel workers NEVER collide on `Play/Edit` state, `CurrentCamera`, or `ChangeHistoryService`.

## When to Use
- Building or reworking multi-act anime ultimates (e.g., `Celestial Sword Dragon`, `Howitzer Impact`, `Megumin Explosion`) where 1-to-1 Reference accuracy (`>= 8.5 / 10`) is required.
- Building full Roblox maps + custom VFX/Animations where parallel analysis, asset prep, coding, and adversarial visual QA dramatically improve speed and fidelity.

---

## Core Architecture Laws (Non-Negotiable)

1. **Single-Writer MCP Bus (Hard Permission Enforcement):**
   - **ONLY the Main Agent (`Studio Director`)** may call `Roblox_Studio` MCP tools (`execute_luau`, `generate_mesh`, `generate_animation`, `generate_animation_from_video`, `upload_image`, `screen_capture`, `start_stop_play`, `video_capture`).
   - All Specialist Subagents MUST be defined with **`EnableMCPTools = false`** so Studio collisions are physically impossible.
2. **Stateless File-Based Workers (`e:\boring\roblox_src\`):**
   - Workers persist all Luau code to `e:\boring\roblox_src\<ProjectName>\<ModuleName>.luau` and specs to `<ArtifactDir>/`. If the host restarts, zero work is lost.
3. **Single-Source-of-Truth Lab-to-Live Rule (Zero Spec Downgrade!):**
   - Every Act MUST be authored as a reusable module `ActX.luau` exporting `Render(center, t)` / `Play(...)`.
   - `Workspace._VFX_Lab` MUST call the **exact same `ActX` module** used in live Playtest — **never** write a high-detail lab script and then downgrade it in the live Orchestrator!
4. **Act-by-Act Lock & Adversarial Judge Gate (`>= 8.5 / 10`):**
   - Build, stage, capture, `ref_tools.ps1 hstack`, and pass `ref-match-judge` (`>= 8.5 / 10`) **one Act at a time** before moving to the next Act.

---

## The 5 Specialist Squad Roles

| Role (`define_subagent` Name) | Tool Permissions | Primary Responsibility | Output Artifact |
| :--- | :--- | :--- | :--- |
| **1. `ref-analyst`** | `Write=true, MCP=false` | Runs `e:\boring\.agents\scripts\ref_tools.ps1` (`contact`, `crop-ref`) to extract 12–20 frames, measures **Scale Ratios** (vs. `5.5`-stud character), Hex Palette, **Screen-Fill %**, and **FOV `camDist` math**. | `<ArtifactDir>/ref_spec.md` + cropped Ref PNGs |
| **2. `asset-crafter`** | `image-generator` / Optional `blender_blender` | Generates stylized Cel-Shaded Flipbooks via `image-generator` + strips chroma-key background to **true RGBA PNG** via `ref_tools.ps1 alpha-key` (ready for `upload_image`). When Blender is connected, authors UV-ordered VFX meshes & Low-Poly map assets via `roblox-lowpoly-blender`. | Transparent `.png` sprites, `.mp4` in `e:\boring\mcp_uploads\`, or `.fbx`/`.glb` |
| **3. `vfx-engineer`** | `Write=true, MCP=false` | Authors `--!strict` Single-Source-of-Truth `Act1..N.luau` modules using **Anti-Robot Multi-Shell Math** (zero 1D bedspring coils, zero dot-rings, zero firework starbursts) & Eye-Comfort contrast (`Bloom <= 0.30`). | `e:\boring\roblox_src\<Skill>\ActX.luau` |
| **4. `anim-camera-director`** | `Write=true, MCP=false` | Prepares Tier 1 (`generate_animation_from_video` via `e:\boring\mcp_uploads\`) or Tier 2 (`generate_animation`) motion specs + `KeyframeMarker` post-processor + Anatomically-Clamped R15 fallback (`clampedAngles`, `computeCrouchHipOffset`) + FOV Camera tracks. | `e:\boring\roblox_src\<Skill>\AnimAndCam.luau` |
| **5. `ref-match-judge`** | `Write=false, MCP=false` *(Read-Only)* | Brutal, **zero-praise** Adversarial Visual Critic. Reads `[REF | OURS]` Diff PNGs (and Playtest Strips), scores 5 dimensions (`0–2` each = `0–10`), fails anything `< 8.5 / 10`, and returns exact numeric Luau fixes. | Structured Score & Numeric Fix List |

---

## Standard 5-Stage Squad Execution Flow

1. **Stage 1 — Parallel Ref & Asset Prep:**
   - Main Agent calls `list_roblox_studios` + `get_studio_state` (Mode Guard).
   - Launch `ref-analyst` (extracts Contact Sheet + cropped Act Ref PNGs + Quantitative Spec) and `asset-crafter` (prepares custom sprites / `mcp_uploads` / optional Blender UV meshes) in parallel.
2. **Stage 2 — Parallel Specialist Authoring:**
   - Launch `vfx-engineer` (writes `ActX.luau` into `e:\boring\roblox_src\<Skill>\`) and `anim-camera-director` (writes `AnimAndCam.luau` + AI Animation prompts) in parallel.
3. **Stage 3 — Single-Writer MCP Bus Sync:**
   - Main Agent verifies `Edit` mode (`start_stop_play(is_start=false)` if needed), runs `generate_mesh` / `generate_animation` (or `generate_animation_from_video`) / `upload_image`, and deploys exact `.luau` file contents from `e:\boring\roblox_src\` into `ReplicatedStorage` via `execute_luau` (full source write, zero fragile `string.gsub` patches!).
4. **Stage 4 — Act-by-Act Lock Loop (`_VFX_Lab` → `hstack` → `ref-match-judge`):**
   - For each Act, stage `ActX.Render()` in `Workspace._VFX_Lab` → `screen_capture` → `ref_tools.ps1 hstack` → send `[REF | OURS]` to `ref-match-judge`.
   - If `< 8.5 / 10`, route the Judge's exact numeric fixes to `vfx-engineer`, re-deploy from `roblox_src/`, and re-verify until **`>= 8.5 / 10`**.
5. **Stage 5 — Live Playtest Motion & Close-Up Animation Audit:**
   - Clean `_VFX_Lab`, enter Play Mode (`start_stop_play(is_start=true)`), position player cleanly, start `video_capture(Client, is_start=true)` **immediately before firing the skill** (zero idle pre-roll!), capture both full-skill and close-up character views, extract strips with `ref_tools.ps1 strip`, verify `0 Console Errors`, and document `[REF | OURS]` diffs in `walkthrough.md`.
