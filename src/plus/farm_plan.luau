-- Walks the best way through Precise targets, falling stars and coconuts, without stopping in between. The server sees
-- the player a moment later, so everything has to be reached a bit earlier than it looks.
const Types = require("@s/types")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Manager = require("@s/core/manager")
const Core = require("@s/plus/plan_core")
const Targets = require("@s/plus/precise")
const Stride = require("@s/plus/stride")
const Hint = require("@s/plus/showers").Hint
const Coconuts = require("@s/plus/coconuts")
const Wants = require("@s/plus/quest_wants").Now
const FindField = require("@s/movement/field").Find
const Items = require("@s/listeners/state").Items
const RunService = require("@s/services").RunService

const GetField = require("@s/listeners/get_item_field")
const CheckRange = require("@s/tasks/farm/utils/check_range")
const Hit = require("@s/tasks/farm/utils/hit")

--- Targets count within 4.25 studs and stars within 4. The server sees some places of the way only, so a bit less
const TARGET_RADIUS, STAR_RADIUS = 2.6, 2.4
--- Seconds from the warning until a star is down
const STAR_SECONDS = 2
--- The player has to be there from a bit before until a bit after
const STAR_EARLY, STAR_LATE = 0.12, 0.15
--- A complete group gives Precision, a caught star Inspire (x2 pollen) and converted pollen
const GROUP_BONUS, STAR_VALUE = 2, 2.5
--- The place a shower goes to, before the first star is there
const GUIDE_RADIUS, GUIDE_VALUE = 6, 0.8
--- A coconut is 13 studs wide. The first drop of a combo only goes on in this field when it is caught within 5.85
const NUT_RADIUS, FIRST_RADIUS = 7, 3
--- It turns pollen into honey tokens. A combo is up to x2 pollen for half a minute, and lost when it is missed
const NUT_VALUE, COMBO_VALUE = 1.5, 6
--- How long before the end Atlas wants to be there, the duration of the game is not always right
const NUT_SECONDS = 2.5
--- Seconds until the way is looked at again
const THINK_EVERY = 0.15
--- With less than this left over it is time to go for something that is not down yet. A combo is worth waiting for
const GO_NOW, GO_COMBO = 0.5, 0.7
--- It was seen in time, when the answers are faster than expected
const LAST_CHANCE = 0.15

const function collect(
	context: Types.Context,
	field: string,
	now: number,
	targets: boolean,
	late: number
): ({ Core.PlanItem }, { [any]: number })
	const items: { Core.PlanItem } = {}
	const open: { [any]: number } = {}

	if targets then
		for id, target in Items.Precise do
			if target.Touched or target.Field ~= field or Targets.Confirm.Waiting(id, now) then
				continue
			end
			const pos = target.Position
			const group = Items.PreciseGroup[id] or 0
			open[group] = (open[group] or 0) + 1
			if context.XFlame and not CheckRange(pos, context.Origin, context.Range) then
				continue
			end
			table.insert(items, {
				ID = id,
				X = pos.X,
				Z = pos.Z,
				Radius = TARGET_RADIUS,
				From = 0,
				To = target.End - now - late,
				Hold = 0,
				Value = 1,
				Group = group,
			})
		end
	end

	if StateConfig.showers or Wants.Showers then
		for pos, star in Items.Shower do
			const down = star.Start + STAR_SECONDS - Targets.Confirm.Delay() - now
			if
				down <= 0
				or GetField(pos, star, Items.Shower, pos) ~= field
				or not CheckRange(pos, context.Origin, context.Range)
			then
				continue
			end
			table.insert(items, {
				ID = pos,
				X = pos.X,
				Z = pos.Z,
				Radius = STAR_RADIUS,
				From = down + STAR_LATE,
				To = math.max(down - STAR_EARLY, 0.02),
				Hold = 0,
				Value = STAR_VALUE,
			})
		end
	end
	const function nut(pos: Vector3, data: any, bucket: any, ends: number, early: number, value: number)
		const down = ends - Targets.Confirm.Delay() - now
		if
			down <= 0
			or GetField(pos, data, bucket, pos) ~= field
			or context.XFlame and value < COMBO_VALUE and not CheckRange(pos, context.Origin, context.Range)
		then
			return
		end
		table.insert(items, {
			ID = pos,
			X = pos.X,
			Z = pos.Z,
			Radius = if data.First then FIRST_RADIUS else NUT_RADIUS,
			From = down + STAR_LATE,
			To = math.max(down - early, 0.02),
			Hold = 0,
			Value = value,
		})
	end
	if Coconuts.Wanted() then
		for pos, data in Items.Coconut do
			nut(pos, data, Items.Coconut, data.End, math.max(data.End - data.Start - NUT_SECONDS, STAR_EARLY), NUT_VALUE)
		end
	end
	if Coconuts.ComboWanted() then
		for pos, data in Items.ComboCoconut do
			nut(pos, data, Items.ComboCoconut, data.End, STAR_EARLY, COMBO_VALUE)
		end
	end
	const guide, left = Hint()
	if guide and FindField(guide) == field and CheckRange(guide, context.Origin, context.Range) then
		const dx, dz = guide.X - State.Root.Position.X, guide.Z - State.Root.Position.Z
		if dx * dx + dz * dz > GUIDE_RADIUS * GUIDE_RADIUS then
			table.insert(items, {
				ID = guide,
				X = guide.X,
				Z = guide.Z,
				Radius = GUIDE_RADIUS - 1,
				From = 0,
				To = left,
				Hold = 0,
				Value = GUIDE_VALUE,
			})
		end
	end
	return items, open
end

const function Next(context: Types.Context, field: string, targets: boolean): Core.Plan?
	const now = os.clock()
	const root = State.Root.Position
	const speed = State.Humanoid.WalkSpeed
	const avoid = context.Avoid
	const blocked = if avoid
		then function(from_x: number, from_z: number, to_x: number, to_z: number): boolean
			return Hit(avoid, Vector3.new(from_x, root.Y, from_z), Vector3.new(to_x, root.Y, to_z))
		end
		else nil

	const items, open = collect(context, field, now, targets, Targets.Confirm.Delay())
	if #items == 0 then
		return nil
	end
	const plan = Core.Best(root.X, root.Z, speed, items, open, GROUP_BONUS, blocked)
	if plan then
		return plan
	end
	const later = collect(context, field, now, targets, LAST_CHANCE)
	return Core.Best(root.X, root.Z, speed, later, open, GROUP_BONUS, blocked)
end

local wake: thread?
local wake_at = math.huge

--- Something falls, but not yet: other things are collected until it is time to go, then this ends them
const function wake_in(seconds: number, id: any)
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
		Manager.CancelTask2(
			if Items.ComboCoconut[id] then "combo" elseif Items.Coconut[id] then "coconuts" else "showers"
		)
	end)
end

--- The ones the player stands on now are left alone until the server had time to answer
const function touch(field: string, now: number)
	const root = State.Root.Position
	for id, target in Items.Precise do
		if target.Touched or target.Field ~= field or Targets.Confirm.Waiting(id, now) then
			continue
		end
		const dx, dz = target.Position.X - root.X, target.Position.Z - root.Z
		if dx * dx + dz * dz <= (TARGET_RADIUS + 0.2) ^ 2 then
			Targets.Confirm.Reached(id, now)
		end
	end
end

--- Whether something is falling that the player wants to catch
const function Falling(): boolean
	return next(Items.Shower) ~= nil
		or next(Items.Coconut) ~= nil and Coconuts.Wanted()
		or next(Items.ComboCoconut) ~= nil and Coconuts.ComboWanted()
end

--- Goes through all of them. Returns false when something else has to be done, and whether anything was in reach.
const function Run(context: Types.Context, field: string, targets: boolean): (boolean, boolean)
	const root, humanoid = State.Root, State.Humanoid
	const start = os.clock()
	local plan: Core.Plan?
	local think_at, frame, walked = 0, 1 / 60, false
	local last, stuck = root.Position, 0

	--new targets and stars are seen here, so they don't have to stop it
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
		if targets then
			touch(field, now)
		end
		if now >= think_at or context.Changed then
			context.Changed = nil
			plan = Next(context, field, targets)
			think_at = now + THINK_EVERY
		end
		if not plan then
			return done(true)
		end
		const go = if Items.ComboCoconut[plan.ID] then GO_COMBO else GO_NOW
		if plan.Spare > go then
			wake_in(plan.Spare - go, plan.ID)
			return done(true)
		end
		walked = true

		const pos = root.Position
		const dx, dz = plan.X - pos.X, plan.Z - pos.Z
		const distance = dx * dx + dz * dz
		const there = distance < 0.25
		if there then
			--a star that is not down yet is waited for, else it goes on at once
			if plan.Leave <= THINK_EVERY then
				think_at = 0
			end
			humanoid:Move(Vector3.zero, false)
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

return { Run = Run, Next = Next, Falling = Falling }
