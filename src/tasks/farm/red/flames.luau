const Manager = require("@s/core/manager")
const State = require("@s/state")

const Bucket = require("@s/listeners/state").Items.Flame
const StateConfig = require("@s/core/config").State

const GetField = require("@s/listeners/get_item_field")
const CheckRange = require("@s/tasks/farm/utils/check_range")
const Hit = require("@s/tasks/farm/utils/hit")
const BestSpot = require("@s/plus/red_core").BestSpot
const Wants = require("@s/plus/quest_wants").Now

const GetBuffInfo = require("@s/remotes").GetBuffInfo
const FarmParticle = require("@s/movement").FarmParticle

const RANGE = 15

Manager.Add("flames", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.flames = nil
		return true
	end

	const field = State.FieldName
	const field_pos = State.FieldPosition
	const field_size = State.FieldSize

	if not field or not field_pos or not field_size then
		return false
	end

	const wanted = StateConfig.flames or Wants.Flames
	const flame = if wanted then GetBuffInfo("Flame Heat") else nil
	local _, scorching

	if StateConfig.scorching then
		_, scorching = GetBuffInfo("Scorching Star Aura")
	end

	if
		(not wanted or not Wants.Flames and flame and workspace:GetServerTimeNow() - flame <= 4)
		and (not scorching or StateConfig.scorching_score ~= 0 and scorching >= StateConfig.scorching_score)
	then
		return true
	end

	const allowed = {}

	for pos, data in Bucket do
		-- stylua: ignore
		if GetField(pos, data, Bucket, pos) ~= field
			or not CheckRange(pos, context.Origin, context.Range)
		then
			continue
		end

		allowed[pos] = true
	end

	const root = State.Root.Position
	const points = {}
	for pos in allowed do
		table.insert(points, { X = pos.X, Z = pos.Z })
	end
	const half_x, half_z = field_size.X * 0.5, field_size.Z * 0.5
	const spot = BestSpot(points, RANGE, function(x: number, z: number): boolean
		return math.abs(x - field_pos.X) <= half_x
			and math.abs(z - field_pos.Z) <= half_z
			and not (context.Avoid and Hit(context.Avoid, root, Vector3.new(x, root.Y, z)))
	end)
	const best_pos = if spot then Vector3.new(spot.X, 0, spot.Z) else nil

	return if best_pos then FarmParticle(best_pos, 5) else true
end, { "NoFarm", "Planned" })
return nil
