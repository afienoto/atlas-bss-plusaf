const Config = require("@s/core/config")
const State = require("@s/state")
const Errors = require("@s/core/errors")
const Hive = require("@s/features/hive")

const FALLBACK_FIELD = "Sunflower Field"

--- The setup for the hive, but only the first time: after that every start would undo what the player changed
const function first_setup(): (string, boolean)
	if Hive.WasApplied() then
		return "", true
	end
	const ok, summary = pcall(Hive.Read)
	if not ok then
		Errors.Record("read hive", tostring(summary))
		return ". Your hive could not be read, see Settings > Copy Report For Help", false
	elseif summary.Color == "Mixed" then
		const colors = summary.Colors
		return `. Your hive has {colors.Red} red, {colors.Blue} blue and {colors.White} other bees, `
			.. "so pick a setup yourself on the Hive tab",
			true
	end
	const changed = Hive.Apply(summary.Color)
	if changed == 0 then
		return "", true
	end
	return `. Set {changed} options for your {summary.Color} hive, Hive > Undo Setup puts yours back`, true
end

Config.OnChange("quick_start", function()
	const notify = assert(State.Notify)
	const text, ok = first_setup()
	--the field of a new player may not be in any setup
	if type(Config.Values.field) ~= "string" then
		Config.Set("field", FALLBACK_FIELD)
	end
	Config.Set("convert_honey", true)
	Config.Set("autofarm", true)
	notify("Started", `Farming {Config.Values.field}{text}`, {
		Type = if ok then "success" else "warning",
		Duration = if text == "" then 4 else 10,
	})
end)

Config.OnChange("quick_stop", function()
	Config.Set("autofarm", false)
	State.Context.Cancelled = true
	State.Humanoid:Move(Vector3.zero, false)
	const notify = assert(State.Notify)
	notify("Stopped", "Nothing is done until you press Start Farming", { Type = "info" })
end)
return true
