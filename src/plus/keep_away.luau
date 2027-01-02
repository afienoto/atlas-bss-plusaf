const State = require("@s/state")
const Context = State.Context
const RunService = require("@s/services").RunService
const Core = require("@s/plus/keep_away_core")

const MAX_SECONDS = 3
--- A bit more than the radius, so it does not start again right away
const EXTRA = 3
--- How often the way out is looked at again, and how fast a monster is thought to be at least
const LOOK_SECONDS, LEAST_FOLLOW = 0.15, 12

--- The monsters it runs from now, and when that was asked last. Others are only walked around: nobody would move the
--- player away from them
const WATCH_SECONDS = 2
const watched: { [BasePart]: number? } = setmetatable({}, { __mode = "k" }) :: any

const function Watched(mob: BasePart): boolean
	return os.clock() - (watched[mob] or -math.huge) < WATCH_SECONDS
end

--- Walks away from a mob until it is `radius` away; false when it had to move
const function Away(mob: BasePart, radius: number): boolean
	watched[mob] = os.clock()
	const field_pos, field_size = State.FieldPosition, State.FieldSize
	const root = State.Root
	if not field_pos or not field_size or Core.Closest(root.Position, root.Position, mob.Position) >= radius then
		return true
	end

	const start = os.clock()
	local moved = false
	local goal: Core.Point?
	local look_at = 0

	while mob.Parent and os.clock() - start < MAX_SECONDS and State.Humanoid.Health > 0 and not Context.Cancelled do
		const me = root.Position
		if Core.Closest(me, me, mob.Position) >= radius + EXTRA then
			break
		end

		const now = os.clock()
		if not goal or now >= look_at or Core.Closest(me, me, goal) < 2 then
			look_at = now + LOOK_SECONDS
			const speed = mob.AssemblyLinearVelocity
			goal = Core.Escape(me, mob.Position, field_pos, field_size, radius + EXTRA, {
				Speed = State.Humanoid.WalkSpeed,
				Follow = math.max(math.sqrt(speed.X * speed.X + speed.Z * speed.Z), LEAST_FOLLOW),
			}, goal)
		end
		const target = goal :: Core.Point

		const direction = Vector3.new(target.X - me.X, 0, target.Z - me.Z)
		if direction.Magnitude < 2 then
			break
		end
		moved = true
		State.Humanoid:Move(direction.Unit, false)
		RunService.PreRender:Wait()
	end
	return not moved
end

return { Away = Away, Watched = Watched }
