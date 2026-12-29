# Roblox Studio MCP Tuning & Stability Rules

Follow these mandatory rules whenever working with Roblox Studio via MCP in this workspace to keep tool calls stable, fast, accurate, undo-safe, and conflict-free.

## 1. MCP Server Routing Matrix (Prevent Tool Collisions)

Two Roblox Studio MCP servers may be installed (`Roblox_Studio` and `roblox-studio`). Never mix write operations across both servers in the same step.

| Task Category | Server to Use | Exact Tools |
| :--- | :--- | :--- |
| **Scene / Script Editing & Luau** | `Roblox_Studio` *(Primary)* | `list_roblox_studios`, `get_studio_state`, `execute_luau`, `script_read`, `multi_edit`, `script_grep`, `script_search`, `search_game_tree`, `inspect_instance`, `start_stop_play` |
| **AI 3D / Texture / Material / Anim** | `Roblox_Studio` *(Primary)* | `generate_mesh`, `generate_texture`, `generate_material`, `generate_procedural_model`, `segment_mesh`, `generate_animation`, `wait_job_finished` |
| **Creator Store & Inventory** | `Roblox_Studio` *(Primary)* | `search_asset`, `insert_asset` *(use `roblox-studio` `get_asset_details` / `preview_asset` only when extra metadata or visual preview is needed)* |
| **Console & Visual Captures** | `Roblox_Studio` *(Primary)* | `get_console_output`, `screen_capture`, `video_capture` |
| **Built-in Roblox Skills & Docs** | `Roblox_Studio` *(Primary)* / `roblox-studio` | `list_roblox_skills`, `get_roblox_skill`, `get_best_practices`, `create_skill`, `edit_skill` (live Studio) or `skill` (offline subset) on `Roblox_Studio`; `get_roblox_docs` / `get_roblox_skills` on `roblox-studio` |
| **Video / Motion Review** | `roblox-studio` *(Secondary)* | `capture_video` (`record`, `start`, `stop`, `storyboard`) |
| **Multi-Device UI Matrix** | `roblox-studio` *(Secondary)* | `capture_device_matrix`, `set_device_simulator`, `get_device_simulator_state` |
| **Solo / Multiplayer QA & Runtime** | `roblox-studio` *(Secondary)* | `get_connected_instances`, `solo_playtest`, `multiplayer_playtest`, `eval_server_runtime`, `eval_client_runtime`, `get_runtime_logs`, `set_network_profile` |
| **Memory & Script Profiling** | `roblox-studio` *(Secondary)* | `get_memory_breakdown`, `capture_script_profiler`, `capture_micro_profiler`, `get_scene_analysis` |
| **Model Backup / Exchange** | `roblox-studio` *(Secondary)* | `export_rbxm`, `import_rbxm` |

## 2. Pre-Flight Connection & State Check
- Before modifying anything in Studio on `Roblox_Studio`, always run:
  1. `list_roblox_studios` to get the active `studio_id` and confirm the target place.
  2. `get_studio_state(studio_id=...)` to verify the active `datamodel_type` (`Edit`, `Client`, or `Server`), which is required by `execute_luau` and `multi_edit`.
- If Studio is in an unexpected Play/Edit state, switch cleanly with `start_stop_play(is_start=..., studio_id=...)` before editing geometry or scripts.
- When using `roblox-studio` with multiple open Studios, call `get_connected_instances` first and pass `instance_id`.

## 3. Always Use Current Roblox APIs & Workspace Skills
- Never guess unfamiliar or deprecated Roblox Engine/Luau APIs:
  - Call `get_roblox_docs` (`roblox-studio`) for fast engine/Luau class, enum, and datatype lookups, or invoke `skill(skill_name="rbx-docs-search", studio_id=...)` on `Roblox_Studio`.
  - Avoid deprecated APIs (`BodyVelocity`, `BodyGyro`, `BodyPosition`, `wait()`, `spawn()`, `delay()`, `Instance.new(className, parent)`). Use `LinearVelocity`, `AlignOrientation`, `AlignPosition`, `task.wait()`, `task.spawn()`, `task.delay()`, and set `.Parent` last.
- Route domain tasks to the matching workspace skill:
  - Frame-by-frame GIF/MP4 reference analysis (`ffmpeg` Contact Sheet): `roblox-reference-analysis` *(MANDATORY before any Ref-based VFX/Anim plan)*
  - Low-Poly 3D assets (Blender): `roblox-lowpoly-blender`
  - Procedural maps & v5 Craft-Isolate-Composite VFX: `roblox-map-and-vfx`
  - R15/R6 3-Tier Animation, Anatomical Clamps & Eclipse Animator: `roblox-pro-animation`
  - Cutscenes, camera framing & impact frames: `roblox-cinematics-and-camera`
  - 3-layer anime SFX & spatial audio: `roblox-sfx-and-audio`
  - Equippable Tools, Grip math & ability hotbars: `roblox-ability-and-tool-system`
  - Eye-comfort exposure, Bloom & Domain skies: `roblox-lighting-and-atmosphere`
  - Hitboxes, knockback, hitstop & skill sync: `roblox-combat-and-hitboxes`
  - Client-Server security, `--!strict` Luau & remotes: `roblox-architecture-and-netcode`
  - Responsive UI/HUD & multi-device checks: `roblox-ui-and-hud`
  - Automated playtesting & profiling: `roblox-qa-and-profiling`

## 4. Safe Script Editing, Chunked Execution & Undo Safety
- **Scripts:** Always inspect existing scripts with `script_read` before editing, and apply targeted atomic edits with `multi_edit(datamodel_type="Edit", ...)` instead of blind overwrites.
- **Undo Safety (`ChangeHistoryService`):** Wrap every `execute_luau` call that creates, moves, or mutates Studio instances inside `ChangeHistoryService:TryBeginRecording()` and `FinishRecording()` so the user can undo the entire AI operation with a single `Ctrl+Z`.
- **Chunked Yielding (Prevent Studio Freeze / MCP Timeout):** `execute_luau` runs on Studio's main thread. For heavy loops or bulk instance creation (>500 instances, procedural maps, terrain), build each chunk in a container outside the DataModel, parent that small chunk, and call `task.wait()` once per chunk (never per item, and never parent one giant unyielding subtree at once).
- **Creator Store Sanitization & Cross-Owner Consent:**
  - Before calling `insert_asset` on an inventory result whose `creatorId` differs from `context.creatorId`, ask the user for explicit consent.
  - Always insert untrusted Creator Store models into `Workspace._VFX_Staging` (or a temporary staging folder) via `parentPath="game.Workspace._VFX_Staging"` and **immediately destroy all `LuaSourceContainer` descendants** (`Script`, `LocalScript`, untrusted `ModuleScript`) before moving visual instances into production folders.

## 5. Mandatory Self-Verification Loop, Hotkey Audit & ContentId Gate
After running Luau builders, editing scripts, or assembling maps/VFX/UI/animations:
1. **Pre-Bind Hotkey Conflict Audit:** Before binding any `Enum.KeyCode` (`Q`, `E`, `R`, `F`, etc.), run `script_grep` on `StarterPlayerScripts` to verify no existing skill uses that key — or prefer an equippable `StarterPack` `Tool` (`tool.Activated`) to eliminate hotkey collisions completely.
2. **Console & ContentId Audit Gate:** Call `get_console_output` (or `get_runtime_logs` during playtest) to confirm **zero** syntax/runtime errors AND **zero** `ContentId ... failed due to: Asset type does not match requested type` (raw Decal IDs) or `Requester does not have permission for Asset` (private Store meshes). Immediately remove or replace any failing asset ID before finishing.
3. **Edit-Mode `require()` Cache & Particle Calibration Wait:**
   - When re-testing an edited `ModuleScript` in Edit mode via `execute_luau`, clone it to a temporary sibling before calling `require()` (and destroy the clone afterward) so Studio's `require()` cache never serves stale code.
   - Before calling `screen_capture` on live `ParticleEmitter`s, explicitly aim `workspace.CurrentCamera.CFrame` at the target AND yield `task.wait(1.0–1.4)` so Studio simulates and renders all volumetric particles cleanly.
4. **v5 Component Isolation Lab & Live Playtest Video Audit Gate (Zero Edit-Mode Blindness!):**
   - **Component Isolation (`Workspace._VFX_Lab`):** Before compositing multi-layer VFX, stage and `screen_capture` each crafted piece **individually** (Explosion Core, Smooth Shockwave, Translucent Wind, Crater) and verify against the `ffmpeg` Reference Contact Sheet. Reject and re-craft any noisy, blocky, or fake piece before compositing.
   - **Live Playtest Motion Audit:** For every Hero Skill / Animation, enter real Play Mode (`start_stop_play(is_start=true)`), trigger the skill, record with **`Roblox_Studio:video_capture(datamodel_type="Client", is_start=true/false)`**, extract an **8-frame 4×2 strip via `ffmpeg`**, and visually inspect **every frame** via `read_file` to confirm natural limb anatomy, zero clutter, and accurate timing.
   - UI across screen sizes: `capture_device_matrix` (`roblox-studio`).
5. Never claim a Studio change is complete without verifying console output, isolated VFX components, and live Playtest motion.
