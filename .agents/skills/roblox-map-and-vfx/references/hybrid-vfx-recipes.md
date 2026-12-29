# Roblox Studio Map & AAA Anime Hybrid VFX Luau Recipes

## 1. Mandatory Creator Store VFX Sanitizer (Run via `execute_luau`)

Run immediately after inserting any Creator Store model into `Workspace._VFX_Staging`:

```lua
--!strict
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

## 2. Full-Tuple VFX Inspector (Preserves Flipbook & Orientation Fidelity)

Always extract the full property tuple before deleting `_VFX_Staging` so Flipbook emitters (`Grid2x2`, `Grid4x4`, `Grid8x8`) never render as broken sprite sheets:

```lua
--!strict
local staging = workspace:FindFirstChild("_VFX_Staging")
if staging then
	for _, desc in ipairs(staging:GetDescendants()) do
		if desc:IsA("ParticleEmitter") and desc.Texture ~= "" then
			print(string.format(
				"[PE] %s | Tex=%s | Flip=%s (%s, %.0f-%.0f) | LE=%.2f | LI=%.2f | Ori=%s",
				desc.Name,
				desc.Texture,
				tostring(desc.FlipbookLayout),
				tostring(desc.FlipbookMode),
				desc.FlipbookFramerate.Min,
				desc.FlipbookFramerate.Max,
				desc.LightEmission,
				desc.LightInfluence,
				tostring(desc.Orientation)
			))
		elseif desc:IsA("Beam") or desc:IsA("Trail") or desc:IsA("Decal") then
			print(string.format("[%s] %s | Tex=%s", desc.ClassName, desc.Name, desc.Texture))
		elseif desc:IsA("MeshPart") and desc.MeshId ~= "" then
			print(string.format("[MeshPart] %s | Mesh=%s | Tex=%s", desc.Name, desc.MeshId, desc.TextureID))
		end
	end
end
```

---

## 3. Universal Hybrid VFX Trigger (Supports `Attachment`, `BasePart`, `Model`, MeshVFX & Sound)

```lua
--!strict
local TweenService = game:GetService("TweenService")

local function playHybridVFX(vfxTemplate: Instance, targetCFrame: CFrame, cleanupTime: number?)
	local root: Instance
	local clone = vfxTemplate:Clone()

	if clone:IsA("Attachment") then
		-- Attachments MUST live under Terrain or a BasePart (never directly under Workspace)
		clone.WorldCFrame = targetCFrame
		clone.Parent = workspace.Terrain
		root = clone
	elseif clone:IsA("BasePart") then
		clone.CFrame = targetCFrame
		clone.Anchored = true
		clone.CanCollide = false
		clone.CanTouch = false
		clone.CanQuery = false
		clone.CastShadow = false
		clone.Transparency = 1
		clone.Parent = workspace
		root = clone
	elseif clone:IsA("Model") then
		clone:PivotTo(targetCFrame)
		clone.Parent = workspace
		root = clone
	else
		clone:Destroy()
		warn("[playHybridVFX] Unsupported template class:", vfxTemplate.ClassName)
		return
	end

	for _, desc in ipairs(root:GetDescendants()) do
		if desc:IsA("ParticleEmitter") then
			local count = (desc:GetAttribute("EmitCount") :: number?) or 12
			local delaySec = (desc:GetAttribute("EmitDelay") :: number?) or 0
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
			local peak = (desc:GetAttribute("PeakBrightness") :: number?) or desc.Brightness
			local fadeTime = (desc:GetAttribute("FadeTime") :: number?) or 0.35
			desc.Brightness = peak
			TweenService:Create(desc, TweenInfo.new(fadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Brightness = 0,
			}):Play()
		elseif desc:IsA("MeshPart") and desc:GetAttribute("Shockwave") then
			local endScale = (desc:GetAttribute("EndScale") :: number?) or 3.5
			local tweenTime = (desc:GetAttribute("TweenTime") :: number?) or 0.3
			desc.Anchored = true
			desc.CanCollide = false
			desc.CanTouch = false
			desc.CanQuery = false
			desc.CastShadow = false
			TweenService:Create(desc, TweenInfo.new(tweenTime, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Size = desc.Size * endScale,
				Transparency = 1,
			}):Play()
		elseif desc:IsA("Sound") then
			desc:Play()
		end
	end

	task.delay(cleanupTime or 3, function()
		if root.Parent then
			root:Destroy()
		end
	end)
end
```

---

## 4. Client-Side VFX Replication Pattern (Production Games)

```lua
-- Server: fire lightweight cosmetic signal (never tween VFX on Server)
local vfxRemote = game:GetService("ReplicatedStorage").Remotes.VFXSignal :: UnreliableRemoteEvent
vfxRemote:FireAllClients("AnimeSlash", hitCFrame)

-- Client (StarterPlayerScripts/VFXController.client.luau):
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local vfxFolder = ReplicatedStorage:WaitForChild("VFX")
local vfxRemote = ReplicatedStorage.Remotes:WaitForChild("VFXSignal") :: UnreliableRemoteEvent

vfxRemote.OnClientEvent:Connect(function(vfxName: string, targetCFrame: CFrame)
	local template = vfxFolder:FindFirstChild(vfxName)
	if template then
		playHybridVFX(template, targetCFrame, 2.5)
	end
end)
```

---

## 5. Recommended Layer ZOffset & Anime Value Contrast (70/20/10)

| Layer | Contrast Role | `LightEmission` | `LightInfluence` | `ZOffset` |
| :--- | :--- | :---: | :---: | :---: |
| **Core Flash** | 10% Blinding White Core | `1.0` | `0.0` | `+2` |
| **Sparks / Wind Cuts / Lightning** | 30% Accent Energy | `0.9 – 1.0` | `0.0` | `+1` |
| **Energy / Plasma Body** | 30% Accent Energy | `0.6 – 0.9` | `0.0` | `0` |
| **Dark Smoke / Shockwave Skirt** | 60% Dark Silhouette Contrast | `0.0 – 0.1` | `0.7 – 1.0` | `-1` |

---

## 6. Undo-Safe & Chunked Map Builder Scaffold (Luau)

```lua
--!strict
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local function runUndoSafeMapBuild(recordingName: string, buildFn: (mapRoot: Folder) -> ())
	local recording = ChangeHistoryService:TryBeginRecording(recordingName)
	local ok, err = pcall(function()
		local map = (workspace:FindFirstChild("Map") :: Folder?) or Instance.new("Folder")
		map.Name = "Map"
		map.Parent = workspace

		for _, sub in ipairs({ "Geometry", "LightingParts", "VFX", "Spawns" }) do
			if not map:FindFirstChild(sub) then
				local f = Instance.new("Folder")
				f.Name = sub
				f.Parent = map
			end
		end

		buildFn(map)
	end)

	if recording then
		ChangeHistoryService:FinishRecording(
			recording,
			if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel
		)
	end
	if not ok then
		error(err)
	end
end
```

---

## 7. Quick Lighting Presets

| Mood | `ClockTime` | `Brightness` | `Ambient` | `OutdoorAmbient` | `Bloom.Intensity` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Fantasy Day** | `14.5` | `2.6` | `RGB(95, 110, 130)` | `RGB(130, 145, 165)` | `0.45` |
| **Dark Dungeon** | `2.0` | `0.8` | `RGB(28, 32, 46)` | `RGB(20, 24, 38)` | `0.85` |
| **Anime Vibrant** | `15.5` | `3.0` | `RGB(115, 125, 150)` | `RGB(150, 160, 185)` | `0.65` |

---

## 8. Glowing Dual-Layer Magic Circle (`SurfaceGui`, `LightInfluence = 0`)

Never use plain `Decal`s for glowing ground seals during dark storm cutscenes. Use `SurfaceGui` with `LightInfluence = 0` and counter-rotating `ImageLabel`s:

```lua
--!strict
local function createMagicCirclePlane(name: string, diameter: number, outerTex: string, innerTex: string, accentColor: Color3, parent: Instance): (Part, ImageLabel, ImageLabel)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(diameter, 0.2, diameter)
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false

	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.LightInfluence = 0
	gui.Brightness = 3.2
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 20
	gui.Adornee = p
	gui.Parent = p

	local outerImg = Instance.new("ImageLabel")
	outerImg.AnchorPoint = Vector2.new(0.5, 0.5)
	outerImg.Position = UDim2.fromScale(0.5, 0.5)
	outerImg.Size = UDim2.fromScale(0.98, 0.98)
	outerImg.BackgroundTransparency = 1
	outerImg.Image = outerTex
	outerImg.ImageColor3 = accentColor
	outerImg.Parent = gui

	local innerImg = Instance.new("ImageLabel")
	innerImg.AnchorPoint = Vector2.new(0.5, 0.5)
	innerImg.Position = UDim2.fromScale(0.5, 0.5)
	innerImg.Size = UDim2.fromScale(0.68, 0.68)
	innerImg.BackgroundTransparency = 1
	innerImg.Image = innerTex
	innerImg.ImageColor3 = Color3.new(1, 1, 1)
	innerImg.Parent = gui

	p.Parent = parent
	return p, outerImg, innerImg
end
```

---

## 9. Procedural Sky-to-Dome Jagged Lightning Bolt

```lua
--!strict
local TweenService = game:GetService("TweenService")

local function spawnSkyLightningBolt(targetPos: Vector3, glowColor: Color3)
	local startPos = targetPos + Vector3.new(math.random(-65, 65), 210, math.random(-65, 65))
	local endPos = targetPos + Vector3.new(math.random(-36, 36), math.random(22, 55), math.random(-36, 36))
	local folder = Instance.new("Folder")
	folder.Name = "_SkyLightningBolt"
	folder.Parent = workspace

	local prev = startPos
	for i = 1, 9 do
		local t = i / 9
		local nextPt = startPos:Lerp(endPos, t)
		if i < 9 then
			nextPt += Vector3.new(math.random(-14, 14), math.random(-6, 6), math.random(-14, 14))
		end
		local segLen = (nextPt - prev).Magnitude
		if segLen > 0.1 then
			local thick = 2.6 - t * 0.9
			local core = Instance.new("Part")
			core.Anchored = true
			core.CanCollide = false
			core.CanTouch = false
			core.CanQuery = false
			core.CastShadow = false
			core.Material = Enum.Material.Neon
			core.Color = Color3.new(1, 1, 1)
			core.Size = Vector3.new(thick, thick, segLen + 0.5)
			core.CFrame = CFrame.lookAt(prev, nextPt) * CFrame.new(0, 0, -segLen * 0.5)
			core.Parent = folder

			local sheath = core:Clone()
			sheath.Color = glowColor
			sheath.Transparency = 0.55
			sheath.Size = Vector3.new(thick * 2.4, thick * 2.4, segLen + 0.5)
			sheath.Parent = folder
		end
		prev = nextPt
	end

	task.delay(0.14, function()
		for _, p in ipairs(folder:GetChildren()) do
			if p:IsA("BasePart") then
				TweenService:Create(p, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Transparency = 1,
				}):Play()
			end
		end
		task.delay(0.3, function()
			if folder.Parent then
				folder:Destroy()
			end
		end)
	end)
end
```


---

## 10. Wide-Area 16-Point Traveling Radial Shockwave Ring (v3 Volumetric Standard)

Avoid scaling a single flat mesh for wide-area explosions (`>150` studs). Physically move 16 radial emitter nodes outward in `RunService.Heartbeat`, pairing a bright fire front (`ZOffset = +3`) with a low, horizontally squashed dark-crimson silhouette lip (`Squash = 0.55`, `Size = 12–28`, `Transparency = 0.35–0.48`):

```lua
--!strict
local RunService = game:GetService("RunService")

local function spawnTravelingShockwaveRing(
	impactPos: Vector3,
	whiteFireTemplate: ParticleEmitter,
	darkLipTemplate: ParticleEmitter,
	startRadius: number,
	endRadius: number,
	duration: number,
	parent: Instance
)
	local nodes: { { part: BasePart, ang: number, fireEm: ParticleEmitter, darkEm: ParticleEmitter } } = {}
	for i = 0, 15 do
		local ang = (i / 16) * math.pi * 2
		local np = Instance.new("Part")
		np.Size = Vector3.new(2, 2, 2)
		np.Transparency = 1
		np.Anchored = true; np.CanCollide = false; np.CanTouch = false; np.CanQuery = false; np.CastShadow = false
		np.CFrame = CFrame.new(impactPos + Vector3.new(math.cos(ang) * startRadius, 4, math.sin(ang) * startRadius))
		np.Parent = parent

		local fEm = whiteFireTemplate:Clone()
		fEm.ZOffset = 3
		fEm.Rate = 20
		fEm.Parent = np

		local outerAtt = Instance.new("Attachment")
		outerAtt.Position = Vector3.new(math.cos(ang) * 14, -2, math.sin(ang) * 14)
		outerAtt.Parent = np
		local dEm = darkLipTemplate:Clone()
		dEm.ZOffset = -1
		dEm.Squash = NumberSequence.new(0.55)
		dEm.Rate = 10
		dEm.Parent = outerAtt

		table.insert(nodes, { part = np, ang = ang, fireEm = fEm, darkEm = dEm })
	end

	local t = 0
	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function(dt)
		t += dt
		if t > duration or not parent.Parent then
			conn:Disconnect()
			for _, n in ipairs(nodes) do
				n.fireEm.Rate = 0
				n.darkEm.Rate = 0
			end
			return
		end
		local prog = 1 - (1 - math.clamp(t / duration, 0, 1)) ^ 3
		local r = startRadius + (endRadius - startRadius) * prog
		local h = 4 + 14 * math.sin(prog * math.pi)
		for _, n in ipairs(nodes) do
			n.part.CFrame = CFrame.new(impactPos + Vector3.new(math.cos(n.ang) * r, h, math.sin(n.ang) * r))
		end
	end)
end
```

---

## 11. 3-Tier Feathery Vapor Wilson Cloud Rings (Zero Opaque Neon Balls)

```lua
--!strict
local TweenService = game:GetService("TweenService")

local function spawnWilsonVaporRings(impactPos: Vector3, vaporTemplate: ParticleEmitter, parent: Instance)
	local tiers = {
		{ y = 48, r = 74, count = 14, delay = 0.08 },
		{ y = 76, r = 50, count = 12, delay = 0.20 },
		{ y = 100, r = 28, count = 10, delay = 0.32 },
	}
	for _, tier in ipairs(tiers) do
		task.delay(tier.delay, function()
			if not parent.Parent then return end
			local hub = Instance.new("Part")
			hub.Size = Vector3.new(1, 1, 1); hub.Transparency = 1
			hub.Anchored = true; hub.CanCollide = false; hub.CanQuery = false
			hub.CFrame = CFrame.new(impactPos + Vector3.new(0, tier.y, 0))
			hub.Parent = parent
			for j = 0, tier.count - 1 do
				local ang = (j / tier.count) * math.pi * 2
				local att = Instance.new("Attachment")
				att.Position = Vector3.new(math.cos(ang) * tier.r, 0, math.sin(ang) * tier.r)
				att.Parent = hub
				local em = vaporTemplate:Clone()
				em.Parent = att
				em:Emit(5)
			end
			TweenService:Create(hub, TweenInfo.new(2.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				CFrame = CFrame.new(impactPos + Vector3.new(0, tier.y + 20, 0)),
			}):Play()
		end)
	end
end
```
