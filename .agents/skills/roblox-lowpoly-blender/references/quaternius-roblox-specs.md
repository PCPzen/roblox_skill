# Quaternius-Style Low-Poly & Roblox Blender Reference

## 1. Asset Category Blueprints

### Monsters & Rigged Characters
- **Proportions:** Stylized hero/monster proportions (slightly larger head, hands, or shoulders for instant readability from Roblox third-person camera).
- **Geometry:** Block out limbs with 6–8 sided cylinders, exaggerate joints/claws/horns, keep face features bold (deep sockets, protruding brow/jaw) so they read clearly without high-res textures.
- **Weighting:** Always run `bpy.ops.object.vertex_group_limit_total(limit=4)` and `bpy.ops.object.vertex_group_normalize_all()` before FBX export.

### Trees & Nature (Low-Poly Stylized)
- **Trunk:** 5–6 sided tapered cylinder with 3–4 root flares at `Z = 0` and 2–3 angled branches.
- **Canopy:** 3–6 overlapping `icosphere` (`subdivisions=1` or `2`) or faceted cone tiers, slightly squashed and rotated irregularly with **Flat Shading**.
- **Color Palette:** 2–3 tones of bark brown + 2–3 tones of foliage green/autumn/fantasy hues for depth without extra geometry.

### Modular Dungeons
- **Grid Size:** Standardize modules to `4m × 4m` floor tiles (or `2m` half-tiles) and `4m` wall height so walls, arches, pillars, stairs, and corners snap cleanly in Roblox Studio.
- **Detail Tricks:** Extrude 10–15% of stone bricks slightly outward (`0.04–0.08m`) with beveled/tapered faces for crisp Low-Poly masonry silhouettes.
- **Collision Hint:** Keep collision geometry simple; in Roblox Studio set `CollisionFidelity = Box` or `Hull` for modular walls/floors to maximize performance.

---

## 2. Color Palette UV Helper (Blender Python)

Maps any `bmesh` face to a single crisp color cell in an `N×N` palette image (e.g., `8×8` swatches):

```python
def set_palette_uv(face, uv_layer, col, row, grid_size=8):
    """Assigns all loops of a face to the center of a color swatch (col, row)."""
    u = (col + 0.5) / grid_size
    v = 1.0 - (row + 0.5) / grid_size
    for loop in face.loops:
        loop[uv_layer].uv = (u, v)
```

---

## 3. Standard Roblox FBX Export Snippet

```python
import bpy

def export_roblox_fbx(filepath, include_armature=True, bake_anim=False):
    obj_types = {'ARMATURE', 'MESH'} if include_armature else {'MESH'}
    bpy.ops.export_scene.fbx(
        filepath=filepath,
        use_selection=True,
        global_scale=1.0,
        apply_unit_scale=True,
        apply_scale_options='FBX_SCALE_NONE',
        bake_space_transform=False,
        object_types=obj_types,
        mesh_smooth_type='FACE',
        add_leaf_bones=False,
        primary_bone_axis='Y',
        secondary_bone_axis='X',
        axis_forward='-Z',
        axis_up='Y',
        bake_anim=bake_anim,
        path_mode='COPY',
        embed_textures=True,
    )
```
