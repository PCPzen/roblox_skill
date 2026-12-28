---
name: roblox-map-and-vfx
description: >-
  Use when building maps or environments with Luau code in Roblox Studio, or
  when creating rich, multi-dimensional hybrid VFX by sourcing, sanitizing, and
  blending ParticleEmitters, Beams, Trails, Lights, and MeshVFX from the Roblox
  Creator Store.
---

# Roblox Studio Map Builder & Hybrid Layered VFX Skill

Create structured Roblox maps via Luau and craft rich, multi-dimensional **Hybrid VFX (VFX แบบผสมผสาน)** by sourcing high-quality particle/VFX assets from the Roblox Creator Store, sanitizing them safely, and layering their best textures and emitters with custom Beams, Trails, MeshVFX, and Lighting into your own reusable VFX library.

## When to Use
- Writing Luau code to procedurally generate, organize, or light maps/dungeons/arenas in Roblox Studio.
- Searching the Roblox Creator Store for VFX / Particle assets, inspecting and sanitizing them, and blending multiple effects into a custom high-impact VFX.
- Building reusable VFX modules (`ReplicatedStorage.VFX`) triggered via `Emit()` and `TweenService`.

---

## Part 1: Map Generation & Organization in Roblox Studio (Luau)

1. **Clean Hierarchy:** Organize generated maps under a root `Folder` in `Workspace`:
   - `Workspace.Map/Geometry` (floors, walls, modular props)
   - `Workspace.Map/LightingParts` (torches, neon fixtures, light anchors)
   - `Workspace.Map/VFX` (ambient fog, fireflies, dust motes, portals)
   - `Workspace.Map/Spawns` (`SpawnLocation` or spawn markers)
2. **Grid-Snapped Procedural Luau:**
   - Use consistent stud grids (e.g., `4`, `8`, or `16` studs) and anchor all static parts (`part.Anchored = true`).
   - Tag interactive or theme elements with `CollectionService:AddTag(inst, "TagName")`.
   - Set `CollisionFidelity` appropriately on `MeshPart`s (`Box` for walls/floors, `Default`/`Hull` for complex props).
3. **Atmosphere & Mood:**
   - Configure `Lighting` (`Ambient`, `OutdoorAmbient`, `Brightness`, `ClockTime`, `Technology = Enum.Technology.Future` or `ShadowMap`), plus `Atmosphere`, `BloomEffect`, and `ColorCorrectionEffect` so maps and VFX pop with depth.

---

## Part 2: Hybrid / Layered VFX Workflow (VFX แบบผสมผสาน)

Never settle for a single flat `ParticleEmitter`. Achieve depth, volume, and AAA feel by combining **5 complementary layers** inside a single container (`Attachment` or anchored invisible `Part`):

1. **Core / Impact Flash:** Short lifetime (`0.08–0.22s`), `LightEmission = 1`, `ZOffset = 2`, crisp radial glow or star flare that pops in size quickly.
2. **Primary Body (Fire / Energy / Magic / Smoke):** Flipbook texture (`FlipbookLayout = Grid2x2 / Grid4x4 / Grid8x8`) or layered wispy sprites; tune `LightInfluence` (`0` for glowing energy, `0.6–1.0` for dark smoke) and `Squash` + `RotSpeed`.
3. **Sparks / Embers / Streaks:** High `Speed`, `Drag` (`3–8`), `Orientation = Enum.ParticleOrientation.VelocityParallel`, elongated `Squash`, and subtle `Acceleration` (gravity or updraft).
4. **3D Depth (MeshVFX / Shockwave Ring):** Expanding `MeshPart` (slash arc, ring, impact dome, tornado cone) animated with `TweenService` (`Size`, `Transparency`, `CFrame` spin) to give true 3D silhouette alongside 2D particles.
5. **Motion & Illumination:** `Beam` / `Trail` (for slashes, beams, swirling ribbons) + dynamic `PointLight` (pulsed on impact and tweened smoothly to `Brightness = 0`).

---

## Part 3: Sourcing & Blending VFX from the Roblox Creator Store

Follow this exact **Search → Stage → Sanitize → Extract & Blend → Cleanup** pipeline:

### Step 1: Search the Creator Store
Use `search_assets` (`robloxstudio` MCP) or `search_asset` (`Roblox_Studio` MCP) with targeted queries:
- Examples: `"VFX Pack"`, `"Hit Effect"`, `"Anime Slash VFX"`, `"Magic Aura Particle"`, `"Fire Smoke Flipbook"`, `"Shockwave VFX"`.
- Check results with `get_asset_details` before inserting.

### Step 2: Insert into a Temporary Staging Folder
- Create `Workspace._VFX_Staging` and insert candidate assets into it using `insert_asset`.
- Never insert Store models directly into production folders (`ReplicatedStorage.VFX` or `Workspace.Map`).

### Step 3: Mandatory Security Sanitization
Immediately run Luau (`execute_luau`) on `Workspace._VFX_Staging` to **strip all executable scripts** before inspecting or reusing anything:
- Delete every `Script`, `LocalScript`, and untrusted `ModuleScript` (and any `Require`/obfuscated loaders).
- Keep only pure visual instances: `ParticleEmitter`, `Beam`, `Trail`, `PointLight`, `SpotLight`, `Attachment`, `MeshPart`, `SpecialMesh`, `Decal`, `Texture`, `Sound`.

### Step 4: Extract, Blend & Re-theme into Your Own VFX
- Inspect the staged `ParticleEmitter`s and `Beam`s (`Texture`, `FlipbookLayout`, `FlipbookFramerate`, `Color`, `Size`, `Transparency`, `Squash`, `LightEmission`).
- Pick the strongest layers from **2 or more** Store assets (for example: *Flipbook Smoke* from Asset A + *Energy Sparks* from Asset B + *Impact Ring* from Asset C) and clone them into a single clean `Attachment` inside `ReplicatedStorage.VFX.<YourVFXName>`.
- **Unify the art direction:**
  - Harmonize `Color` (`ColorSequence`) across all layers (e.g., bright white/cyan core → saturated mid-tone → dark fade-out).
  - Stagger `ZOffset` (`Core = 2`, `Sparks = 1`, `Energy = 0`, `Smoke = -1`) so bright cores are never buried behind smoke.
  - Add a `PointLight` and/or `MeshPart` shockwave/slash for true 3D dimensionality.
  - Add custom attributes (`EmitCount`, `EmitDelay`) on each emitter so a single Luau trigger function can fire the entire layered effect cleanly.

### Step 5: Cleanup & Visual Verification
1. Delete `Workspace._VFX_Staging` once extraction is complete.
2. Trigger the blended VFX in Studio via `execute_luau` (calling `:Emit(emitCount)` and tweening any `PointLight` / `MeshPart`).
3. Visually verify with `capture_screenshot` or `screen_capture` to confirm layering, brightness, color harmony, and depth.

## References
- Ready-to-use Luau recipes (Store Sanitizer, Hybrid VFX Trigger Module, Multi-Layer Emitter Builder, Procedural Map Grid Template): [hybrid-vfx-recipes.md](./references/hybrid-vfx-recipes.md)
