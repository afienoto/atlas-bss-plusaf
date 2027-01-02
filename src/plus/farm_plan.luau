-- Walks the best way through everything in a field (see farm_things.luau), without stopping in between.
const Types = require("@s/types")
const State = require("@s/state")
const Manager = require("@s/core/manager")
const Core = require("@s/plus/plan_core")
const Things = require("@s/plus/farm_things")
const Targets = require("@s/plus/precise")
const Stride = require("@s/plus/stride")
const Coconuts = require("@s/plus/coconuts")
const KeepAway = require("@s/plus/keep_away_core")
const Dodge = require("@s/plus/dodge")
const Watched = require("@s/plus/keep_away").Watched
const Items = require("@s/listeners/state").Items
const RunService = require("@s/services").RunService
const Hit = require("@s/tasks/farm/utils/hit")

--- Seconds until the way is looked at again
const THINK_EVERY = 0.15
--- Every now and then the rest of the script gets a turn: the bag, toys, quests. It comes back in the same frame.
--- Next to a monster that is soon, because the fights keep the player away from it in their turn
const TURN_SECONDS, DANGER_SECONDS = 1, 0.25
--- Studs more than a monster reaches, for planning a way around it
const WIDER = 6
--- So close a mob may come before the player steps aside
const MOB_RADIUS = 7
--- It was seen in time, when the answers are faster than expected
const LAST_CHANCE = 0.15
--- With less than this left over it is time to go for something that is not down yet. A combo is worth waiting for
const GO_NOW, GO_COMBO = 0.5, 0.7

local heading: any
--- What kind of thing it goes for, for the Farming Check
local doing: string?
local near: { Things.Near } = {}

const function Next(context: Types.Context, field: string, wanted: Things.Wanted): Core.Plan?
	const root = State.Root.Position
	const speed = State.Humanoid.WalkSpeed
	const avoid = context.Avoid
	const wide: Types.AvoidMap = {}
	for what, radius in avoid or {} do
		--a monster it runs from moves while the player walks
		wide[what] = (radius or 0) + (if typeof(what) ~= "Vector3" and Watched(what) then WIDER else 0)
	end
	if avoid then
		--thorns that came out of the ground after this turn began
		for what, radius in Items.Avoid do
			wide[what] = radius
		end
	end
	const dodging = context.Dodge and #Dodge.State.Dangers > 0
	const blocked = if avoid or dodging
		then function(from_x: number, from_z: number, to_x: number, to_z: number): boolean
			const from, to = Vector3.new(from_x, root.Y, from_z), Vector3.new(to_x, root.Y, to_z)
			return avoid and Hit(wide, from, to) or dodging and Dodge.Blocked(from, to) or false
		end
		else nil

	near = {}
	local items, open, bonus = Things.Collect(context, field, wanted, Targets.Confirm.Delay(), near)
	local plan = if #items > 0 then Core.Best(root.X, root.Z, speed, items, open, bonus, blocked, heading) else nil
	if not plan and #items > 0 then
		near = {}
		items, open, bonus = Things.Collect(context, field, wanted, LAST_CHANCE, near)
		plan = Core.Best(root.X, root.Z, speed, items, open, bonus, blocked, heading)
	end
	heading = if plan then plan.ID else nil
	doing = if plan then plan.Item.Kind else nil
	return plan
end

local wake: thread?
local wake_at = math.huge

--- Something falls, but not yet: other things are done until it is time to go, then this ends them
const function wake_in(seconds: number)
	const at = os.clock() + seconds
	if wake then
		if wake_at <= at and wake_at > os.clock() then
			return
		end
		task.cancel(wake)
	end
	wake_at = at
	wake = task.delay(seconds, function()
		wake = nil
		Manager.CancelTask2("collect")
	end)
end

--- The ones the player stood on for long enough are left alone until the server had time to answer
const function touch(field: string, now: number)
	const root = State.Root.Position
	if next(Items.Precise) == nil then
		table.clear(Things.Stood)
	end
	for id, target in Items.Precise do
		if target.Touched or target.Field ~= field or Targets.Confirm.Waiting(id, now) then
			continue
		end
		const dx, dz = target.Position.X - root.X, target.Position.Z - root.Z
		if dx * dx + dz * dz <= (Things.TargetRadius + 0.2) ^ 2 then
			const from = Things.Stood[id] or now
			Things.Stood[id] = from
			if now - from >= Targets.Confirm.Stay() then
				Things.Stood[id] = nil
				Targets.Confirm.Reached(id, now, target.End - now)
			end
		else
			Things.Stood[id] = nil
		end
	end
end

--- What the player walks over is collected, also when it was not the goal. Returns whether it was the goal.
const function pick_up(x: number, z: number): boolean
	local reached = false
	for i = #near, 1, -1 do
		const thing = near[i]
		const dx, dz = thing.X - x, thing.Z - z
		if dx * dx + dz * dz > thing.Range * thing.Range then
			continue
		end
		table.remove(near, i)
		const data = if thing.Bucket then nil else Items.TokensIdMap[thing.ID]
		if thing.Bucket then
			thing.Bucket[thing.Key] = nil
		elseif data then
			data.Bucket1[thing.ID] = nil
			const more = data.Bucket2
			if more then
				more[thing.ID] = nil
			end
		end
		reached = reached or thing.ID == heading
	end
	return reached
end

--- Whether everything in the field is planned together. After a toy or a fight there are tasks for what is left there.
const function InCharge(context: Types.Context): boolean
	return not (
		context.NoFarm
		or context.NoWait
		or context.NoField
		or context.LootOnly
		or context.LootTreats
		or context.IgnorePrio
		or context.IgnoreTokenLink
	)
end

--- Whether a monster is so close that getting away comes first
const function in_danger(avoid: Types.AvoidMap, pos: Vector3): boolean
	for what, radius in avoid do
		if typeof(what) ~= "Vector3" and radius and Watched(what) then
			const dx, dz = what.Position.X - pos.X, what.Position.Z - pos.Z
			if dx * dx + dz * dz < radius * radius then
				return true
			end
		end
	end
	return false
end

--- The way out of a place where thorns are about to come out of the ground, or away from a mob
const function step_out(avoid: Types.AvoidMap, pos: Vector3): Vector3?
	const spots: { KeepAway.Spot } = {}
	for _, map in { avoid, Items.Avoid } do
		for what, radius in map do
			if typeof(what) == "Vector3" and radius then
				table.insert(spots, { X = what.X, Z = what.Z, Radius = radius })
			elseif typeof(what) ~= "Vector3" and radius and not Watched(what) and not State.Context.Dodge then
				--one step aside from a mob that is about to touch the player
				table.insert(spots, {
					X = what.Position.X,
					Z = what.Position.Z,
					Radius = math.min(radius, MOB_RADIUS),
				})
			end
		end
	end
	const center, size = State.FieldPosition, State.FieldSize
	if #spots == 0 or not center or not size then
		return nil
	end
	const way = KeepAway.StepOut(pos, spots, center, size)
	return if way then Vector3.new(way.X, 0, way.Z) else nil
end

--- Whether something is falling that the player wants to catch
const function Falling(): boolean
	return next(Items.Shower) ~= nil
		or next(Items.Coconut) ~= nil and Coconuts.Wanted()
		or next(Items.ComboCoconut) ~= nil and Coconuts.ComboWanted()
end

--- Goes through all of them. Returns false when something else has to be done, and whether anything was in reach.
const function Run(context: Types.Context, field: string, wanted: Things.Wanted): (boolean, boolean)
	const root, humanoid = State.Root, State.Humanoid
	const start = os.clock()
	local plan: Core.Plan?
	local think_at, frame, walked = 0, 1 / 60, false
	local last, stuck = root.Position, 0

	--new things are seen here, so they don't have to stop it
	context.Following = true
	const function done(ok: boolean): (boolean, boolean)
		context.Following = nil
		return ok, walked
	end

	while true do
		if context.Cancelled or context.Cancelled2 then
			return done(false)
		end

		const now = os.clock()
		if wanted.Targets then
			touch(field, now)
		end
		if now >= think_at or context.Changed then
			context.Changed = nil
			plan = Next(context, field, wanted)
			think_at = now + THINK_EVERY
		end
		if not plan then
			return done(true)
		elseif walked and now - start > (if context.Avoid or context.Dodge then DANGER_SECONDS else TURN_SECONDS) then
			return done(true)
		end
		const go = if Items.ComboCoconut[plan.ID] then GO_COMBO else GO_NOW
		if plan.Spare > go then
			wake_in(plan.Spare - go)
			return done(true)
		end
		walked = true

		const pos = root.Position
		const avoid = context.Avoid
		if avoid and now > start and in_danger(avoid, pos) then
			return done(true)
		end
		const out = if avoid then step_out(avoid, pos) else nil
		if out then
			if now - start > TURN_SECONDS then
				return done(true)
			end
			humanoid:Move(out, false)
			frame = RunService.PreRender:Wait()
			last = root.Position
			continue
		end
		if pick_up(pos.X, pos.Z) then
			think_at = 0
			continue
		end
		const dx, dz = plan.X - pos.X, plan.Z - pos.Z
		const distance = dx * dx + dz * dz
		const item, following = plan.Item, plan.Then
		const off_x, off_z = pos.X - item.X, pos.Z - item.Z
		const there = distance < 0.25 or item.From > 0 and off_x * off_x + off_z * off_z < item.Radius * item.Radius
		if there then
			--what is not down yet is waited for, slowly going on to the next one without leaving the circle too early
			const left = plan.Leave - (now - think_at + THINK_EVERY)
			local slow = 0
			local way = Vector3.zero
			if following and left > 0 then
				const to = Vector3.new(following.X - pos.X, 0, following.Z - pos.Z)
				if to.Magnitude > 1 then
					way = to.Unit
					slow = math.min(Core.Exit(pos.X, pos.Z, item, way.X, way.Z) / (left * humanoid.WalkSpeed), 1)
				end
			end
			if left <= 0 then
				think_at = 0
			end
			humanoid:Move(way * slow, false)
		else
			humanoid:Move(Vector3.new(dx, 0, dz).Unit * Stride(distance, humanoid.WalkSpeed, frame), false)
		end
		frame = RunService.PreRender:Wait()

		if not there and now - start > 0.2 and (root.Position - last).Magnitude < 0.1 then
			stuck += frame
			if stuck > 0.15 then
				return done(false)
			end
		else
			last, stuck = root.Position, 0
		end
	end
end

--- "targets", "tokens", "stars" and so on, as long as it walks
const function Doing(): string?
	return doing
end

return { Run = Run, Falling = Falling, InCharge = InCharge, Doing = Doing }
