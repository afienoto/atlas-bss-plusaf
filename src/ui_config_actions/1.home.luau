const Config = require("@s/core/config")
const OnChange = Config.OnChange
const State = require("@s/state")
const BoostMode = require("@s/features/boost_mode")

OnChange("discord_copy", function()
	const notify = assert(State.Notify)
	notify("Discord", "Copied the invite! (discord.gg/KevBAZ3SE9)")
	setclipboard("discord.gg/KevBAZ3SE9")
end)

OnChange("boost_start", function()
	const notify = assert(State.Notify)
	const ok, text = BoostMode.Start(Config.State.boost_level)
	notify(if ok then "Boost" else "Boost not started", text, {
		Type = if ok then "success" else "warning",
		Duration = 8,
	})
end)
OnChange("boost_stop", BoostMode.Stop)

return nil
