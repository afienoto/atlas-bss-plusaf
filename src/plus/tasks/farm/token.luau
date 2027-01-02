const Types = require("@s/types")
const Manager = require("@s/core/manager")
const State = require("@s/state")

const StateConfig = require("@s/core/config").State
const CheckOverlap = require("@s/tasks/farm/overlap")
const FarmParticle = require("@s/movement").FarmParticle
const TokenPick = require("@s/plus/token_pick")
const Wants = require("@s/plus/quest_wants").Now

const Bucket = require("@s/listeners/state").Items.Field

--- Boost tokens fill the stars, abilities pay more than a honey token
const BUFF_VALUE = 1.5
const TOKEN_VALUE = 1
const HONEY_VALUE = 0.5
const PRIORITY_VALUE = 2

Manager.Add("token", function(context)
	const sources: { Types.TokenSource } = {}
	--only what is inside balloons and marks, when those are farmed
	const filter = if context.NoFarm
			or context.Avoid
			or not StateConfig.balloons and not StateConfig.marks
		then nil
		else CheckOverlap

	const function add(field: Types.FieldBucket)
		if context.LootTreats or (StateConfig.honey_tokens or Wants.Honey) and not context.LootOnly then
			table.insert(sources, { Bucket = field.TreatToken, Value = HONEY_VALUE, Filter = filter })
		end
		if context.LootOnly then
			table.insert(sources, { Bucket = field.ItemToken, Value = TOKEN_VALUE })
			if context.IgnorePrio then
				table.insert(sources, { Bucket = field.Sticker, Value = PRIORITY_VALUE })
			end
			return
		end
		table.insert(sources, { Bucket = field.BuffToken, Value = BUFF_VALUE, Filter = filter })
		table.insert(sources, { Bucket = field.Token, Value = TOKEN_VALUE, Filter = filter })

		--these have tasks of their own, unless those are skipped
		if context.IgnorePrio then
			table.insert(sources, { Bucket = field.PriorityToken, Value = PRIORITY_VALUE })
			table.insert(sources, { Bucket = field.Sticker, Value = PRIORITY_VALUE })
		end
		if context.IgnorePrio or context.IgnoreTokenLink then
			table.insert(sources, { Bucket = field.TokenLink, Value = PRIORITY_VALUE })
		end
	end

	if context.NoField then
		for _, field in Bucket do
			add(field)
		end
	else
		const field_name = State.FieldName
		const field = if field_name then Bucket[field_name] else nil
		if not field then
			return false
		end
		add(field)
	end

	const bucket, id, pos = TokenPick(context, sources)
	return if pos and id then FarmParticle(pos, 4, bucket, id, true) else true
end, { "PlannedTokens" })

Manager.EnabledTasks.token = true
return nil
