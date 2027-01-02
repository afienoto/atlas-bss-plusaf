const Manager = require("@s/core/manager")
const State = require("@s/state")

const Red = require("@s/plus/red")
const BestSpot = require("@s/plus/red_core").BestSpot
const Plan = require("@s/plus/farm_plan")
const Items = require("@s/listeners/state").Items
const Bucket = Items.Flame

const GetField = require("@s/listeners/get_item_field")
const CheckRange = require("@s/tasks/farm/utils/check_range")
const Hit = require("@s/tasks/farm/utils/hit")

const StateConfig = require("@s/core/config").State
const GetBuffInfo = require("@s/remotes").GetBuffInfo
const FarmParticle = require("@s/movement").FarmParticle

const RANGE = 15

Manager.Add("xflame", function(context)
	const field = State.FieldName
	const field_pos = State.FieldPosition
	const field_size = State.FieldSize

	if not field or not field_pos or not field_size then
		return false
	end

	--in the plan what is near flames is worth more in a star
	if Plan.InCharge(context) then
		return true
	end

	const _started, scorching = GetBuffInfo("Scorching Star Aura")
	if not scorching or StateConfig.scorching_score ~= 0 and scorching > StateConfig.scorching_score then
		return true
	end

	-- Maintain precision if <20s left
	const started, combo = GetBuffInfo("Precision")
	const maintain = started and StateConfig.precise and combo == 10 and workspace:GetServerTimeNow() - started > 40

	if StateConfig.precise and Red.NeedsPrecision() or Plan.Falling() then
		const ok, walked = Plan.Run(context, field, { Targets = StateConfig.precise and Red.NeedsPrecision() })
		if not ok then
			return false
		elseif walked then
			return "again"
		end
	end
	if maintain then
		-- Farm Precise Targets
		if Manager.EnabledTasks.precise then
			const bucket = Items.Precise
			const collected = Items.PreciseCollected

			if not next(bucket) then
				Manager.EnabledTasks.precise_avoid = nil
				Manager.EnabledTasks.precise_maintain = nil
				Manager.EnabledTasks.precise = nil
			else
				const speed = State.Humanoid.WalkSpeed
				const start_pos = State.Root.Position

				local id
				local nearest, nearestd

				for i, instance in bucket do
					if instance.Touched or instance.Field ~= field or collected[i] then
						continue
					end

					const pos = instance.Position
					const dx = pos.X - start_pos.X
					const dz = pos.Z - start_pos.Z
					const distance = dx * dx + dz * dz

					if instance.End - os.clock() - 0.5 < math.sqrt(distance) / speed then
						continue
					end

					if nearestd and distance >= nearestd or context.Avoid and Hit(context.Avoid, start_pos, pos) then
						continue
					end

					id = i
					nearest = pos
					nearestd = distance
				end

				if nearest then
					FarmParticle(nearest, 6, bucket, id, nil, true)
					return false
				end
			end
		end

		-- Farm Target Practice Tokens
		const bucket = Items.Field[field]
		if not bucket then
			return false
		end

		const bucket_buff = bucket.BuffToken
		const start_pos = State.Root.Position

		local id
		local nearest, nearestd

		for i, data in bucket_buff do
			const pos = data.Pos
			if data.Name ~= "Precision" or not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
				continue
			end

			const dx = pos.X - start_pos.X
			const dz = pos.Z - start_pos.Z
			const distance = dx * dx + dz * dz

			if nearestd and distance >= nearestd or context.Avoid and Hit(context.Avoid, start_pos, pos) then
				continue
			end

			id = i
			nearest = pos
			nearestd = distance
		end

		if nearest and not FarmParticle(nearest, 4, bucket_buff, id, true) then
			return true
		end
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

	--the place with the most flames in reach, and closest to them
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
end, { "NoFarm" })
return nil
