# Roblox Studio MCP Tuning & Stability Rules (v7 — Single-Writer Bus & Hardened MCP)

Follow these mandatory rules whenever working with Roblox Studio via MCP in this workspace to keep tool calls stable, fast, accurate, undo-safe, and collision-free.

## 1. Official MCP Primary & Single-Writer Bus Law

1. **Use Official `Roblox_Studio` as the Sole Primary Server:**
   - Standardize all Studio operations on **`Roblox_Studio`**: `list_roblox_studios`, `get_studio_state`, `get_permissions`, `execute_luau`, `script_read`, `multi_edit`, `script_grep`, `script_search`, `search_game_tree`, `inspect_instance`, `start_stop_play`, `generate_mesh`, `generate_texture`, `generate_material`, `generate_animation`, `generate_animation_from_video`, `upload_image`, `wait_job_finished`, `search_asset`, `insert_asset`, `get_console_output`, `screen_capture`, `video_capture`, `list_roblox_skills`, `create_skill`, `edit_skill`.
   - Disable the legacy community proxy (`robloxstudio-mcp`) when idle so it stops spamming `invalid /ready response` into Studio Console, and disable the Blender Bridge plugin (`16708835782`) when not actively transferring Blender armatures.
2. **Single-Writer MCP Bus (Zero Multi-Agent Studio Collisions):**
   - When running a **Studio Squad** (`roblox-studio-squad`), **ONLY the Main Agent (`Studio Director`)** may invoke `Roblox_Studio` MCP tools.
   - All specialist subagents (`ref-analyst`, `vfx-engineer`, `anim-camera-director`, `ref-match-judge`) MUST run with `EnableMCPTools = false`, authoring Single-Source-of-Truth `.luau` files in `e:\boring\roblox_src\` for the Main Agent to deploy cleanly.

## 2. Pre-Flight Session & Mode Guard (Zero `Play/Edit` Crashes!)

- **Never reuse a cached `studio_id` across sessions:** Always call `list_roblox_studios` at the start of a new task/session to fetch the live `studio_id`.
- **Mandatory Mode Guard:** Before any `generate_mesh`, `generate_animation`, `generate_animation_from_video`, `upload_image`, `execute_luau(Edit)`, or `screen_capture(Edit)` batch, call `get_studio_state(studio_id=...)`:
  - If Studio is in `Play` mode, cleanly call `start_stop_play(is_start=false, studio_id=...)` first.
  - Only call `video_capture(datamodel_type="Client")` after `start_stop_play(is_start=true)`.

## 3. Always Use Current Roblox APIs & Workspace Skills

- Avoid deprecated APIs (`BodyVelocity`, `BodyGyro`, `BodyPosition`, `wait()`, `spawn()`, `delay()`, `Instance.new(className, parent)`). Use `LinearVelocity`, `AlignOrientation`, `AlignPosition`, `task.wait()`, `task.spawn()`, `task.delay()`, and set `.Parent` last.
- Route domain tasks to the matching workspace skill:
  - **Team Orchestration & Single-Source-of-Truth `.luau`:** `roblox-studio-squad` *(v7)*
  - **Frame-by-Frame Ref Spec & Side-by-Side Diff (`ref_tools.ps1`):** `roblox-reference-analysis` *(v6 — MANDATORY before Ref-based VFX/Anim)*
  - **Low-Poly 3D & UV Meshes (Blender — Ready Optional Path):** `roblox-lowpoly-blender`
  - **Procedural Maps & Craft-Isolate-Composite VFX:** `roblox-map-and-vfx` *(v6)*
  - **3-Tier AI/Video Animation & Anatomical Clamps:** `roblox-pro-animation` *(v7)*
  - **Cutscenes, FOV Camera Framing & Impact Frames:** `roblox-cinematics-and-camera`
  - **3-Layer Anime SFX & Spatial Audio:** `roblox-sfx-and-audio`
  - **Equippable Tools, Grip Math & Ability Hotbars:** `roblox-ability-and-tool-system`
  - **Eye-Comfort Exposure, Bloom Isolation & Domain Skies:** `roblox-lighting-and-atmosphere`
  - **Hitboxes, Knockback, Hitstop & Skill Sync:** `roblox-combat-and-hitboxes`
  - **Client-Server Security, `--!strict` Luau & Remotes:** `roblox-architecture-and-netcode`
  - **Responsive UI/HUD & Multi-Device Checks:** `roblox-ui-and-hud`
  - **Automated Playtesting & Motion Audit:** `roblox-qa-and-profiling` *(v5)*

## 4. Safe Script Deployment, Undo Guard & Creator Store Sanitization

- **Full-Source Deployment Over Fragile `string.gsub`:** Prefer authoring `.luau` files in `e:\boring\roblox_src\` and writing full `ModuleScript.Source` cleanly (avoids `%` escape crashes in `string.gsub`). For targeted edits to existing scripts, use `script_read` + `multi_edit`.
- **Safe Undo Guard (`ChangeHistoryService`):** `TryBeginRecording()` may return `nil` if a recording is already open. Always guard:
  ```lua
  local rec = CHS:TryBeginRecording("ActionName")
  -- ... mutations ...
  if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
  ```
- **Chunked Yielding (>500 instances):** Build in chunks outside DataModel, parent each chunk, and `task.wait()` once per chunk.
- **Creator Store Sanitization:** Stage untrusted inserts in `Workspace._VFX_Staging` and immediately destroy every `LuaSourceContainer` descendant before moving visual assets.

## 5. Mandatory Verification Gates (Zero Self-Praise & Zero Edit-Mode Blindness!)

1. **Pre-Bind Hotkey Audit:** Prefer equippable `StarterPack` `Tool`s (`tool.Activated`) to eliminate hotkey collisions.
2. **Console & ContentId Audit Gate:** Confirm **zero** script errors and **zero** `ContentId ... failed due to:` errors in `get_console_output`.
3. **Single-Source-of-Truth `_VFX_Lab` + `ref_tools.ps1 hstack` + `ref-match-judge` (`>= 8.5 / 10`):**
   - Stage `ActX.Render()` (the EXACT live module, never downgraded!), aim `CurrentCamera` + `task.wait(1.0–1.4)`, `screen_capture`, stack `[REF | OURS]` via `e:\boring\.agents\scripts\ref_tools.ps1 hstack`, and pass the zero-praise `ref-match-judge` subagent (`>= 8.5 / 10`) before locking each Act.
4. **Zero-Idle `video_capture` Playtest Audit:**
   - Position the player cleanly first, then call `video_capture(datamodel_type="Client", is_start=true)` **immediately before firing the skill** so zero seconds of the 30s rolling buffer are wasted on idle pre-roll.
   - Extract audit strips using `ref_tools.ps1 strip -StartSec <t>` (including a close-up character animation pass) and verify both motion and `CameraType = Custom` / `Anchored = false` restoration.
5. **Video-to-Animation Staging (`e:\boring\mcp_uploads\`):**
   - Place `.mp4`/`.mov` reference clips in `e:\boring\mcp_uploads\` (configured in Studio → Assistant Settings → MCP Permissions → Approved Upload Directories) for `generate_animation_from_video`.
