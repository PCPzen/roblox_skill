---
name: roblox-qa-and-profiling
description: >-
  Use when running automated Solo or Multiplayer playtests, debugging runtime
  client/server replication bugs, testing high-latency network profiles, or
  profiling memory leaks, frame drops, and script bottlenecks in Roblox Studio.
---

# Roblox QA, Automated Playtesting & Performance Profiling Skill

Systematically verify gameplay, client-server replication, network resilience, memory budgets, and frame times using the combined strengths of `roblox-studio` (QA/Profiling/Multiplayer) and `Roblox_Studio` (Official Diagnostics Skills).

## When to Use
- Testing new combat, UI, networking, or game loop features in live Solo or Multiplayer Playtest.
- Diagnosing lag spikes, high ping desync, memory leaks, or orphaned instances.
- Running a pre-release quality & performance audit before publishing a Place.

---

## Core QA & Profiling Pipelines

### 1. Functional Solo & Multiplayer Playtest (`roblox-studio` MCP)
1. Call `get_connected_instances` if multiple Studios are open.
2. Start a session:
   - Single-player flow: `solo_playtest`
   - Replication / PvP / RemoteEvent flow: `multiplayer_playtest`
3. Probe live state without hardcoded sleeps:
   - Use `eval_server_runtime` and `eval_client_runtime` (pass `wait_until` when waiting for state transitions).
   - Inspect runtime errors and warnings via `get_runtime_logs`.
4. Capture visual evidence:
   - Motion/combat/VFX: `capture_video(action="record")` or `capture_video(action="storyboard")`.
   - Multi-device UI: `capture_device_matrix`.
5. Stop cleanly and reset via `reset_simulation_state` when done.

### 1.5. Live Playtest Motion Audit (`Roblox_Studio:video_capture` + `ffmpeg` 8-Frame Strip — v5)
1. Start Play Mode cleanly via `start_stop_play(is_start=true, studio_id=...)`.
2. Call `video_capture(datamodel_type="Client", is_start=true, studio_id=...)`, trigger the target skill/animation, wait for full completion + camera restore, then call `video_capture(datamodel_type="Client", is_start=false, studio_id=...)`.
3. Extract an 8-frame `4×2` audit strip from the returned `.mp4` path via `ffmpeg`:
   ```powershell
   $dur = ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "<VIDEO_MP4>"
   ffmpeg -y -i "<VIDEO_MP4>" -vf "fps=8/$dur,scale=420:-1:flags=lanczos,tile=4x2:padding=4:color=black" -frames:v 1 -update 1 "<ARTIFACT_DIR>/playtest_audit_strip.png"
   ```
4. Inspect `playtest_audit_strip.png` via `read_file` alongside `ref_contact_sheet.png` to verify anatomical limb accuracy, VFX cleanliness (zero clutter), and camera framing before shipping.

### 2. High-Latency & Packet-Loss Stress Test (`roblox-studio` MCP)
- Apply `set_network_profile` (e.g., high latency / packet loss) during playtest to verify:
  - Server-authoritative hitboxes and cooldowns do not break or double-fire.
  - Client-side VFX (`UnreliableRemoteEvent`) degrades gracefully without freezing gameplay.
  - Reset network profile after testing.

### 3. Memory, Scene & Frame-Time Profiling
- **Memory Audit (`roblox-studio`):** Call `get_memory_breakdown(target="all")` before and after repeating a gameplay loop (e.g., 10 skill casts or player respawns) to spot monotonically rising tags (`Script`, `Instances`, `GraphicsMeshParts`, `Animation`).
- **CPU / Script Bottlenecks (`roblox-studio`):** Call `capture_script_profiler` and `capture_micro_profiler` during heavy combat or map streaming.
- **Scene & Official Deep-Dive (`Roblox_Studio`):** Invoke `skill(skill_name="rbx-scene-analysis", studio_id=...)` for unparented instances/rendering composition, `skill(skill_name="rbx-perf-profiling", studio_id=...)` for LibMP MicroProfiler analysis, `skill(skill_name="rbx-debug", studio_id=...)` for live breakpoints, and `skill(skill_name="rbx-unit-test", studio_id=...)` for ModuleScript unit tests.

---

## Pre-Release Pass Criteria
- **Zero** runtime errors or unhandled promise/pcall warnings in `get_runtime_logs` / `get_console_output`.
- **Zero** memory growth across repeated spawn/attack/cleanup cycles in `get_memory_breakdown`.
- **Zero** UI clipping or overflow across Desktop, Phone Landscape, and Tablet in `capture_device_matrix`.
- Clean multiplayer replication verified with `eval_server_runtime` + `eval_client_runtime`.

## References
- Playtest Audit Sequence, Memory Leak Diff Checklist & Profiling Playbook: [qa-profiling-checklist.md](./references/qa-profiling-checklist.md)
