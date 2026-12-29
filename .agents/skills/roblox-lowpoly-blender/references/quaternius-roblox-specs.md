# Quaternius-Style Low-Poly & Roblox Blender Reference

## 1. Asset Category Blueprints & Scale Table

| Asset Category | Blender Target Size | Roblox Studs (`1 stud ≈ 0.28 m`) | Triangle Budget | Shading |
| :--- | :---: | :---: | :---: | :--- |
| **Humanoid R15** | `1.68 – 1.80 m` tall | `6.0 – 6.4 studs` | `2,500 – 8,000` | Smooth + Sharp Edges |
| **Boss / Monster** | `2.5 – 4.5 m` tall | `9 – 16 studs` | `3,000 – 8,500` | Smooth + Sharp Edges |
| **Trees & Foliage** | `3.5 – 6.0 m` tall | `12.5 – 21 studs` | `300 – 1,800` | Flat Shading |
| **Modular Dungeon Tile** | `2 m` or `4 m` grid | `~7.1` or `~14.3 studs` | `100 – 1,500` | Flat Shading |

### Monsters & Rigged Characters
- **Proportions:** Stylized hero/monster proportions (slightly larger head, hands, or shoulders for instant readability from Roblox's third-person camera).
- **Geometry:** Block out limbs with 6–8 sided cylinders, exaggerate joints/claws/horns, keep facial silhouettes bold (deep eye sockets, protruding brow/jaw).

### Trees & Nature
- **Trunk:** 5–6 sided tapered cylinder with 3–4 root flares at `Z = 0` and 2–3 angled branches.
- **Canopy:** 3–6 overlapping `icosphere` (`subdivisions=1` or `2`) or faceted cone tiers, slightly squashed and rotated irregularly with **Flat Shading**.

### Modular Dungeons
- **Grid:** Standardize to `4 m × 4 m` floor tiles (`2 m` half-tiles) and `4 m` wall height so walls, arches, pillars, stairs, and corners snap cleanly.
- **Detail Tricks:** Extrude 10–15% of stone bricks slightly outward (`0.04 – 0.08 m`) with tapered faces for crisp Low-Poly silhouettes.
- **Studio Collision:** Set `CollisionFidelity = Enum.CollisionFidelity.Box` (or `Hull`) on modular walls/floors in Roblox Studio.

---

## 2. Color Palette Material & UV Helper (Blender 4.1+ Safe)

Creates a razor-sharp palette material (`Closest` interpolation prevents color bleeding) and maps any `bmesh` face to cell `(col, row)` in an `N×N` palette PNG:

```python
import bpy

def create_palette_material(mat_name: str, image_path: str, roughness: float = 0.85):
    mat = bpy.data.materials.get(mat_name) or bpy.data.materials.new(name=mat_name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    tex = nt.nodes.new("ShaderNodeTexImage")

    img = bpy.data.images.load(image_path, check_existing=True)
    tex.image = img
    tex.interpolation = 'Closest'  # Crisp flat Low-Poly swatches, zero blur

    bsdf.inputs["Roughness"].default_value = roughness
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat

def set_palette_uv(face, uv_layer, col: int, row: int, grid_size: int = 8):
    """Assigns all loops of a bmesh face to the center of a color swatch (col, row)."""
    u = (col + 0.5) / grid_size
    v = 1.0 - (row + 0.5) / grid_size
    for loop in face.loops:
        loop[uv_layer].uv = (u, v)
```

---

## 3. Blender 4.1+ Shading Helper (Replaces Removed Auto-Smooth)

```python
import bpy, bmesh, math

def apply_lowpoly_shading(mesh_obj, flat: bool = True, sharp_angle_deg: float = 40.0):
    mesh = mesh_obj.data
    if flat:
        mesh.polygons.foreach_set("use_smooth", [False] * len(mesh.polygons))
        mesh.update()
        return

    # Organic smooth shading + sharp crease edges (safe in Blender 4.1+)
    mesh.polygons.foreach_set("use_smooth", [True] * len(mesh.polygons))
    bm = bmesh.new()
    bm.from_mesh(mesh)
    threshold = math.radians(sharp_angle_deg)
    for edge in bm.edges:
        if len(edge.link_faces) == 2:
            edge.smooth = edge.calc_face_angle(0.0) < threshold
        else:
            edge.smooth = False
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
```

---

## 4. Pre-Export Validator & Roblox FBX Export Preset

Always validate geometry, origin, transforms, and bone weights before exporting:

```python
import bpy, bmesh
from mathutils import Vector

def prepare_and_export_roblox_fbx(
    filepath: str,
    mesh_objs: list,
    armature_obj=None,
    bake_anim: bool = False,
    tri_budget: int = 10000,
) -> dict:
    if bpy.context.mode != 'OBJECT':
        bpy.ops.object.mode_set(mode='OBJECT')

    total_tris = 0
    for obj in mesh_objs:
        bpy.ops.object.select_all(action='DESELECT')
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj

        # 1. Apply rotation & scale
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)

        # 2. Recalculate outward normals & count triangles
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        total_tris += len(bm.faces)
        bm.free()

        # 3. Limit vertex weights to max 4 bones (Roblox requirement)
        if obj.vertex_groups:
            bpy.ops.object.vertex_group_limit_total(limit=4)
            bpy.ops.object.vertex_group_normalize_all(lock_active=False)

    # 4. Select exact export targets
    bpy.ops.object.select_all(action='DESELECT')
    for obj in mesh_objs:
        obj.select_set(True)
    if armature_obj is not None:
        armature_obj.select_set(True)
        bpy.context.view_layer.objects.active = armature_obj
    elif mesh_objs:
        bpy.context.view_layer.objects.active = mesh_objs[0]

    obj_types = {'ARMATURE', 'MESH'} if armature_obj is not None else {'MESH'}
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

    return {
        "exported": filepath,
        "total_tris": total_tris,
        "within_budget": total_tris <= tri_budget,
        "has_armature": armature_obj is not None,
    }
```
