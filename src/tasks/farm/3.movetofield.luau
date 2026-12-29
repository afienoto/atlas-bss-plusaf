const Manager = require("@s/core/manager")
const State = require("@s/state")

const Movement = require("@s/movement")
const Pathfind = require("@s/movement/pathfinding").Pathfind
const Field = require("@s/movement/field")
const Escape = require("@s/features/keep_away_core").Escape

const ENTRY_RANGE, ENTRY_EXTRA = 28, 8

Manager.Add("movetofield", function(context)
	const root = State.Root
	const player_pos = root.Position

	const field = State.FieldName
	local pos = State.FieldPosition

	if not field or not pos then
		return false
	end

	if Field.Find(player_pos) == field then
		return true
	end

	if not Movement.GummyLeave() then
		return false
	end

	if field == "Coconut Field" then
		pos += Vector3.new(0, 0, -10)
	end

	--not to the middle when a boss is waiting there, but to a place out of its reach
	const mob, size = context.AvoidMob, State.FieldSize
	if mob and mob.Parent and size and Field.Find(mob.Position) == field then
		const reach = (context.AvoidMobRange or ENTRY_RANGE) + ENTRY_EXTRA
		const point = Escape(player_pos, mob.Position, pos, size, reach)
		const entry = Vector3.new(point.X, pos.Y, point.Z)
		--right at the edge another field may begin, and then it would never arrive
		if Field.Find(entry) == field then
			pos = entry
		end
	end

	if not Pathfind(pos, field) then
		return false
	end

	return Field.Find(root.Position) == field
end, true, { "IgnoreField" })

Manager.EnabledTasks.movetofield = true
return nil
