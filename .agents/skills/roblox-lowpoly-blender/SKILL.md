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
- Applying Low-Poly Color Palette UV mapping, Blender 4.1+ shading, R15/Custom rigging, and Roblox-compliant FBX export.

## Core Standards & Budgets
1. **Triangle Budgets (Roblox Limits):**
   - **Characters / Monsters:** `2,500 – 8,000` tris (hard limit `10,000` per MeshPart, `4,000` for UGC Accessories).
   - **Trees & Foliage:** `300 – 1,800` tris (tapered trunk + flared roots + layered stylized icosphere/cone canopy clusters).
   - **Modular Dungeon Tiles & Props:** `100 – 1,500` tris, snapped to a uniform grid (`2m` or `4m` modules) with seams aligned cleanly.
2. **Scale Convention (Blender Meters ↔ Roblox Studs):**
   - Roblox standard ratio: **`1 stud ≈ 0.28 m`** (`1 m ≈ 3.57 studs`).
   - Standard Roblox R15 humanoid height is `~5.5 – 6.25 studs` (`~1.6 – 1.8 m` in Blender). Keep unit scale at `1.0` meters in Blender and select the matching scale preset in Roblox Studio's 3D Importer (`Studs` vs `Meters`).
3. **Quaternius Low-Poly Visual Language:**
   - **Silhouette first:** Exaggerated readable proportions (chunky limbs, clear weapon/horn silhouettes, tapered bevels).
   - **Shading (Blender 4.1+ Safe):** Do **not** use the removed `mesh.use_auto_smooth` property. Use **Flat Shading** on rocks, dungeon masonry, weapons, and stylized foliage; use **Smooth Shading + Sharp Edges** (`edge.smooth = False` or `Smooth by Angle` / `Weighted Normal` modifier) on organic monsters and characters.
   - **Color Palette Atlas (Zero Blurry Textures):** Use a compact flat-color palette texture (`64×64` or `256×256` PNG) with `ImageTexture.interpolation = 'Closest'`, `Roughness = 0.85`, and collapse each face's UVs into its target color swatch.
4. **Topology & Cleanliness:**
   - Watertight manifold geometry where possible; recalculate normals outward (`bmesh.ops.recalc_face_normals`).
   - Place the object Origin/Pivot at the **bottom center (`Z = 0`)** for props, trees, dungeons, and characters.
   - Apply rotation and scale before export (`scale == (1, 1, 1)`).

## Workflow Steps

### 1. Choose Creation Mode
- **Mode A — Adapt a Quaternius CC0 Asset:**
  1. Inspect the scene with `get_objects_summary` (`blender` MCP), then import `.gltf`/`.glb`/`.fbx`.
  2. Check triangle count, merge duplicate vertices (`Merge by Distance`), and recalculate outward normals.
  3. Normalize scale (humanoid height `~1.7–1.8 m`) and set origin to base `(0, 0, 0)`.
  4. Verify bone hierarchy and limit vertex weights to **max 4 bone influences per vertex** (`bpy.ops.object.vertex_group_limit_total(limit=4)` + `vertex_group_normalize_all()`), explicitly setting Object Mode + active Mesh first.
- **Mode B — Build Original Low-Poly in Blender:**
  - Use the connected `blender` MCP (`execute_blender_code` returning a `result` dict; never call `read_factory_settings()`).
  - If Blender MCP is offline, run headless (`blender --background --python <script.py>`).
  - Follow the category blueprints and Python helpers in [quaternius-roblox-specs.md](./references/quaternius-roblox-specs.md).

### 2. Rigging & Animation (Characters & Monsters)
- **Humanoid (Roblox R15):** Use exact R15 bone names (`HumanoidRootPart`, `LowerTorso`, `UpperTorso`, `Head`, `LeftUpperArm`, `LeftLowerArm`, `LeftHand`, `RightUpperArm`, `RightLowerArm`, `RightHand`, `LeftUpperLeg`, `LeftLowerLeg`, `LeftFoot`, `RightUpperLeg`, `RightLowerLeg`, `RightFoot`).
- **Custom Monster Rig:** Root at `(0, 0, 0)` -> `Root` -> `Torso` -> limbs, tail, jaw, wings.
- **Animations:** Store each clip (`Idle`, `Walk`, `Run`, `Attack`, `Hit`, `Death`) as a clean Blender Action / NLA strip at `30 FPS`, looping seamlessly (`frame_start` pose == `frame_end` pose).

### 3. Validate & Export for Roblox Studio (`.fbx`)
Run the **Pre-Export Validator** in [quaternius-roblox-specs.md](./references/quaternius-roblox-specs.md) before exporting with these exact FBX settings:
- Explicit selection of target Mesh(es) + Armature before `use_selection=True`
- `object_types={'ARMATURE', 'MESH'}` (or `{'MESH'}` for static props/dungeons)
- `add_leaf_bones=False`, `apply_scale_options='FBX_SCALE_NONE'`, `mesh_smooth_type='FACE'`
- `primary_bone_axis='Y'`, `secondary_bone_axis='X'`, `axis_forward='-Z'`, `axis_up='Y'`
- `bake_anim=True` (only when exporting animations)
- `path_mode='COPY'`, `embed_textures=True`

### 4. Verification Checklist
1. Confirm triangle count is within Roblox budget and normals face outward.
2. Frame the object (`jump_to_view3d_object_by_name`) and capture a 3/4 preview via `render_viewport_to_path` or `get_screenshot_of_area_as_image` (`blender` MCP) to visually verify silhouette, proportions, shading, and palette colors.
3. Confirm `.fbx` exported cleanly without errors.
4. When checking Roblox import or UGC requirements in Studio, consult `get_roblox_docs` (`roblox-studio`) or `skill(skill_name="rbx-docs-search", studio_id=...)` (`Roblox_Studio`).

## References
- Blender 4.1+ Shading, Palette Material Builder, Pre-Export Validator & FBX Export Preset: [quaternius-roblox-specs.md](./references/quaternius-roblox-specs.md)
