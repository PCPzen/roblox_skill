# Roblox Pro Animation — R15 & R6 KeyframeSequence Builder Reference

## 1. Rig Hierarchy Maps

### R15 Hierarchy
```text
HumanoidRootPart
└── LowerTorso
    ├── UpperTorso
    │   ├── Head
    │   ├── LeftUpperArm -> LeftLowerArm -> LeftHand
    │   └── RightUpperArm -> RightLowerArm -> RightHand
    ├── LeftUpperLeg -> LeftLowerLeg -> LeftFoot
    └── RightUpperLeg -> RightLowerLeg -> RightFoot
```

### R6 Hierarchy
```text
HumanoidRootPart
└── Torso
    ├── Head
    ├── Left Arm
    ├── Right Arm
    ├── Left Leg
    └── Right Leg
```

---

## 1.5. v5 R15 Anatomical Joint Limits & Cosine Ground-Pinning Helper

```lua
--!strict
-- Mandatory R15 Anatomical Clamp Table (prevents inverted knees/elbows & broken torsos)
local R15_LIMITS = {
	LeftLowerLeg  = { minX = -130, maxX = 0,   minY = -5,  maxY = 5,  minZ = -5,  maxZ = 5  }, -- Knees bend BACKWARD (-X) ONLY
	RightLowerLeg = { minX = -130, maxX = 0,   minY = -5,  maxY = 5,  minZ = -5,  maxZ = 5  },
	LeftLowerArm  = { minX = 0,    maxX = 135, minY = -10, maxY = 10, minZ = -10, maxZ = 10 }, -- Elbows bend FORWARD (+X) ONLY
	RightLowerArm = { minX = 0,    maxX = 135, minY = -10, maxY = 10, minZ = -10, maxZ = 10 },
	LowerTorso    = { minX = -40,  maxX = 45,  minY = -45, maxY = 45, minZ = -25, maxZ = 25 },
	UpperTorso    = { minX = -35,  maxX = 40,  minY = -45, maxY = 45, minZ = -25, maxZ = 25 },
}

local function clampedAngles(jointName: string, degX: number, degY: number, degZ: number): CFrame
	local lim = R15_LIMITS[jointName]
	if lim then
		degX = math.clamp(degX, lim.minX, lim.maxX)
		degY = math.clamp(degY, lim.minY, lim.maxY)
		degZ = math.clamp(degZ, lim.minZ, lim.maxZ)
	end
	return CFrame.Angles(math.rad(degX), math.rad(degY), math.rad(degZ))
end

-- Cosine Ground-Pinning: keeps feet glued to the ground during crouches/lunges
-- Standard R15 UpperLeg ~= 1.15 studs, LowerLeg ~= 1.15 studs
local function computeCrouchHipOffset(hipBendDeg: number, upperLegLen: number?, lowerLegLen: number?): number
	local u = upperLegLen or 1.15
	local l = lowerLegLen or 1.15
	local rad = math.rad(math.clamp(hipBendDeg, 0, 85))
	local standing = u + l
	local crouched = u * math.cos(rad) + l * math.cos(rad * 0.85)
	return -(standing - crouched)
end
```

---

## 2. Clean Luau R15 / R6 KeyframeSequence Builder + KeyframeMarker Helper

```lua
--!strict
local R15_TREE = {
	HumanoidRootPart = {
		LowerTorso = {
			UpperTorso = {
				Head = {},
				LeftUpperArm = { LeftLowerArm = { LeftHand = {} } },
				RightUpperArm = { RightLowerArm = { RightHand = {} } },
			},
			LeftUpperLeg = { LeftLowerLeg = { LeftFoot = {} } },
			RightUpperLeg = { RightLowerLeg = { RightFoot = {} } },
		},
	},
}

local R6_TREE = {
	HumanoidRootPart = {
		Torso = {
			Head = {},
			["Left Arm"] = {},
			["Right Arm"] = {},
			["Left Leg"] = {},
			["Right Leg"] = {},
		},
	},
}

local function buildPoseTree(
	tree: { [string]: any },
	poseMap: { [string]: CFrame },
	easingStyle: Enum.PoseEasingStyle?,
	easingDir: Enum.PoseEasingDirection?
): { Pose }
	local results = {}
	for jointName, children in pairs(tree) do
		local pose = Instance.new("Pose")
		pose.Name = jointName
		pose.Weight = 1
		pose.CFrame = poseMap[jointName] or CFrame.identity
		pose.EasingStyle = easingStyle or Enum.PoseEasingStyle.Cubic
		pose.EasingDirection = easingDir or Enum.PoseEasingDirection.InOut
		for _, childPose in ipairs(buildPoseTree(children, poseMap, easingStyle, easingDir)) do
			childPose.Parent = pose
		end
		table.insert(results, pose)
	end
	return results
end

local function addKeyframe(
	kfs: KeyframeSequence,
	rigType: "R15" | "R6",
	timeSec: number,
	poseMap: { [string]: CFrame },
	style: Enum.PoseEasingStyle?,
	dir: Enum.PoseEasingDirection?
): Keyframe
	local tree = if rigType == "R6" then R6_TREE else R15_TREE
	local kf = Instance.new("Keyframe")
	kf.Name = string.format("KF_%.2f", timeSec)
	kf.Time = timeSec
	for _, rootPose in ipairs(buildPoseTree(tree, poseMap, style, dir)) do
		rootPose.Parent = kf
	end
	kf.Parent = kfs
	return kf
end

local function addMarker(kf: Keyframe, markerName: string, value: string?): KeyframeMarker
	local marker = Instance.new("KeyframeMarker")
	marker.Name = markerName
	if value then
		marker.Value = value
	end
	marker.Parent = kf
	return marker
end
```

---

## 3. Instant Studio Playtest Playback + Marker Binding (No Publish Needed)

```lua
--!strict
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")

local function playLocalKeyframeSequence(
	humanoid: Humanoid,
	kfs: KeyframeSequence,
	fadeIn: number?,
	onMarker: ((markerName: string, value: string) -> ())?
): AnimationTrack
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	local animId = KeyframeSequenceProvider:RegisterKeyframeSequence(kfs)
	local anim = Instance.new("Animation")
	anim.AnimationId = animId
	local track = (animator :: Animator):LoadAnimation(anim)
	anim:Destroy() -- Safe to destroy Animation instance after LoadAnimation

	track.Priority = kfs.Priority

	if onMarker then
		for _, markerName in ipairs({ "HitStart", "HitEnd", "VFX_Burst", "SFX_Swing" }) do
			track:GetMarkerReachedSignal(markerName):Connect(function(paramString: string)
				onMarker(markerName, paramString)
			end)
		end
	end

	track:Play(fadeIn or 0.12)
	return track
end
```


---

## 4. Movie Cutscene Letterbox & Safe Scriptable Camera Helper (v3)

```lua
--!strict
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local function setMovieLetterbox(enabled: boolean)
	local lp = Players.LocalPlayer
	local pg = lp and lp:FindFirstChild("PlayerGui")
	if not pg then return end

	local gui = pg:FindFirstChild("AnimeCutsceneLetterbox") :: ScreenGui?
	if not gui then
		gui = Instance.new("ScreenGui")
		gui.Name = "AnimeCutsceneLetterbox"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 50
		gui.Parent = pg

		for _, spec in ipairs({
			{ name = "TopBar", yOff = -0.12 },
			{ name = "BottomBar", yOff = 1.01 },
		}) do
			local bar = Instance.new("Frame")
			bar.Name = spec.name
			bar.BackgroundColor3 = Color3.new(0, 0, 0)
			bar.BorderSizePixel = 0
			bar.Size = UDim2.new(1, 0, 0.11, 0)
			bar.Position = UDim2.new(0, 0, spec.yOff, 0)
			bar.Parent = gui
		end
	end

	local topBar = gui:FindFirstChild("TopBar") :: Frame
	local botBar = gui:FindFirstChild("BottomBar") :: Frame
	local ti = TweenInfo.new(0.45, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
	if enabled then
		TweenService:Create(topBar, ti, { Position = UDim2.new(0, 0, 0, 0) }):Play()
		TweenService:Create(botBar, ti, { Position = UDim2.new(0, 0, 0.89, 0) }):Play()
	else
		TweenService:Create(topBar, ti, { Position = UDim2.new(0, 0, -0.12, 0) }):Play()
		TweenService:Create(botBar, ti, { Position = UDim2.new(0, 0, 1.01, 0) }):Play()
	end
end
```
