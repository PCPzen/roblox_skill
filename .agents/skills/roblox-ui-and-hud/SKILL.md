---
name: roblox-ui-and-hud
description: >-
  Use when designing, building, animating, or auditing responsive Roblox ScreenGui
  HUDs, menus, inventories, health bars, or skill hotbars that scale cleanly
  across PC, tablet, mobile, and console using Scale, UIAspectRatioConstraint,
  TweenService, and multi-device verification.
---

# Roblox Responsive UI & HUD Skill

Build crisp, modern, multi-device Roblox interfaces (`ScreenGui`) that never clip, overlap, or shrink awkwardly on mobile phones, tablets, ultrawide monitors, or consoles.

## When to Use
- Creating HUDs (health/stamina bars, skill hotbars, boss HP bars, quest trackers), shop/inventory modals, or main menus.
- Fixing UI that looks fine on Studio desktop viewport but breaks on mobile/tablet screens.
- Adding smooth `TweenService` hover/press/open/close micro-interactions and `CanvasGroup` transitions.

---

## Core Responsive UI Rules

1. **`Scale` First, Never Hardcode Pixel `Offset` for Layout:**
   - Size and position containers using `UDim2.fromScale(x, y)` + `AnchorPoint` (e.g., `Vector2.new(0.5, 0.5)` for centered modals, `Vector2.new(0.5, 1)` for bottom hotbars).
   - Use `UIAspectRatioConstraint` on icons, slots, and circular buttons so they never stretch on ultrawide or narrow screens.
   - Use `UISizeConstraint` (`MinSize` / `MaxSize`) to keep touch targets readable on phones (`>= 44×44 px` tap target) without becoming huge on 4K monitors.
2. **Automatic Flow Layouts:**
   - Use `UIListLayout` / `UIGridLayout` + `UIPadding` instead of manually positioning sibling buttons or inventory slots.
   - Enable `AutomaticSize` on dynamic tooltips and toast notifications.
3. **Safe Area & Topbar Respect:**
   - Set `ScreenGui.IgnoreGuiInset = false` for standard HUDs (respects Roblox topbar) or `ScreenGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets` for full-bleed overlays.
   - Set `ScreenGui.ResetOnSpawn = false` on persistent HUDs/menus so they don't reset or leak connections on respawn.
4. **Clean Typography & Polish:**
   - Use `TextScaled = true` paired with `UITextSizeConstraint` (`MinTextSize`, `MaxTextSize`) so text never becomes microscopic or oversized.
   - Combine `UICorner`, subtle `UIStroke`, and `UIGradient` for clean modern game UI without heavy bitmap assets.
   - Use `CanvasGroup` for smooth group opacity (`GroupTransparency`) fade-in/out on modals and popups.

---

## Workflow Steps

1. **Build Hierarchy via Luau (Undo-Safe):** Wrap Studio UI builder scripts in `ChangeHistoryService:TryBeginRecording()` / `FinishRecording()` and place templates in `StarterGui` or `ReplicatedStorage.UI`.
2. **Wire Micro-Interactions:** Use the `TweenService` button & modal helper in [responsive-ui-recipes.md](./references/responsive-ui-recipes.md).
3. **Mandatory Multi-Device Verification:**
   - Use `capture_device_matrix` (`roblox-studio` MCP) to capture side-by-side screenshots across Desktop, Phone (Landscape), and Tablet in one call, OR invoke `skill(skill_name="rbx-device-simulator-lua", studio_id=...)` (`Roblox_Studio` MCP).
   - Confirm zero clipping, zero text overflow, and readable tap targets on every device before finishing.

## References
- Responsive Modal/HUD Builder, `TweenService` Micro-Interactions & Device Matrix Preset: [responsive-ui-recipes.md](./references/responsive-ui-recipes.md)
