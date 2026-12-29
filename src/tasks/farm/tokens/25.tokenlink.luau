const Manager = require("@s/core/manager")
const State = require("@s/state")

const FarmParticle = require("@s/movement").FarmParticle
const TokenPick = require("@s/tasks/farm/token_pick")
const Bucket = require("@s/listeners/state").Items.Field

Manager.Add("tokenlink", function(context)
	const field_name = State.FieldName
	const field = if field_name then Bucket[field_name] else nil
	if not field then
		return false
	end

	const bucket, id, pos = TokenPick(context, { { Bucket = field.TokenLink, Value = 1 } }, not context.XFlame)
	return if pos and id then FarmParticle(pos, 4, bucket, id, true) and "again" else true
end, true, { "IgnorePrio" })

Manager.EnabledTasks.tokenlink = true
return nil
