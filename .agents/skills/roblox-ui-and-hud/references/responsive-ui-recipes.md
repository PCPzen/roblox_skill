# Roblox Responsive UI & HUD Reference

## 1. Responsive Modal Container Builder (Scale + AspectRatio + Padding)

```lua
--!strict
local function createResponsiveModal(parent: Instance, name: string): CanvasGroup
	local modal = Instance.new("CanvasGroup")
	modal.Name = name
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	modal.Position = UDim2.fromScale(0.5, 0.5)
	modal.Size = UDim2.fromScale(0.55, 0.65)
	modal.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
	modal.BorderSizePixel = 0

	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1.45
	ratio.Parent = modal

	local sizeClamp = Instance.new("UISizeConstraint")
	sizeClamp.MinSize = Vector2.new(320, 220)
	sizeClamp.MaxSize = Vector2.new(820, 560)
	sizeClamp.Parent = modal

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = modal

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(90, 110, 160)
	stroke.Thickness = 2
	stroke.Transparency = 0.35
	stroke.Parent = modal

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0.05, 0)
	padding.PaddingBottom = UDim.new(0.05, 0)
	padding.PaddingLeft = UDim.new(0.04, 0)
	padding.PaddingRight = UDim.new(0.04, 0)
	padding.Parent = modal

	modal.Parent = parent
	return modal
end
```

---

## 2. Smooth Modal Open / Close & Button Spring Micro-Interaction

```lua
--!strict
local TweenService = game:GetService("TweenService")

local function toggleModal(modal: CanvasGroup, isOpen: boolean)
	local scale = modal:FindFirstChildOfClass("UIScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Parent = modal
	end

	if isOpen then
		modal.Visible = true
		modal.GroupTransparency = 1
		(scale :: UIScale).Scale = 0.92
		TweenService:Create(modal, TweenInfo.new(0.18, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			GroupTransparency = 0,
		}):Play()
		TweenService:Create(scale :: UIScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()
	else
		local t = TweenService:Create(modal, TweenInfo.new(0.14, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
			GroupTransparency = 1,
		})
		TweenService:Create(scale :: UIScale, TweenInfo.new(0.14, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
			Scale = 0.94,
		}):Play()
		t.Completed:Once(function()
			if modal.GroupTransparency >= 0.99 then
				modal.Visible = false
			end
		end)
		t:Play()
	end
end
```

---

## 3. Recommended `capture_device_matrix` Entries (`roblox-studio` MCP)

Use these 3 form factors to audit every new HUD or menu:
- **Desktop 1080p:** `resolution: { width: 1920, height: 1080 }`, `label: "Desktop-1080p"`
- **Phone Landscape:** `resolution: { width: 844, height: 390 }`, `label: "Phone-Landscape"`
- **Tablet Landscape:** `resolution: { width: 1024, height: 768 }`, `label: "Tablet-Landscape"`
