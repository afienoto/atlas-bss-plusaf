const Manager = require("@s/core/manager")
const State = require("@s/state")

const Items = require("@s/listeners/state").Items

const Red = require("@s/features/red")
const Hit = require("@s/utils/hit")

const StateConfig = require("@s/core/config").State
const GetBuffInfo = require("@s/remotes").GetBuffInfo
const FarmParticle = require("@s/movement").FarmParticle

Manager.Add("xflame", function(context)
	const field = State.FieldName
	if not field then
		return false
	end

	const _, scorching = GetBuffInfo("Scorching Star Aura")
	if not scorching or StateConfig.scorching_score ~= 0 and scorching > StateConfig.scorching_score then
		return true
	end

	-- Precision about to run out goes before the flames
	const started, combo = GetBuffInfo("Precision")
	const maintain = started ~= nil and combo == 10 and Red.WantsPrecise() and Red.NeedsPrecision()

	if maintain then
		-- Farm Precise Targets
		if Manager.EnabledTasks.precise then
			const bucket = Items.Precise

			if not next(bucket) then
				Manager.EnabledTasks.preciseavoid = nil
				Manager.EnabledTasks.precisemaintain = nil
				Manager.EnabledTasks.precise = nil
			else
				const id, pos = Red.NextTarget(context, field)
				if id and pos then
					FarmParticle(pos, 2, bucket, id, nil, true)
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

	const spot = Red.FlameSpot(context)
	return if spot then FarmParticle(spot, 5) else true
end, true, { "Loot" })
return nil
