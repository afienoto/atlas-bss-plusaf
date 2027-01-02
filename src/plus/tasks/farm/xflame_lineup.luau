const Manager = require("@s/core/manager")
const State = require("@s/state")

const Items = require("@s/listeners/state").Items
const StateConfig = require("@s/core/config").State
const GetBuffInfo = require("@s/remotes").GetBuffInfo

--- The size of an X-Flame, and how far from the middle of the field it is still worth to walk
const LEAST, BIG = 18, 22
const RANGE, BIG_RANGE = 40, 30

--- Before and in a Scorching Star everything is collected around the middle of the field, where the X-Flame burns.
--- Atlas also stood in one target until it was over. The targets are walked through by the tasks after this one.
Manager.Add("xflame_lineup", function(context)
	const field_pos = State.FieldPosition
	if not State.FieldName or not field_pos then
		return false
	end

	const xflame, scorching = Items.XFlame, Items.Scorching
	if
		not xflame
		or xflame < LEAST
		or not GetBuffInfo("Scorching Star Aura") and (not scorching or scorching < StateConfig.xflame_tokens)
	then
		return true
	end

	context.Range = if xflame >= BIG then BIG_RANGE else RANGE
	context.Origin = field_pos
	context.XFlame = true
	return true
end, { "Avoid", "NoFarm", "Range", "Origin" })
return nil
