const Manager = require("@s/core/manager")
const State = require("@s/state")

const Bucket = require("@s/listeners/state").Items.Lob
const Lobs = require("@s/plus/lobs")
const Core = require("@s/plus/lobs_core")

const WaitWhile = require("@s/services").WaitWhile
const FarmParticle = require("@s/movement").FarmParticle
const StateConfig = require("@s/core/config").Values

const GetField = require("@s/listeners/get_item_field")
const CheckRange = require("@s/tasks/farm/utils/check_range")
const Hit = require("@s/tasks/farm/utils/hit")

--- With less than this left over it is time to go. Twice as long would catch a few more, but means standing there
const GO_NOW = 0.6
--- After the ball was in the ground the news that it was caught takes a moment
const LAST_LOOK = 0.3

Manager.Add("lobs", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.lobs = nil
		return true
	end

	-- stylua: ignore start
	const field = State.FieldName
	if not field then return false end
	-- stylua: ignore end

	if Lobs.Luck.Paused(os.clock()) then
		return true
	end

	const start_pos = State.Root.Position
	const targets = {}

	for i, data in Bucket do
		const key = Core.Key(data.Name)
		if not StateConfig[key] then
			Bucket[i] = nil
			continue
		end
		if GetField(data.Pos, data, Bucket, i) ~= field then
			continue
		end

		const landings = {}
		for _, landing in data.Landings do
			const pos = Vector3.new(landing.X, start_pos.Y, landing.Z)
			if
				CheckRange(pos, context.Origin, context.Range)
				and not (context.Avoid and Hit(context.Avoid, start_pos, pos))
			then
				table.insert(landings, landing)
			end
		end

		const prio = StateConfig[`{key}_prio`]
		table.insert(targets, {
			ID = i,
			Landings = landings,
			Priority = if type(prio) == "number" then prio else 1,
		})
	end

	const pick = Lobs.Pick(targets)
	if not pick then
		return true
	end
	if pick.Slack > GO_NOW then
		--there is time for tokens and flowers
		Lobs.WakeIn(Core.Spare(pick.Slack), pick.ID)
		return true
	end

	const id = pick.ID
	if not FarmParticle(Vector3.new(pick.X, start_pos.Y, pick.Z), Lobs.REACH, Bucket, id) then
		return false
	end
	WaitWhile(function()
		return not context.Cancelled and not context.Cancelled2 and Bucket[id] ~= nil
	end, math.max(pick.At + LAST_LOOK - os.clock(), 0.05))

	if Bucket[id] and os.clock() > pick.At then
		Lobs.Luck.Missed(os.clock())
	end
	return not context.Cancelled and not context.Cancelled2
end, { "NoFarm" })
return nil
