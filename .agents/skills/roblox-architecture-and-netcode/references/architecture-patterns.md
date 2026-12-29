# Roblox Architecture, Netcode & Cleanup Reference

## 1. Server-Side Remote Validation & Rate Limiter

```lua
--!strict
local Players = game:GetService("Players")

local cooldowns: { [Player]: { [string]: number } } = {}

Players.PlayerRemoving:Connect(function(player: Player)
	cooldowns[player] = nil
end)

local function isFiniteNumber(v: unknown): boolean
	return typeof(v) == "number" and v == v and math.abs(v) < math.huge
end

local function checkCooldown(player: Player, actionKey: string, cooldownSec: number): boolean
	local now = os.clock()
	local map = cooldowns[player]
	if not map then
		map = {}
		cooldowns[player] = map
	end
	local readyAt = map[actionKey] or 0
	if now < readyAt then
		return false
	end
	map[actionKey] = now + cooldownSec
	return true
end
```

---

## 2. Lightweight Cleanup Helper (Prevents Memory Leaks)

```lua
--!strict
export type CleanupTask = RBXScriptConnection | Instance | thread | () -> ()

local Cleanup = {}
Cleanup.__index = Cleanup

export type CleanupBag = typeof(setmetatable({} :: { _tasks: { CleanupTask } }, Cleanup))

function Cleanup.new(): CleanupBag
	return setmetatable({ _tasks = {} :: { CleanupTask } }, Cleanup)
end

function Cleanup.Add<T>(self: CleanupBag, item: T): T
	table.insert(self._tasks, item :: any)
	return item
end

function Cleanup.Clean(self: CleanupBag)
	for i = #self._tasks, 1, -1 do
		local item = self._tasks[i]
		self._tasks[i] = nil
		if typeof(item) == "RBXScriptConnection" then
			item:Disconnect()
		elseif typeof(item) == "Instance" then
			item:Destroy()
		elseif typeof(item) == "thread" then
			pcall(task.cancel, item)
		elseif typeof(item) == "function" then
			item()
		end
	end
end

return Cleanup
```

---

## 3. Safe DataStore Save Pattern (`UpdateAsync` + `BindToClose`)

- Always prefer `DataStore:UpdateAsync(key, transformFn)` over `SetAsync` to avoid overwriting newer data during race conditions.
- Wrap DataStore calls in `pcall` with bounded exponential backoff retries (`3` attempts max).
- Connect `game:BindToClose` to flush active player profiles cleanly on server shutdown (skipping long sleeps when `RunService:IsStudio()` is true).
