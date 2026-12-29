---
name: roblox-map-and-vfx
description: >-
  Use when building maps or environments with Luau code in Roblox Studio, or
  when creating rich, multi-dimensional AAA anime hybrid VFX by sourcing,
  sanitizing, and blending ParticleEmitters (with Flipbook fidelity), Beams,
  Trails, Lights, Glowing Magic Circles, Sky Lightning, Cyclone Wind, and
  MeshVFX from the Roblox Creator Store.
---

# Roblox Studio Map Builder & AAA Anime Hybrid VFX Skill

Create structured, undo-safe, high-FPS Roblox maps via Luau and craft multi-dimensional **AAA Anime Hybrid VFX** by sourcing Creator Store assets with full Flipbook fidelity, sanitizing them safely, enforcing Anime Value Contrast, and playing multi-beat effects cleanly on the **Client**.

## When to Use
- Writing Luau code to procedurally generate, organize, or light maps/dungeons/arenas in Roblox Studio.
- Searching the Roblox Creator Store for VFX / Particle / Magic Circle assets, sanitizing them safely, and blending layers into a reusable VFX library (`ReplicatedStorage.VFX`).
- Building ultimate anime attacks, giant energy orbs, parabolic trajectory + Magic Circle reticles, and multi-stage shockwave explosions triggered via `UnreliableRemoteEvent` and `TweenService`.

---

## Part 1: Map Generation & Performance in Roblox Studio (Luau)

1. **Undo-Safe & Chunked Execution:**
   - Wrap map builder scripts in `ChangeHistoryService:TryBeginRecording()` / `FinishRecording()` so the entire build is undoable with one `Ctrl+Z`.
   - For maps >500 parts, build in chunks (~200–500 parts outside DataModel), parent each chunk, and call `task.wait()` once per chunk to prevent Studio freezes and MCP timeouts.
2. **Clean Hierarchy:** Organize generated maps under a root `Folder` in `Workspace`:
   - `Workspace.Map/Geometry` (floors, walls, modular props)
   - `Workspace.Map/LightingParts` (torches, neon fixtures, light anchors)
   - `Workspace.Map/VFX` (ambient fog, fireflies, dust motes, portals)
   - `Workspace.Map/Spawns` (`SpawnLocation` or spawn markers)
3. **Grid & Physics Performance:**
   - Use consistent stud grids (`4`, `8`, or `16` studs) and anchor all static parts (`part.Anchored = true`).
   - Tag interactive or theme elements with `CollectionService:AddTag(inst, "TagName")`.
   - Set `CollisionFidelity = Enum.CollisionFidelity.Box` (walls/floors) or `Hull` (props).
   - On decorative/foliage/VFX parts, disable unnecessary physics & shadow overhead: `CanCollide = false`, `CanTouch = false`, `CanQuery = false`, `CastShadow = false`.
4. **Atmosphere & Mood:**
   - Configure `Lighting` (`Ambient`, `OutdoorAmbient`, `Brightness`, `ClockTime`, `Technology = Enum.Technology.Future` or `ShadowMap`), plus `Atmosphere`, `BloomEffect`, and `ColorCorrectionEffect`.

---

## Part 2: AAA Anime VFX Architecture (v5 — Craft → Isolate → Inspect → Composite, Anti-Clutter & Realism Engine)

### 0. Mandatory Reference Deconstruction & Anti-Clutter Laws (Never Ship Noisy/Fake VFX!)
1. **Deconstruct Reference First:** Always load `roblox-reference-analysis` and extract a 12-frame `ffmpeg` Contact Sheet before designing any VFX.
2. **60% Negative Space & Max-3-Focal-Elements Law (Zero Clutter!):**
   - Never pile 8–12 emitters + 10 beams + spinning meshes + 36 cubes on top of each other at the exact same millisecond.
   - Each Beat may have **at most 3 focal elements**: `(1) Primary Core/Silhouette`, `(2) 1 Volumetric Motion Layer (Smoke / Shockwave / Wind)`, `(3) 1 Crisp Accent (Sparks OR Debris)`.
   - **Temporal Separation:** Explicitly turn off (`Enabled = false`) and fade out the previous Beat's VFX before triggering the next Beat so old charge/tornado layers never muddy the detonation silhouette.
3. **Zero Asset Recycling Trap:** Do not blindly copy the same 2–3 emitters across every skill. Craft custom 3D VFX meshes (`Roblox_Studio:generate_mesh` with `hintImage` from the extracted Ref frame, or Blender smooth UV meshes) and custom/audited high-res textures (`image-generator` + `upload_image`, `generate_texture`, or strictly audited `Grid4x4`/`Grid8x8` Flipbooks).
4. **Anti-Robot Procedural Math Law (v6 — Ban 1D Coils & Rigid Grids!):**
   - **BANNED:** Deterministic 1D loops like `angle = (i/N)*12*pi; height = (i/N)*H` — these create fake **bedspring/corkscrew wire coils** instead of dense volumetric tornados!
   - **REQUIRED:** **Multi-Shell Stratified Volumetric Distribution** — split swarms (`180–260` instances) into 3 overlapping shells (`Inner Dense Core 35%`, `Mid Turbulent Body 45%`, `Outer Stray Orbiters 20%`) with randomized phase jitter, stratified heights, tapered funnel radius (`r = rBase + (h/H)^1.35 * rExpand + jitter`), and volumetric `smoke_main.dds` wind-dust fill + vertical speed-streaks so every swarm looks massive, organic, and cinematic!
5. **Act-by-Act Lock & Side-by-Side Diff Gate (v6):** Build multi-act ultimates one Act at a time, composite `[REF | OURS]` via `ffmpeg hstack`, and pass the `ref-match-judge` Adversarial Critic (`>= 8.5/10`) before locking that Act.

### 1. Realistic Explosion, Shockwave & Wind Architecture (v5 Overhaul)
- **A. Realistic Pyroclastic Explosion (Ban Starbursts & Opaque Neon Blobs!):**
  - **Banned:** Firework-style spiky starburst textures (`LightEmission = 1`) and opaque `PartType.Ball` neon spheres.
  - **Required 3-Layer Stack:**
    1. *Sculpted Layered Blast Core Mesh* (`generate_mesh` with Ref `hintImage` or translucent smooth dome shell with `ForceField`/alpha gradient).
    2. *Billowing Pyroclastic Smoke (`Grid4x4`/`Grid8x8` Flipbook)* with **`LightEmission = 0..0.15`** and **`LightInfluence = 0.85–0.95`** (true 3D shadowed-to-lit volume, never flat glowing smoke!) transitioning in `ColorSequence` from hot core `(255, 220, 140)` → fiery orange `(235, 95, 25)` → charcoal soot `(25, 22, 24)`.
    3. *Ground Scorch Crater Ring* (sculpted 3D jagged crater rim + scorch decal + ballistic debris chunks).
- **B. Continuous Smooth Shockwave (Ban "Dot-Ring" Bead Shockwaves!):**
  - **Banned:** 16–24 discrete glowing particles spaced in a circle (looks like dots/beads on a string, not a shockwave!).
  - **Required:** A **Continuous Smooth Shockwave Mesh** (smooth sculpted Torus/Ring or Hemisphere Dome from `generate_mesh` / Blender) expanded via `TweenService` (`Enum.EasingStyle.Exponential`, `Out` — violent initial snap then smooth deceleration) + smooth `Transparency` fade, paired with a **low Ground Dust Shear Ring** (`Squash = -0.78`, `LightEmission = 0`, `Y = 1..4` studs).
- **C. Razor-Sharp Translucent Wind (Ban Thick Plastic Neon Ribbons!):**
  - **Banned:** Thick opaque `Beam` strips (`Width > 3` with `Transparency < 0.4`).
  - **Required:** Ultra-thin tapered translucent air-streaks (`Width 0.25–1.0 studs`, `Transparency` `0.55 → 1.0`, tapered to `1` at `0.0` and `1.0`, high `TextureSpeed`, cool white/pale-cyan) + **Sculpted Spiral Air-Cone Mesh** (translucent smooth funnel) + `VelocityParallel` thin air-slice sparks.

### 2. Mandatory Component Isolation Lab (`Workspace._VFX_Lab`) — Inspect Each Piece ALONE Before Compositing!
- Never wait until the entire skill is assembled to inspect VFX quality.
- Before compositing, stage each crafted component **separately** inside `Workspace._VFX_Lab` (e.g., `Slot 1: Explosion Core + Pyroclastic Smoke`, `Slot 2: Smooth Shockwave + Ground Crater`, `Slot 3: Translucent Wind/Air-Cuts`, `Slot 4: Debris/Embers`), aim `CurrentCamera` + `task.wait(1.0–1.4)`, and run `screen_capture` on **every individual component**.
- **Fail-Closed Component Gate:** If ANY single piece looks blocky, blurry, noisy, or fake on its own, **re-sculpt or re-tune that piece immediately** before compositing. Never hide a bad asset by piling more particles on top!

### 3. Anime Value Contrast & Eye-Comfort Exposure Ceiling (Never Blow Out the Screen!)
If every layer is `Neon` + `LightEmission = 1` + high `Bloom`, explosions and domains wash out into an eye-straining white blob. Always enforce contrast AND eye comfort:
- **Eye-Comfort Exposure Ceiling:** Cap sustained `BloomEffect.Intensity <= 0.22–0.30` (brief impact flash `<= 0.9` for `<0.12s` only), cap `PointLight.Brightness <= 2.5–4.0` (never `16–20`!), and keep boiling plasma `LightEmission <= 0.65` so rich oranges, magentas, and cyans pop cleanly without blinding the player.
- **Zero Opaque Neon Primitives & Zero "Spiky Fence" Geometry:** **Never** use opaque `PartType.Ball` / `Cylinder` (`Neon`/`ForceField`) for explosion cores, Wilson clouds, or flat star-burst meshes (`NukeWaveMesh`) for organic smoke lips. For multi-blade wings/dragons, angle blades **tangentially in 3 overlapping swept feather tiers** backed by a subtle translucent `ForceField` core (never perpendicular like a picket fence!).
- **10% Blinding Core / 30% Saturated Accent / 60% Dark Silhouette Contrast:** Frame bright energy with dark storm-colored rolling ground smoke (`ZOffset = -1`, `LightInfluence = 0.85–0.95`, `Transparency = 0.28–0.45`, `Acceleration.Y <= 2`) and temporary dark `Atmosphere` (`ClockTime = 0` or Blood-Crimson `Haze = 6.5`).

### 4. Critical Roblox VFX Engine Laws (Hard-Won v4/v5 Rules!)
- **Negative `ParticleEmitter.Squash` Sign Law:**
  - **`Squash < 0` (`-0.60` to `-0.82`)** flattens particles **HORIZONTALLY** (wide pancake) — mandatory for **Wilson Condensation Clouds**, **rolling ground shockwave lips**, **horizon fire strips**, and **black-hole accretion discs**!
  - **`Squash > 0` (`+0.50` to `+0.80`)** stretches particles **VERTICALLY** — use ONLY for high-speed `VelocityParallel` sparks and rising vertical streaks!
- **Per-Node `BasePart` Frustum-Culling Rule:** Never pack 50–100 `Attachment`s inside one tiny `2×2×2` `Part` (Roblox frustum-culls or throttles distant child emitters). Spawn **per-node anchored `BasePart`s** at actual ring/dome positions.
- **60-FPS `workspace:BulkMoveTo` for Swarms & Galaxies:** For 100–360 animated objects (sword armies, 3D dragons, spiral galaxies), prefer **1 single-`MeshPart` per object** (or tiny glowing star orbs) and move the entire array in **one `workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)` call per frame** (`<0.15ms`, zero particle budget throttling!).
- **`Beam` Curve Axis (`Attachment.Orientation`) Law:** `Beam.CurveSize0/1` curves along **`Attachment.Axis` (default `+X`)**, NOT perpendicular to the endpoints! When endpoints are separated along `X`:
  - Set `a0.Orientation = a1.Orientation = Vector3.new(0, 0, 90)` for **vertical `Y` arches** (e.g., Interstellar Gargantua Einstein Lensing).
  - Set `a0.Orientation = a1.Orientation = Vector3.new(0, -90, 0)` for **horizontal `Z` rings** (Accretion Discs).
  - Always taper `Beam.Transparency` to **`1` at `0.0` and `1.0`** so beam ends never show hard rectangular cutoffs!
- **Single-`MeshPart` Orientation Audit:** Before animating a Creator Store `MeshPart` (e.g., sword), inspect its `Size` and `Tip`/`Grip` attachments (`-Z` tip means `CFrame.lookAt(pos, target)` aims the tip directly at `target`!). Clear `SurfaceAppearance`/`TextureID` only when dynamic Neon color-shifting is needed.

### 2. The 5 Complementary Visual Layers
1. **Core / Impact Flash:** Short lifetime (`0.08–0.22s`), `LightEmission = 1`, `ZOffset = +2..+3`.
2. **Primary Body (Fire / Energy / Magic / Smoke):** Flipbook texture (`Grid2x2 / Grid4x4 / Grid8x8`) or layered swirling sprites; tune `LightInfluence`, `Squash`, and `RotSpeed`.
3. **Sparks / Wind Cuts / Forked Lightning:** High `Speed`, `Drag` (`3–8`), `Orientation = Enum.ParticleOrientation.VelocityParallel`, plus `Grid2x2` wind-cut blades and **Forked Branching Sky Lightning** (main diagonal bolt + 2–3 sub-branches + `Grid4x4` electric impact flash at strike points, `ZOffset = +1..+3`).
4. **3D Volumetric Depth (Traveling 16-Point Shockwaves & Vapor Wilson Rings):**
   - For wide-area explosions (`>150` studs), **never** rely on scaling a single flat mesh. Spawn a **16-Point Traveling Radial Shockwave Ring** (16 emitter nodes physically moving outward `20 → 270` studs in `RunService.Heartbeat`) churning out incandescent horizon fire + low rolling dark smoke lip + radial sparks!
   - Build **Wilson Condensation Clouds** as 3 stacked **feathery vapor emitter rings** (`smoke_main.dds`, horizontally squashed `0.75`), paired with glowing `SurfaceGui` Magic Circles (`LightInfluence = 0`) or procedural 3D Neon rune rings.
5. **Illumination & 3-Layer Sound Design:** Pulsed `PointLight` + 3-layer SFX (Charge Hum/Wind Roar → Sub-Bass Impact Boom → Lingering Thunder/Rumble).

### 3. The 5-Beat Ultimate VFX Timeline (5–7 Seconds, Not 0.5s!)
- **Beat 0 — Vacuum Implosion (`0.08–0.15s`):** Energy collapses inward before detonating (anticipation).
- **Beat 1 — Anime Impact Frame (`0.04–0.07s`):** High-contrast `ColorCorrectionEffect` flash + hitstop + violent decaying camera shake.
- **Beat 2 — Primary Expansion (`0.15–1.5s`):** Nuclear Plasma Dome + Sky-Piercing Energy Pillar + Inner Shockwaves.
- **Beat 3 — Atmospheric Secondary Phenomena (`0.2s–5.0s`):**
  - **3 Stacked Condensation Cloud Rings (Wilson Clouds)** rising above the dome.
  - **Dark-Silhouette Jagged Ground Shockwave Skirt** rolling outward with a glowing inner collar.
  - **Sky-to-Dome Jagged Lightning Strikes** (staggered bolts from storm height into the dome).
  - **Expanding Cyclone Wind (`ลมกรด`)** — 8 orbiting `Beam` + wind-cut particle arms expanding with the shockwave.
  - **Client Ballistic Debris Chunks** arcing outward and fading.
- **Beat 4 — Slow Lingering Aftermath (`3.0–7.0s`):** Slow dome fade, glowing ground Magic-Crater cooling down, rising dark smoke + drifting embers, and smooth `Lighting` restore.

### 4. Scale-Proportional & Client-Side Rules
- **Scale-Driven Constants:** Drive particle sizes, trail width, light range, overhead offset (`overheadY = diameter * 0.5 + 6.5`), and cutscene camera orbit radius (`camRadius = diameter * 1.6 + 6`) from a single `ORB_DIAMETER` constant.
- **Client-Side Only:** Never spawn or tween cosmetic VFX on the Server in gameplay. Fire `UnreliableRemoteEvent` (`VFXSignal`) to Clients.

---

## Part 3: Sourcing & Blending VFX from the Roblox Creator Store

Follow this exact **Search → Stage → Sanitize → Full-Tuple Extract → Blend → Cleanup** pipeline:

1. **Search:** Use `search_asset` (`Roblox_Studio` MCP). Ask user consent before cross-owner inventory inserts.
2. **Stage:** Insert into `Workspace._VFX_Staging` (`parentPath="game.Workspace._VFX_Staging"`). Never insert Store models directly into production folders.
3. **Mandatory Security Sanitization:** Immediately run `execute_luau` to destroy **every** `LuaSourceContainer` (`Script`, `LocalScript`, `ModuleScript`) inside `Workspace._VFX_Staging`.
4. **Full-Tuple Asset Extraction & Never Copy Raw Decal IDs:** Always inspect and record the complete tuple for every `ParticleEmitter`:
   `(Texture, FlipbookLayout, FlipbookMode, FlipbookFramerate, LightEmission, LightInfluence, Orientation, Squash)`.
   - **Never** assign a raw `Decal` Asset ID from `search_asset` to `ParticleEmitter.Texture` or `ImageLabel.Image` (throws `Asset type does not match requested type`). Only extract `.Texture` from working `ParticleEmitter`/`Beam` instances inside staged Models or verified `Image` assets, or use procedural 3D Neon rings.
   - If `FlipbookLayout ~= None`, you **must** preserve `FlipbookLayout`, `FlipbookMode`, and `FlipbookFramerate`.
5. **Cleanup, ContentId Audit & Visual Calibration:** Delete `Workspace._VFX_Staging`, check `get_console_output` for **zero** `failed due to:` (Asset type mismatch or Private Mesh permission) errors, wait `task.wait(0.8)` for live particles to populate, and visually verify contrast/balance with `screen_capture` (`Roblox_Studio`) / `capture_video` (`roblox-studio`).

## References
- Sanitizer, Full-Tuple Inspector, Universal `playHybridVFX` (Attachment/Part/Model), Glowing Magic Circle (`SurfaceGui`), Sky Lightning Bolt, Expanding Cyclone Wind (`ลมกรด`), Undo-Safe Map Scaffold & Lighting Presets: [hybrid-vfx-recipes.md](./references/hybrid-vfx-recipes.md)
