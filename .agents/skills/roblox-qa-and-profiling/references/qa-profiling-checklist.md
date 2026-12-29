# Roblox QA & Performance Profiling Playbook

## 1. Standard 5-Step QA Verification Flow

1. **Static Check (Edit Mode):**
   - Run `get_scene_analysis` (`roblox-studio`) or `skill(skill_name="rbx-scene-analysis", studio_id=...)` (`Roblox_Studio`) to flag unparented instances, oversized meshes, or excessive dynamic lights.
2. **Solo Smoke Test:**
   - Start `solo_playtest`, verify character spawns cleanly, check `get_runtime_logs` (must have 0 errors).
3. **Multiplayer Replication Test:**
   - Start `multiplayer_playtest` (2 clients + 1 server).
   - Trigger a gameplay action on `client-1`, assert server state via `eval_server_runtime`, and assert replicated state/VFX on `client-2` via `eval_client_runtime`.
4. **Lag Resilience Check:**
   - Enable `set_network_profile` with simulated latency, repeat attack/UI actions, verify no duplicate damage, stuck states, or console errors, then restore normal network profile.
5. **Memory Leak Diff Test:**
   - Capture baseline: `get_memory_breakdown(target="all")`.
   - Execute 10–20 iterations of the target loop (spawn VFX, cast skill, open/close UI, respawn).
   - Wait 3–5 seconds for cleanup/GC, capture second snapshot: `get_memory_breakdown(target="all")`.
   - Compare `Instances`, `Script`, `Signals`, and `Animation` tags — sustained upward drift indicates missing `Disconnect()` or `Destroy()` (fix using the Cleanup pattern in `roblox-architecture-and-netcode`).

---

## 2. Quick Tool Selector (QA & Debugging)

| Symptom | First Tool to Run | Server |
| :--- | :--- | :--- |
| Script throws runtime error | `get_runtime_logs` / `get_console_output` | `roblox-studio` / `Roblox_Studio` |
| Need breakpoints & call stack | `breakpoints` or `skill("rbx-debug")` | `roblox-studio` / `Roblox_Studio` |
| FPS drops during combat | `capture_script_profiler` & `capture_micro_profiler` | `roblox-studio` |
| RAM grows over time | `get_memory_breakdown` (before vs after loop) | `roblox-studio` |
| Animation / VFX feels off | `capture_video(action="storyboard")` | `roblox-studio` |
| UI broken on mobile | `capture_device_matrix` | `roblox-studio` |
| ModuleScript logic regression | `skill("rbx-unit-test")` | `Roblox_Studio` |
