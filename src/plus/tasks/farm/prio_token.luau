const Types = require("@s/types")
const Manager = require("@s/core/manager")
const State = require("@s/state")

const FarmParticle = require("@s/movement").FarmParticle
const CheckRange = require("@s/tasks/farm/utils/check_range")
const Hit = require("@s/tasks/farm/utils/hit")
const TokenPick = require("@s/plus/token_pick")
const Remotes = require("@s/remotes")
const GetBuffTile = Remotes.GetBuffTile
const GetBuffInfo = Remotes.GetBuffInfo
const Red = require("@s/plus/red")

const Items = require("@s/listeners/state").Items
const Bucket = Items.Field
const TokensIdMap = Items.TokensIdMap

--- The token of a Precise Bee brings three targets. All three give a stack of Precision and collect every
--- ability token, so until there are ten stacks it is worth more than any other one.
const TARGETS = "Precision"
const TARGETS_VALUE = 4
const MOST_PRECISION = 10

const function is_targets(_pos: Vector3, data: any): boolean
	return data.Name == TARGETS
end

const function wants_targets(): boolean
	if not Red.WantsPrecise() then
		return false
	end
	const _, stacks = GetBuffInfo(TARGETS)
	return (stacks or 0) < MOST_PRECISION
end

Manager.Add("prio_token", function(context)
	const field = State.FieldName
	const bucket = if field then Bucket[field] else nil

	if not bucket then
		return false
	end

	const root = State.Root
	const start_pos = root.Position

	const speed = State.Humanoid.WalkSpeed
	const now = os.clock()

	--after a toy or a fight only what is an item
	const loot = context.LootOnly
	const items = bucket.ItemToken
	const sources: { Types.TokenSource } = {
		{ Bucket = bucket.Sticker, Value = 1 },
		{
			Bucket = bucket.PriorityToken,
			Value = 1,
			Filter = if loot
				then function(_, _, id: number): boolean
					return items[id] ~= nil
				end
				else nil,
		},
	}
	if not loot then
		if wants_targets() then
			table.insert(sources, { Bucket = bucket.BuffToken, Value = TARGETS_VALUE, Filter = is_targets })
		end
	end
	local id_bucket: any, id, nearest, nearestd = TokenPick(context, sources, not context.XFlame)

	if not context.IgnorePrioBuff and not loot then
		const bucket_buff = bucket.BuffToken
		local nearest_time, buff_dist

		const server_time = workspace:GetServerTimeNow()
		const prio_dist = if nearestd then nearestd * nearestd else nil

		for i, data in bucket_buff do
			const pos = data.Pos
			if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
				continue
			end

			const dx = pos.X - start_pos.X
			const dz = pos.Z - start_pos.Z
			const distance = dx * dx + dz * dz

			if prio_dist and distance >= prio_dist then
				continue
			end

			const tile = GetBuffTile(data.Name)
			const time_left = if tile then (tile.TimerDur - (server_time - tile.TimerStart)) else 0
			const time_left_p = if tile then (time_left / tile.TimerDur) else 0

			if
				time_left > 4
				or nearest_time and time_left_p > nearest_time
				or nearest_time and time_left_p == nearest_time and buff_dist and distance >= buff_dist
				or not CheckRange(pos, context.Origin, context.Range)
				or context.Avoid and Hit(context.Avoid, start_pos, pos)
			then
				continue
			end

			const token = TokensIdMap[i]
			if token and token.End - now - 0.5 < math.sqrt(distance) / speed then
				continue
			end

			nearest_time = time_left_p
			buff_dist = distance

			id_bucket = bucket_buff
			id = i
			nearest = pos
		end
	end

	return if nearest and id then FarmParticle(nearest, 4, id_bucket, id, true) else true
end, { "IgnorePrio", "PlannedTokens" })

Manager.EnabledTasks.prio_token = true
return nil
