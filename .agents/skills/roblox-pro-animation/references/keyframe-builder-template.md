# Roblox Pro Animation — R15 KeyframeSequence Builder Reference

## 1. Full R15 Hierarchy Map
Every `Keyframe` contains a nested tree of `Pose` instances matching the Rig's `Motor6D` hierarchy:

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

---

## 2. Clean Luau R15 KeyframeSequence Builder Helper

```lua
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

local function buildPoseTree(tree, poseMap, easingStyle, easingDir)
	local results = {}
	for jointName, children in pairs(tree) do
		local pose = Instance.new("Pose")
		pose.Name = jointName
		pose.Weight = 1
		local cf = poseMap[jointName]
		pose.CFrame = cf or CFrame.identity
		pose.EasingStyle = easingStyle or Enum.PoseEasingStyle.Cubic
		pose.EasingDirection = easingDir or Enum.PoseEasingDirection.InOut
		for _, childPose in ipairs(buildPoseTree(children, poseMap, easingStyle, easingDir)) do
			childPose.Parent = pose
		end
		table.insert(results, pose)
	end
	return results
end

local function addKeyframe(kfs: KeyframeSequence, timeSec: number, poseMap: { [string]: CFrame }, style: Enum.PoseEasingStyle?, dir: Enum.PoseEasingDirection?)
	local kf = Instance.new("Keyframe")
	kf.Name = string.format("KF_%.2f", timeSec)
	kf.Time = timeSec
	for _, rootPose in ipairs(buildPoseTree(R15_TREE, poseMap, style, dir)) do
		rootPose.Parent = kf
	end
	kf.Parent = kfs
	return kf
end
```

---

## 3. Instant Studio Playtest Playback (No Publish Needed)

```lua
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")

local function playLocalKeyframeSequence(humanoid: Humanoid, kfs: KeyframeSequence, fadeIn: number?): AnimationTrack
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
	local animId = KeyframeSequenceProvider:RegisterKeyframeSequence(kfs)
	local anim = Instance.new("Animation")
	anim.AnimationId = animId
	local track = animator:LoadAnimation(anim)
	track.Priority = kfs.Priority
	track:Play(fadeIn or 0.12)
	return track
end
```
