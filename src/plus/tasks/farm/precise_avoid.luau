const Manager = require("@s/core/manager")
const State = require("@s/state")

const StateConfig = require("@s/core/config").State
const GetBuffInfo = require("@s/remotes").GetBuffInfo

const Items = require("@s/listeners/state").Items
const Confirm = require("@s/plus/precise").Confirm
const Group = Items.PreciseGroup
const Bucket = Items.Precise

const CheckRange = require("@s/tasks/farm/utils/check_range")
const Hit = require("@s/tasks/farm/utils/hit")
const Red = require("@s/plus/red")

const Services = require("@s/services")
const CoreStats = Services.LocalPlayer.CoreStats
const Capacity = CoreStats.Capacity
const Pollen = CoreStats.Pollen

Manager.Add("precise_avoid", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.precise_avoid = nil
		Manager.EnabledTasks.precise_maintain = nil
		Manager.EnabledTasks.precise = nil
		return false
	end

	-- stylua: ignore start
	const field = State.FieldName
	if not field then return false end
	-- stylua: ignore end

	const convert = StateConfig.convert_precise_stand
		and Pollen.Value / Capacity.Value * 100 >= StateConfig.convert_precise_stand_at

	const wanted = Red.WantsPrecise()
	if not wanted and not convert then
		return true
	end

	-- Collect all 3 targets during scorching
	local scorching_collect_all = if StateConfig.scorching then GetBuffInfo("Scorching Star Aura") else nil

	-- Collect mark if <3 during scorching
	if scorching_collect_all then
		local count = 0
		for _ in Items.PreciseMark do
			count += 1
		end

		if count < 3 then
			scorching_collect_all = false
		end
	end

	-- A mark needs targets left out, so only while Precision can wait for the next ones
	const collectmark = not scorching_collect_all and StateConfig.precise_mark and Red.CanSpareForMark()

	if not collectmark then
		const id, pos = Red.NextTarget(context, field)
		if id and pos then
			context.Precise = { ID = id, Action = "Collect", Pos = pos }
		end
		return true
	end

	const speed = State.Humanoid.WalkSpeed
	const start_pos = State.Root.Position

	local id, nearest_action
	local nearest, nearestd

	for i, instance in Bucket do
		if instance.Touched or instance.Field ~= field or Confirm.Waiting(i, os.clock()) then
			continue
		end

		local action
		local group_amount = 0
		const group = Group[i]

		for instance2, group2 in Group do
			if group == group2 then
				group_amount += 1
				const target = Bucket[instance2]

				if target and not target.Mark and target.Touched then
					action = "Collect"
				end
			end
		end

		if not action then
			if group_amount == 3 and instance.Mark then
				action = "Purple"
			else
				const avoid = context.Avoid or {}
				context.Avoid = avoid

				avoid[instance.Position] = 8
			end
		end

		if action then
			const pos = instance.Position
			const dx = pos.X - start_pos.X
			const dz = pos.Z - start_pos.Z
			const distance = dx * dx + dz * dz

			if instance.End - os.clock() - 0.5 < math.sqrt(distance) / speed then
				continue
			end

			if
				nearestd and distance >= nearestd
				or context.XFlame and not CheckRange(pos, context.Origin, context.Range)
				or context.Avoid and Hit(context.Avoid, start_pos, pos)
			then
				continue
			end

			id = i
			nearest = pos
			nearestd = distance
			nearest_action = action
		end
	end

	if id and nearest_action and nearest then
		context.Precise = {
			ID = id,
			Action = nearest_action,
			Pos = nearest,
		}
	end

	return true
end, { "NoFarm" })
return nil
