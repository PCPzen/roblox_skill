# Roblox Studio Map & Hybrid VFX Luau Recipes

## 1. Mandatory Creator Store VFX Sanitizer (Run via `execute_luau`)

Run this immediately after inserting any Creator Store model into `Workspace._VFX_Staging`:

```lua
local staging = workspace:FindFirstChild("_VFX_Staging")
if staging then
	local removed = 0
	for _, desc in ipairs(staging:GetDescendants()) do
		if desc:IsA("LuaSourceContainer") then
			desc:Destroy()
			removed += 1
		end
	end
	print("[VFX Sanitizer] Removed scripts:", removed)
end
```

---

## 2. Inspect & List Reusable VFX Layers in Staging

```lua
local staging = workspace:FindFirstChild("_VFX_Staging")
if staging then
	for _, desc in ipairs(staging:GetDescendants()) do
		if desc:IsA("ParticleEmitter") then
			print(string.format(
				"[Emitter] %s | Texture=%s | Flipbook=%s | LightEmission=%.2f | ZOffset=%.1f",
				desc:GetFullName(),
				desc.Texture,
				tostring(desc.FlipbookLayout),
				desc.LightEmission,
				desc.ZOffset
			))
		elseif desc:IsA("Beam") or desc:IsA("Trail") then
			print(string.format("[%s] %s | Texture=%s", desc.ClassName, desc:GetFullName(), desc.Texture))
		end
	end
end
```

---

## 3. Universal Hybrid VFX Trigger Function (Emit + Delay + Light Pulse)

Place emitters inside a single `Attachment` (or `Model` with `PrimaryPart`) and set `EmitCount` and `EmitDelay` attributes on each `ParticleEmitter`:

```lua
local TweenService = game:GetService("TweenService")

local function playHybridVFX(vfxTemplate: Instance, targetCFrame: CFrame, cleanupTime: number?)
	local clone = vfxTemplate:Clone()
	if clone:IsA("BasePart") then
		clone.CFrame = targetCFrame
		clone.Anchored = true
		clone.CanCollide = false
		clone.Transparency = 1
	elseif clone:IsA("Model") and clone.PrimaryPart then
		clone:PivotTo(targetCFrame)
	end
	clone.Parent = workspace

	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("ParticleEmitter") then
			local count = desc:GetAttribute("EmitCount") or 12
			local delaySec = desc:GetAttribute("EmitDelay") or 0
			if delaySec > 0 then
				task.delay(delaySec, function()
					if desc.Parent then
						desc:Emit(count)
					end
				end)
			else
				desc:Emit(count)
			end
		elseif desc:IsA("PointLight") then
			local peak = desc:GetAttribute("PeakBrightness") or desc.Brightness
			local fadeTime = desc:GetAttribute("FadeTime") or 0.35
			desc.Brightness = peak
			TweenService:Create(desc, TweenInfo.new(fadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Brightness = 0,
			}):Play()
		end
	end

	task.delay(cleanupTime or 3, function()
		if clone.Parent then
			clone:Destroy()
		end
	end)
end
```

---

## 4. Recommended Layer ZOffset & Color Hierarchy

| Layer | Role | `LightEmission` | `ZOffset` | Typical `Lifetime` |
| :--- | :--- | :---: | :---: | :---: |
| **Core Flash** | Instant impact pop | `1.0` | `+2` | `0.08 – 0.20s` |
| **Sparks / Streaks** | Fast directional energy | `0.8 – 1.0` | `+1` | `0.25 – 0.60s` |
| **Energy / Fire Body** | Flipbook main body | `0.5 – 0.9` | `0` | `0.35 – 0.85s` |
| **Smoke / Dark Wisps** | Contrast & volume | `0.0 – 0.2` | `-1` | `0.60 – 1.40s` |
| **Shockwave Mesh / Ring** | 3D spatial depth | Material `Neon` / `ForceField` | N/A (3D) | `0.20 – 0.45s` tween |

---

## 5. Modular Map Folder Scaffold (Luau)

```lua
local function ensureMapScaffold(mapName: string)
	local map = workspace:FindFirstChild(mapName) or Instance.new("Folder")
	map.Name = mapName
	map.Parent = workspace

	for _, sub in ipairs({"Geometry", "LightingParts", "VFX", "Spawns"}) do
		if not map:FindFirstChild(sub) then
			local f = Instance.new("Folder")
			f.Name = sub
			f.Parent = map
		end
	end
	return map
end
```
