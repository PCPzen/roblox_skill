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

## Part 2: AAA Anime VFX Architecture (5 Layers × 5 Beats × 70/20/10 Contrast)

### 1. Anime Value Contrast Law (70/20/10 Rule — Never Make Flat Glow-Blobs!)
If every layer is `Neon` + `LightEmission = 1`, explosions wash out into a flat white-colored blob. Always enforce contrast:
- **Zero Opaque Neon Primitives Rule:** **Never** use opaque `PartType.Ball` or `PartType.Cylinder` (`Material = Neon`) for explosion cores, smoke domes, or Wilson condensation clouds — they read as flat plastic marshmallows. Always use **Volumetric Flipbook Emitters + Translucent 3D Cloud Meshes (`Transparency >= 0.35`)** and feathery vapor ring emitters (`smoke_main.dds`).
- **10% Blinding Core:** Pure white hot center (`LightEmission = 1`, `ZOffset = +2..+3`).
- **30% Saturated Accent Energy:** Cyan/Red/Gold plasma (`Neon` / `ForceField`, `ZOffset = 0..+1`).
- **60% Dark Silhouette Contrast & Smoke Over-Occlusion Guardrail:** Dark storm-colored rolling ground shockwave lip (`ZOffset = -1`, `LightInfluence = 0.85–0.95`) + temporary blood-crimson/storm `Atmosphere` (`Haze = 6.5`, `Density = 0.44`) & `ColorCorrectionEffect` darkening. **Guardrail:** Keep foreground dark ground-lip smoke low and semi-transparent (`Size = 12–28`, `Squash = 0.55`, `Transparency = 0.35–0.48`, `Acceleration.Y <= 2`) so it sculpts silhouette contrast without swallowing the blinding fire front behind it!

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
