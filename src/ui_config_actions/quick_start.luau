const Config = require("@s/core/config")
const State = require("@s/state")
const Hive = require("@s/features/hive")

const FALLBACK_FIELD = "Sunflower Field"

Config.OnChange("quick_start", function()
	const notify = assert(State.Notify)
	const ok, summary = pcall(Hive.Read)
	const color = if ok and summary.Color ~= "Mixed" then summary.Color else nil
	local changed = 0
	if color then
		changed = Hive.Apply(color)
	end
	--the field of a new player may not be in any setup
	if type(Config.Values.field) ~= "string" then
		Config.Set("field", FALLBACK_FIELD)
	end
	Config.Set("convert_honey", true)
	Config.Set("autofarm", true)
	notify(
		"Quick Start",
		if color
			then `{color} hive: {changed} options set, farming {Config.Values.field}. Hive > Undo Setup puts yours back`
			else `Farming {Config.Values.field}. Your hive has no clear color, so nothing else was changed`,
		{ Type = "success", Duration = 10 }
	)
end)

Config.OnChange("quick_stop", function()
	Config.Set("autofarm", false)
	State.Context.Cancelled = true
	State.Humanoid:Move(Vector3.zero, false)
	const notify = assert(State.Notify)
	notify("Stopped", "Nothing is done until you press Start Farming", { Type = "info" })
end)
return true
