const Config = require("@s/core/config")
const OnChange = Config.OnChange
const State = require("@s/state")
const BoostMode = require("@s/features/boost_mode")
const FarmCheck = require("@s/features/farm_check")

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

OnChange("check_read", function()
	const notify = assert(State.Notify)
	const numbers, advice = FarmCheck.Read()
	const lines = table.clone(numbers)
	if not advice then
		table.insert(lines, `Farm {math.ceil(FarmCheck.Wait() / 60)} minutes more for advice`)
	elseif #advice == 0 then
		table.insert(lines, "Nothing stands out, it goes well")
	end
	for i, text in advice or {} do
		table.insert(lines, `{i}. {text}`)
	end
	notify("Farming Check", table.concat(lines, "\n"), { Type = "info", Persistent = true })
end)
OnChange("check_copy", function()
	const notify = assert(State.Notify)
	const ok = pcall(setclipboard, FarmCheck.Text())
	notify("Farming Check", if ok then "Copied" else "Your executor can't copy", {
		Type = if ok then "success" else "warning",
	})
end)
OnChange("check_reset", function()
	FarmCheck.Reset()
	const notify = assert(State.Notify)
	notify("Farming Check", "Measuring from now on", { Type = "info" })
end)

return nil
