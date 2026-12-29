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
