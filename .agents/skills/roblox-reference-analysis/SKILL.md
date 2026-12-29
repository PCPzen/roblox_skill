---
name: roblox-reference-analysis
description: >-
  MANDATORY before planning or building any Roblox VFX, Animation, or Cutscene
  from a user-provided GIF, WebP, MP4, or Tenor reference. Extracts a real
  12-frame timestamped Contact Sheet via ffmpeg so the agent inspects every
  motion frame instead of guessing from Frame 0.
---

# Roblox Reference Deconstructor Skill (v5 — Zero-Guess Frame-by-Frame Analysis)

Never plan or build anime VFX or animations by staring at a single static thumbnail (Frame 0) of an uploaded GIF/WebP/MP4. Always extract an actual multi-frame **Contact Sheet** using `ffmpeg`, inspect **every single frame** via `read_file`, and produce a concrete **Reference Blueprint** before writing any code.

## When to Use
- Whenever the user attaches a `.gif`, `.webp`, `.mp4`, `.mov`, or links a Tenor/video reference and asks to recreate its VFX, explosion, shockwave, wind, camera, or character animation in Roblox Studio.
- Whenever auditing a recorded Roblox Studio `video_capture` clip in Play Mode against the target reference.

---

## Step 1: Probe Duration & Extract a 12-Frame (4×3) Contact Sheet

Run `ffprobe` + `ffmpeg` to extract 12 evenly spaced frames into the conversation's artifact directory:

```powershell
# 1. Inspect duration & frame count (PowerShell)
ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "<INPUT_FILE>"

# 2. Extract 12-frame (4x3) Contact Sheet (replace DUR with duration in seconds, e.g., 3.2)
ffmpeg -y -i "<INPUT_FILE>" -vf "fps=12/DUR,scale=320:-1:flags=lanczos,tile=4x3:padding=4:color=black" -frames:v 1 -update 1 "<ARTIFACT_DIR>/ref_contact_sheet.png"
```

> **Animated WebP Fallback:** Some animated `.webp` files are not decoded by standard `ffmpeg` builds. If `ffmpeg` reports `unsupported` on `.webp`, extract or convert via ImageMagick/Pillow or check if the source is an `.mp4` / `.gif` (or ask for the `.mp4` / download the `.gif` stream).
> **For Playtest `video_capture` Audit (8-frame 4×2 strip):**
> ```powershell
> ffmpeg -y -i "<VIDEO_CAPTURE_MP4>" -vf "fps=8/DUR,scale=420:-1:flags=lanczos,tile=4x2:padding=4:color=black" -frames:v 1 -update 1 "<ARTIFACT_DIR>/playtest_audit_strip.png"
> ```

---

## Step 2: Quantitative Visual Spec Sheet (Measure Numbers, Never Guess With Words!)

Call `read_file` on `<ARTIFACT_DIR>/ref_contact_sheet.png` and inspect **all 12–20 frames** chronologically. Record a **Quantitative Visual Spec Sheet** before writing any Luau code:

1. **Scale Ratio vs. Player (`5.5 studs` tall):** Explicitly measure every hero prop/effect as a multiple of character height (e.g., *"Rain Swords = `3.5–4.8×` player height (`20–26 studs`), NOT `5.5-stud` toothpicks!"*, *"Black Hole diameter = `6×` player height (`34 studs`)"*).
2. **Screen-Fill % & FOV Camera Distance Formula:** Measure what % of viewport width/height the hero effect occupies in the Ref, and compute `camDist` mathematically instead of guessing:
   - `camDist = (subjectHeight / 2) / (math.tan(math.rad(FOV / 2)) * targetFillRatio)`
   - Example: If Dragon + Black Hole spans `75 studs` wide and must fill `75%` of a `16:9` screen at `FOV 75`, `camDist` is `~48 studs` (NOT `120 studs`!).
3. **Volumetric Density & Anti-Robot Distribution:** Specify inner core + mid chaotic shell + outer strays + atmospheric mist/trails.
4. **Act-by-Act Lock Plan:** Never one-shot a 5–6 Act skill in a single pass. Build, capture, diff, and **lock** each Act one at a time!

---

## Step 3: Mandatory Side-by-Side Diff (`ffmpeg hstack`) & Adversarial Judge Gate (`>= 8.5 / 10`)

Never self-grade your own screenshots (Self-Confirmation Bias!). For every locked Act:
1. Extract the exact matching Ref frame (cropped cleanly if split-screen) and composite it side-by-side with your Roblox Studio `screen_capture`:
   ```powershell
   ffmpeg -y -i "<REF_FRAME.png>" -i "<STUDIO_CAPTURE.jpg>" -filter_complex "[0:v]scale=640:360:force_original_aspect_ratio=decrease,pad=640:360:(ow-iw)/2:(oh-ih)/2:black[l];[1:v]scale=640:360:force_original_aspect_ratio=decrease,pad=640:360:(ow-iw)/2:(oh-ih)/2:black[r];[l][r]hstack=inputs=2" -frames:v 1 -update 1 "<ARTIFACT_DIR>/diff_actX.png"
   ```
2. Pass `<ARTIFACT_DIR>/diff_actX.png` to the **Adversarial Critic Subagent (`ref-match-judge`)**, which is **forbidden from praising** and scores 5 dimensions (`Scale`, `Silhouette`, `Density/Anti-Robot`, `Color/Contrast`, `Camera Framing`, 2 pts each = `0–10`).
3. **Fail-Closed Gate:** If the Judge scores **`< 8.5 / 10`**, apply EVERY requested numeric fix, re-capture, re-stack, and re-submit until the score is **`>= 8.5 / 10`**!

---

## Fail-Closed Rule
- **Never** invent or assume frames you did not actually inspect in the Contact Sheet.
- If the uploaded attachment is a static 1-frame `.png` (e.g. a single screenshot of a GIF), tell the user immediately and ask for the `.mp4`/`.gif` (or verify whether they only want that single keyframe pose/effect).
