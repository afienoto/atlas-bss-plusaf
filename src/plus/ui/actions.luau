-- What the buttons of Plus do.
const Types = require("@s/types")
const Config = require("@s/core/config")
const OnChange = Config.OnChange
const State = require("@s/state")
const Errors = require("@s/plus/errors")
const SelfCheck = require("@s/plus/self_check")
const BoostMode = require("@s/plus/boost_mode")
const FarmCheck = require("@s/plus/farm_check")
const Preset = require("@s/plus/preset_config")
const CreateSettings = require("@s/ui_modals/settings")
const UpdateConfigLabels = require("@s/ui_config_actions/10.config")

const Schemas = {
	require("@s/plus/ui/modals/rbc_materials"),
	require("@s/plus/ui/modals/rbc_upgrades"),
	require("@s/plus/ui/modals/rbc_bees"),
}
const Modals: { [string]: (Types.UI) -> () } = {
	rbc_materials_open = CreateSettings(Schemas[1], "Used in the rounds from Minimum Round (Materials) on."),
	rbc_upgrades_open = CreateSettings(Schemas[2], "0 never, 5 automatic, 10 first. Needs Buy Custom Upgrades."),
	rbc_beepriority_open = CreateSettings(Schemas[3], "0 last, 5 automatic (your color, combos, level), 10 first."),
}

const function notify(title: string, text: string, options: Types.NotificationOptions?)
	assert(State.Notify)(title, text, options)
end

const function copy(title: string, text: string, else_where: string?)
	const ok = pcall(setclipboard, text)
	notify(title, if ok then "Copied" else `Your executor can't copy{else_where or ""}`, {
		Type = if ok then "success" else "warning",
		Duration = 8,
	})
end

OnChange("boost_start", function()
	const ok, text = BoostMode.Start(Config.State.boost_level)
	notify(if ok then "Boost" else "Boost not started", text, {
		Type = if ok then "success" else "warning",
		Duration = 8,
	})
end)
OnChange("boost_stop", BoostMode.Stop)

OnChange("check_read", function()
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
	copy("Farming Check", FarmCheck.Text())
end)
OnChange("check_reset", function()
	FarmCheck.Reset()
	notify("Farming Check", "Measuring from now on", { Type = "info" })
end)

OnChange("errors_copy", function()
	if Errors.Count() == 0 then
		notify("Errors", "Nothing went wrong so far", { Type = "success" })
		return
	end
	Errors.Save()
	copy("Errors", Errors.Text(), `. They are in {Errors.Path}`)
end)
OnChange("report_copy", require("@s/plus/report").Copy)
OnChange("dapper_show", require("@s/plus/dapper").Show)

OnChange("self_check", function()
	const lines, failed = SelfCheck()
	const console = assert(State.Console)
	for _, line in lines do
		if line.OK then
			console.Log("OK", line.Name)
		else
			console.Warn("MISSING", `{line.Name}: {line.Feature}`)
			Errors.Record(`check {line.Name}`, `{line.Error or "missing"}. Needed for: {line.Feature}`)
		end
	end
	notify(
		"Self Check",
		if failed == 0
			then `All {#lines} checks passed`
			else `{failed} of {#lines} checks failed, see the console or Copy Errors`,
		{ Type = if failed == 0 then "success" else "warning", Duration = 10 }
	)
end)

const function preset(ok: boolean, err: string?, text: string)
	notify(if ok then Preset.Name else "Error", if ok then text else err or "That did not work", {
		Type = if ok then "success" else "error",
		Duration = 8,
	})
	UpdateConfigLabels()
end

const function loaded_text(): string
	const more = if Preset.IsOld() then ". There are new settings: Make Red 21 New Again" else ""
	return `{Preset.Name} is on. Farming {Preset.FieldText()}{more}`
end

OnChange("preset_red_load", function()
	const ok, err = Preset.Load()
	preset(ok, err, loaded_text())
end)
OnChange("preset_red_new", function()
	const ok, err = Preset.Load(true)
	preset(ok, err, loaded_text())
end)
OnChange("preset_red_start", function()
	const ok, err = Preset.StartWith()
	preset(ok, err, "Used from the next start on. Load it to use it now")
end)

return {
	Schemas = Schemas,
	Setup = function(library: Types.UI)
		require("@s/plus/ui/window_look")(library)
		for id, open in Modals do
			OnChange(id, function()
				open(library)
			end)
		end
	end,
}
