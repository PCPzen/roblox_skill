---
name: roblox-lowpoly-blender
description: >-
  Use when creating, rigging, animating, or adapting Quaternius-style CC0
  high-quality Low-Poly 3D models (monsters, rigged animated characters, trees,
  foliage, modular dungeons, and props) in Blender for Roblox Studio.
---

# Roblox Low-Poly 3D Modeling & Quaternius CC0 Pipeline (Blender)

Build or adapt crisp, game-ready **Quaternius-style CC0 Low-Poly** assets (monsters, rigged + animated characters, trees, and modular dungeons) in Blender and export them cleanly for Roblox Studio.

## When to Use
- Creating original Low-Poly characters, monsters, trees, or modular dungeon kits in Blender for Roblox.
- Importing, cleaning up, re-rigging, or optimizing free CC0 packs from [Quaternius](https://quaternius.com) (`.fbx`, `.gltf`, `.glb`, `.obj`) for Roblox Studio.
- Applying Low-Poly Color Palette UV mapping, R15/Custom rigging, and Roblox-compliant FBX export.

## Core Standards & Budgets
1. **Triangle Budgets (Roblox Limits):**
   - **Characters / Monsters:** `2,500 – 8,000` tris (hard limit `10,000` per MeshPart, `4,000` for UGC Accessories).
   - **Trees & Foliage:** `300 – 1,800` tris (tapered trunk + flared roots + layered stylized icosphere/cone canopy clusters).
   - **Modular Dungeon Tiles & Props:** `100 – 1,500` tris, snapped to a uniform grid (`2m` or `4m` modules) with seams aligned cleanly.
2. **Quaternius Low-Poly Visual Language:**
   - **Silhouette first:** Exaggerated readable proportions (chunky limbs, clear weapon/horn silhouettes, tapered bevels).
   - **Shading:** Use **Flat Shading** on rocks, dungeon masonry, weapons, and stylized foliage; use **Smooth Shading + Sharp Edges** (or `Weighted Normal`) on organic monsters and characters.
   - **Color Palette Atlas (Zero Blurry Textures):** Use a compact flat-color palette texture (`64×64` or `256×256` PNG) and collapse each face's UVs into its target color swatch. This keeps draw calls and memory tiny while producing razor-sharp Low-Poly colors in Roblox.
3. **Topology & Cleanliness:**
   - Watertight manifold geometry where possible; recalculate normals outward (`bmesh.ops.recalc_face_normals`).
   - Place the object Origin/Pivot at the **bottom center (`Z = 0`)** for props, trees, dungeons, and characters.
   - Apply rotation and scale before export (`scale = (1, 1, 1)`).

## Workflow Steps

### 1. Choose Creation Mode
- **Mode A — Adapt a Quaternius CC0 Asset:**
  1. Import the downloaded `.gltf`/`.glb`/`.fbx` into Blender.
  2. Check triangle count, merge duplicate vertices (`Remove Doubles` / `Merge by Distance`), and verify outward normals.
  3. Normalize scale (target humanoid height ≈ `1.7–1.8m` in Blender or match project stud convention) and set origin to base `(0, 0, 0)`.
  4. Verify bone hierarchy and limit vertex weights to **max 4 bone influences per vertex** (`bpy.ops.object.vertex_group_limit_total(limit=4)`), which Roblox requires.
- **Mode B — Build Original Low-Poly in Blender:**
  - If the `blender` MCP (`blender_blender`) is connected, execute directly in Blender (never call `read_factory_settings()`, which unloads the MCP add-on).
  - Otherwise, run a headless Blender Python script (`blender --background --python <script.py>`).
  - Use the category guidelines in [Quaternius & Roblox Specs](./references/quaternius-roblox-specs.md) for Monsters, Rigged Characters, Trees, and Modular Dungeons.

### 2. Rigging & Animation (Characters & Monsters)
- **Humanoid (Roblox R15):** Use exact R15 bone names (`HumanoidRootPart`, `LowerTorso`, `UpperTorso`, `Head`, `LeftUpperArm`, `LeftLowerArm`, `LeftHand`, `RightUpperArm`, `RightLowerArm`, `RightHand`, `LeftUpperLeg`, `LeftLowerLeg`, `LeftFoot`, `RightUpperLeg`, `RightLowerLeg`, `RightFoot`).
- **Custom Monster Rig:** Root at `(0, 0, 0)` -> `Root` -> `Torso` -> limbs, tail, jaw, wings.
- **Animations:** Store each clip (Idle, Walk, Run, Attack, Hit, Death) as a clean Blender Action / NLA strip at `30 FPS`, looping seamlessly (`frame_start` pose == `frame_end` pose).

### 3. Export for Roblox Studio (`.fbx`)
Use these exact FBX settings to avoid sideways models, missing textures, or extra leaf bones:
- `object_types={'ARMATURE', 'MESH'}` (or `{'MESH'}` for static props/dungeons)
- `add_leaf_bones=False`
- `apply_scale_options='FBX_SCALE_NONE'`
- `mesh_smooth_type='FACE'`
- `primary_bone_axis='Y'`, `secondary_bone_axis='X'`
- `axis_forward='-Z'`, `axis_up='Y'`
- `bake_anim=True` (only when exporting animations)
- `path_mode='COPY'`, `embed_textures=True` (embeds the tiny Color Palette PNG directly into the FBX).

### 4. Verification Checklist
Before finishing, always verify:
1. Triangle count is within Roblox budget.
2. Render a quick 3/4 preview image in Blender and visually inspect silhouette, proportions, shading, and colors.
3. Confirm `.fbx` exported cleanly without errors.
4. When importing into Roblox Studio, use the Roblox `rbx-import-asset` skill (and `rbx-ugc-validation` if it is a UGC item).

## References
- Detailed Blender Python snippets (Color Palette UV helper, Modular Dungeon grid, Tree generator, FBX export preset): [quaternius-roblox-specs.md](./references/quaternius-roblox-specs.md)
