-- Star showers: where they go, and how many stars the player stood under.
const State = require("@s/state")
const Check = require("@s/plus/farm_check")
const Confirm = require("@s/plus/precise").Confirm

--- Seconds until a star is down, and how close the player has to be
const DOWN, RADIUS = 2, 4
--- Without a new star for this long the shower is over
const OVER = 3
--- The game sends a big star from the player to a place in the field first. It is worth going there until the first
--- small star shows where it really falls.
const GUIDE_SECONDS, FROM_PLAYER = 3, 20

local fallen, caught = 0, 0
local last = 0
local guide: { Pos: Vector3, Until: number }?
--- Studs from the guide to the first star, for the console
local off: number?

const function flat(a: Vector3, b: Vector3): number
	const dx, dz = a.X - b.X, a.Z - b.Z
	return math.sqrt(dx * dx + dz * dz)
end

const function finish()
	if os.clock() - last < OVER or fallen == 0 then
		return
	end
	const console = State.Console
	--one alone is from somewhere else
	if console and fallen >= 3 then
		const text = if off then `, the first one fell {math.floor(off + 0.5)} studs from the guide` else ""
		console.Event("Farm", `Star Shower: stood under {caught} of {fallen} stars{text}`)
	end
	fallen, caught, off = 0, 0, nil
end

--- A big star flies from one place to another. Returns whether it is for this player.
const function Guide(from: Vector3?, to: Vector3?): boolean
	if typeof(from) ~= "Vector3" or typeof(to) ~= "Vector3" or flat(from, State.Root.Position) > FROM_PLAYER then
		return false
	end
	guide = { Pos = to, Until = os.clock() + GUIDE_SECONDS }
	return true
end

--- Where to wait for the first star, and how long
const function Hint(): (Vector3?, number)
	const current = guide
	const left = if current then current.Until - os.clock() else 0
	if not current or left <= 0 then
		guide = nil
		return nil, 0
	end
	return current.Pos, left
end

--- A star shows where it will fall
const function Count(pos: Vector3)
	if guide then
		off = flat(guide.Pos, pos)
		guide = nil
	end
	--where the player is at this moment is what the server sees when it is down
	task.delay(math.max(DOWN - Confirm.Delay(), 0), function()
		const hit = flat(pos, State.Root.Position) <= RADIUS
		fallen += 1
		caught += if hit then 1 else 0
		last = os.clock()
		Check.Fallen(hit)
		task.delay(OVER + 0.1, finish)
	end)
end

return { Guide = Guide, Hint = Hint, Count = Count }
