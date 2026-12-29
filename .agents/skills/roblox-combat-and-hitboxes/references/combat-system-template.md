# Roblox Combat, Spatial Hitbox & Knockback Reference

## 1. Deduplicated Box Hitbox (Spatial Query)

```lua
--!strict
local function queryCharactersInBox(
	attacker: Model,
	boxCFrame: CFrame,
	boxSize: Vector3,
	alreadyHit: { [Model]: boolean }
): { Model }
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { attacker }

	local parts = workspace:GetPartBoundsInBox(boxCFrame, boxSize, params)
	local newlyHit: { Model } = {}

	for _, part in ipairs(parts) do
		local model = part:FindFirstAncestorOfClass("Model")
		if model and not alreadyHit[model] then
			local hum = model:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				alreadyHit[model] = true
				table.insert(newlyHit, model)
			end
		end
	end

	return newlyHit
end
```

---

## 2. Modern Knockback Using `LinearVelocity` (Replaces Deprecated `BodyVelocity`)

```lua
--!strict
local function applyKnockback(targetModel: Model, direction: Vector3, speed: number, duration: number)
	local hrp = targetModel:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		return
	end

	local att = Instance.new("Attachment")
	att.Name = "_KnockbackAtt"
	att.Parent = hrp

	local lv = Instance.new("LinearVelocity")
	lv.Name = "_KnockbackLV"
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	lv.VectorVelocity = direction.Unit * speed + Vector3.new(0, 12, 0)
	lv.MaxForce = 1e5
	lv.Parent = hrp

	task.delay(duration, function()
		if lv.Parent then
			lv:Destroy()
		end
		if att.Parent then
			att:Destroy()
		end
	end)
end
```

---

## 3. Impact Hitstop & Short Camera Shake (Client)

```lua
--!strict
local RunService = game:GetService("RunService")

local function applyHitstop(track: AnimationTrack, freezeSec: number)
	if not track.IsPlaying then
		return
	end
	local prevSpeed = track.Speed
	track:AdjustSpeed(0)
	task.delay(freezeSec, function()
		if track.IsPlaying then
			track:AdjustSpeed(if prevSpeed == 0 then 1 else prevSpeed)
		end
	end)
end

local function playCameraShake(intensity: number, duration: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local elapsed = 0
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function(dt: number)
		elapsed += dt
		if elapsed >= duration then
			conn:Disconnect()
			return
		end
		local alpha = 1 - (elapsed / duration)
		local mag = intensity * alpha * alpha
		local offset = Vector3.new(
			(math.random() * 2 - 1) * mag,
			(math.random() * 2 - 1) * mag,
			0
		)
		camera.CFrame = camera.CFrame * CFrame.new(offset)
	end)
end
```
