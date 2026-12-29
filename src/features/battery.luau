-- Saves battery and heat on phones: the 3D world is not drawn, and fewer frames are made.
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const RunService = require("@s/services").RunService

--- Walking looks at the position every frame, so with fewer frames the character misses its turns
const LOWEST_FPS = 20
const NO_CAP = 240

local world_off = false
local capped = false

const function draw(enabled: boolean): boolean
	return (pcall(function()
		(RunService :: any):Set3dRenderingEnabled(enabled)
	end))
end

const function Refresh()
	const off = StateConfig.battery_saver
	if off ~= world_off then
		if draw(not off) then
			world_off = off
		elseif off and State.Notify then
			State.Notify("Battery Saver", "Your executor can't turn the 3D world off", { Type = "warning" })
		end
	end

	const limit = StateConfig.fps_limit
	const cap = setfpscap
	if type(cap) == "function" and (limit > 0 or capped) then
		capped = limit > 0
		pcall(cap, if capped then math.max(limit, LOWEST_FPS) else NO_CAP)
	end
end

--- Gives the player a normal game back when the script is closed
const function Restore()
	if world_off then
		draw(true)
		world_off = false
	end
	if capped then
		capped = false
		pcall(setfpscap, NO_CAP)
	end
end

return { Refresh = Refresh, Restore = Restore }
