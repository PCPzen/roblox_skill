# Blender MCP Tuning & Stability Rules

Follow these mandatory rules whenever working with Blender via the `blender` MCP server in this workspace to keep 3D modeling, rigging, and Roblox FBX export fast, deterministic, and crash-free.

## 1. Tool-First Policy (Use Dedicated Tools Before `execute_blender_code`)
- Always inspect the scene with dedicated read-only tools first:
  - `get_objects_summary` (collection hierarchy, object names, types, selection, visibility)
  - `get_object_detail_summary` (mesh stats, modifiers, materials, transforms)
  - `get_blendfile_summary_path_info` / `get_blendfile_summary_datablocks`
- Use `search_api_docs` / `get_python_api_docs` / `search_manual_docs` whenever unsure about Blender 4.x/5.x `bpy` operator signatures or removed properties.
- Treat `execute_blender_code` as the builder/editor tool when no dedicated tool covers the operation.

## 2. Pre-Flight Scene & Mode Hygiene
- **Never call `bpy.ops.wm.read_factory_settings()`** — it unloads the Blender MCP add-on and drops the connection. Clear objects/collections cleanly via `bpy.data` instead.
- **Explicit Mode, Active Object & Selection:** Many `bpy.ops` operators silently fail or act on the wrong mesh if mode/active/selection are stale. Always set them explicitly before calling operators:
  ```python
  if bpy.context.mode != 'OBJECT':
      bpy.ops.object.mode_set(mode='OBJECT')
  bpy.ops.object.select_all(action='DESELECT')
  obj.select_set(True)
  bpy.context.view_layer.objects.active = obj
  ```
- **Capture Object References Immediately:** Blender auto-suffixes duplicate names (`.001`, `.002`). Keep Python references to created objects instead of re-fetching by assumed name.
- **Return Structured Data via `result`:** In `execute_blender_code`, assign a JSON-serializable dict to `result = {...}` instead of relying on `print()` output.

## 3. Blender 4.1+ & Geometry Safety
- **No `mesh.use_auto_smooth`:** Removed in Blender 4.1+. For crisp Low-Poly shading, use Flat Shading (`poly.use_smooth = False`) on rocks/dungeons/foliage, or Smooth Shading + Sharp Edges (`edge.smooth = False` / `Modifier` `"Smooth by Angle"` / `Weighted Normal`) on organic characters and monsters.
- **Always Flush `bmesh`:** When editing geometry in `bmesh`, flush back with `bm.to_mesh(mesh)` (Object Mode) or `bmesh.update_edit_mesh(mesh)` (Edit Mode) and call `bm.free()`.
- **Update Depsgraph & Check Rotation Mode:** Call `bpy.context.view_layer.update()` before reading world matrices (`obj.matrix_world`). Check `obj.rotation_mode` before writing `rotation_euler` vs `rotation_quaternion`.
- **Apply Transforms Before Export:** Apply Rotation & Scale (`scale == (1, 1, 1)`) and place origin at bottom-center `Z = 0` before FBX export to Roblox.

## 4. Mandatory Visual Self-Verification
- After creating, re-rigging, or shading any 3D asset:
  1. Check triangle count, outward normals, and weight limits (`<= 4` bones per vertex for rigged meshes).
  2. Frame the asset (`jump_to_view3d_object_by_name`) and capture a preview using `render_viewport_to_path` or `get_screenshot_of_area_as_image` to verify silhouette, proportions, shading, and palette colors before exporting `.fbx`.
