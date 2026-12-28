# Roblox Studio MCP Tuning & Stability Rules

Follow these mandatory rules whenever working with Roblox Studio via MCP in this workspace to keep tool calls stable, fast, accurate, and conflict-free.

## 1. MCP Server Priority (Prevent Tool Collisions)
- **Primary Server:** Always use the official `Roblox_Studio` MCP server first (`list_roblox_studios`, `get_studio_state`, `execute_luau`, `script_read`, `multi_edit`, `search_asset`, `insert_asset`, `screen_capture`, `get_console_output`, `start_stop_play`, `get_best_practices`, `list_roblox_skills`, `get_roblox_skill`, `generate_mesh`, `generate_texture`, `generate_material`).
- **Secondary Server:** Only use `robloxstudio` when a specialized tool does not exist in `Roblox_Studio`. Never mix write calls across both servers in the same step.

## 2. Pre-Flight Connection Check
- Before modifying anything in Studio, call `list_roblox_studios` to obtain the active `studio_id` and confirm the target place name and mode (`Edit` vs `Play`).
- If the Studio is in an unexpected play/edit mode, switch cleanly using `start_stop_play` before editing scene geometry or scripts.

## 3. Always Use Current Roblox APIs & Skills
- Before designing or coding any major Roblox system (networking, physics, UI, assets, streaming, Open Cloud, UGC, DataStores), call `list_roblox_skills` and load matching skills via `get_roblox_skill`, plus `get_best_practices` to avoid deprecated APIs.
- For map building or layered/hybrid VFX tasks, follow `roblox-map-and-vfx`.
- For Low-Poly Blender asset pipelines (Quaternius CC0 style), follow `roblox-lowpoly-blender`.

## 4. Safe Script & Asset Editing
- Always inspect existing scripts with `script_read` before editing, and apply targeted edits with `multi_edit` instead of blind overwrites.
- Whenever inserting any asset from the Creator Store (`insert_asset`), place it inside `Workspace._VFX_Staging` (or a temporary staging folder) and **immediately strip all untrusted `LuaSourceContainer` scripts** (`Script`, `LocalScript`, untrusted `ModuleScript`) before moving visual instances into production folders.

## 5. Mandatory Self-Verification Loop
- After running Luau builders, editing scripts, or assembling VFX/maps:
  1. Call `get_console_output` to confirm zero runtime/syntax errors.
  2. Call `screen_capture` to visually inspect placement, lighting, scale, and VFX layering in the viewport.
- Never claim a Studio change is complete without verifying both console output and visual state.
