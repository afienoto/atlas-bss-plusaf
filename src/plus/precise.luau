-- Precise targets: how long they stay, how often they come, and which ones the server has confirmed.
const ReplicatedStorage = require("@s/services").ReplicatedStorage
const Core = require("@s/plus/red_core")

--- How long targets stay is a setting of the game. The bee shoots a moment before the end, after that they can't be
--- activated any more.
const DEFAULT_SECONDS = 2.5
const SHOT_SECONDS = 0.2

const Seconds = (function(): number
	const config = ReplicatedStorage:FindFirstChild("Config")
	const setting = if config then config:FindFirstChild("TargetPracticeBeamDur") else nil
	const value = if setting and setting:IsA("ValueBase") then (setting :: any).Value else nil
	return if type(value) == "number" and value >= 1 and value <= 15 then value else DEFAULT_SECONDS
end)()

const Confirm = Core.NewConfirm()

local gap: number?
local last_group: number?
local last_group_at = 0

--- A target appeared
const function Made(group: number)
	if group ~= last_group then
		const now = os.clock()
		last_group = group
		gap = Core.Gap(gap, now - last_group_at)
		last_group_at = now
	end
end

--- Atlas marks a target as collected when the player was there. The server sees the player later, so a target only
--- counts as collected until it is clear that the server did not notice.
const Collected: { [any]: boolean? } = setmetatable({}, {
	__index = function(_: any, id: any): boolean?
		return Confirm.Waiting(id, os.clock()) or nil
	end,
	__newindex = function(_: any, id: any, value: any)
		if value then
			Confirm.Reached(id, os.clock())
		else
			Confirm.Forget(id)
		end
	end,
}) :: any

return {
	Seconds = Seconds,
	--- From its start until it is too late
	Usable = Seconds - SHOT_SECONDS,
	Confirm = Confirm,
	Collected = Collected,
	Made = Made,
	--- Usual seconds between two groups of targets
	Gap = function(): number?
		return gap
	end,
}
