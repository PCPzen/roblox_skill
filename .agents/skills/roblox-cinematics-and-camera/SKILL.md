---
name: roblox-cinematics-and-camera
description: >-
  Use when designing or fixing Roblox Studio cutscenes, Scriptable camera
  choreography, 1-to-1 reference video camera framing, FOV punches, camera
  shake, movie letterbox bars, anime impact frames, or bulletproof camera
  restoration without two skills fighting over CurrentCamera.
---

# Roblox Cinematics, Cutscenes & Camera Director Skill

Direct cinema-grade Roblox cutscenes and anime ultimate camera tracks with **1-to-1 reference framing**, **Camera Priority Locking** (so two skills never fight over `CurrentCamera`), **Perlin/decaying screen shake**, **anime impact frames**, and **100% crash-proof camera restoration**.

## When to Use
- Choreographing multi-cut ultimate cutscenes, boss intros, or Domain Expansion camera tracks.
- Matching reference video framing (e.g., keeping the player anchored in the lower-center foreground for scale).
- Fixing stuck cameras, broken `CameraSubject`, or conflicting keybind/camera overrides.

---

## Core Camera Director Rules

1. **Lower-Center Player Anchor Framing (Scale Reference Law):**
   - For anime/TikTok ultimate showcases, keep the player anchored in the **lower-center foreground** facing the spectacle so the player's body sells the colossal scale of giant suns, dragons, black holes, and galaxies:
     - **Act 0–1 (Intimate Summon / Rain):** `16–22 studs` behind player, `Y + 6.5–9`, `FOV 70–72`.
     - **Act 2 (Rising Vortex / Charge):** Smooth pullback `22 → 50 studs` + upward tilt (`FOV 75`).
     - **Act 3–4 (Colossal Entity / Battle Split):** Wide hero low-angle `62–78 studs` (`FOV 78–82`), scaling `distBack` proportionally for `>200`-stud shockwaves.
     - **Act 4.5 (Impact Blackout Silhouette):** Tight `16–18 studs` behind player (`FOV 64`), pitch-black void + white `Highlight` outline.
     - **Act 5 (Cosmic Finale Push-In):** Smooth behind-the-shoulder push-in `36 → 13 studs` tilting upward (`FOV 80`).
2. **Camera Ownership Token (Prevent Multi-Skill Camera Collisions):**
   - Store a shared `activeCameraToken` (or `activeByChar[char]` cleanup callback) so launching a new cutscene cleanly cancels and releases the previous one before taking `Enum.CameraType.Scriptable`.
3. **Bulletproof Camera Restore (Zero Stuck-Screen Bugs):**
   - Always save `origFOV` before locking `cam.CameraType = Enum.CameraType.Scriptable`.
   - On completion, `Humanoid.Died`, or `CharacterRemoving`:
     1. Disconnect the `RenderStepped`/`Heartbeat` camera loop FIRST.
     2. Cancel every active `Tween` touching `cam.FieldOfView` or `Lighting`.
     3. Explicitly restore `cam.CameraType = Enum.CameraType.Custom`, `cam.CameraSubject = hum`, and tween `cam.FieldOfView` back to `origFOV`.
4. **Movie Letterbox & Anime Impact Frames:**
   - **Letterbox Bars:** `ScreenGui` (`IgnoreGuiInset = true`, `ResetOnSpawn = false`, `DisplayOrder = 50`) with top & bottom `11%` black `Frame`s tweened smoothly in/out (`Cubic + Out`).
   - **Anime Impact Frame / Blackout (`0.05–0.65s`):** Use a session-owned temporary `ColorCorrectionEffect` (destroyed on cleanup!) + crisp white `Highlight` outline (`FillTransparency = 0.15`, `OutlineColor = White`) on the character during singularity blackouts.
5. **Decaying Multi-Axis Shake & FOV Punch:**
   - Apply micro-shake as an additive world offset `Vector3.new(rand, rand, rand) * shakeMag` decaying smoothly (`shakeMag = math.max(0, shakeMag - dt * decay)`) rather than snapping `CFrame` abruptly.
   - Smooth FOV transitions every frame via `cam.FieldOfView += (targetFOV - cam.FieldOfView) * math.min(1, dt * 5)`.

## Verification Checklist
- Confirm camera smoothly returns to player control (`Enum.CameraType.Custom`, `CameraSubject = Humanoid`) after the cutscene ends AND if the character resets/dies mid-cutscene.
- Verify framing of every major cut via `screen_capture` (`Roblox_Studio`) or `capture_video` (`roblox-studio`).
