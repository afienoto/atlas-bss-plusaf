-- Everything someone needs to help, in one text: errors, what is missing, options and the last lines of the
-- console. The player copies it, nothing is sent. Texts like the webhook are left out, only switches are in.
const State = require("@s/state")
const Config = require("@s/core/config")
const Errors = require("@s/plus/errors")
const SelfCheck = require("@s/plus/self_check")
const Session = require("@s/features/session").State
const Format = require("@s/utils/format")
const Hive = require("@s/plus/hive")
const FarmCheck = require("@s/plus/farm_check")
const HiveText = require("@s/plus/hive_text")
const History = require("@s/plus/boost_history")

const PATH = "atlas/_report.txt"

const function options(): string
	const changed = {}
	for id, default in Config.Defaults do
		const value = Config.Values[id]
		if type(default) == "boolean" and type(value) == "boolean" and value ~= default then
			table.insert(changed, if value then id else `not {id}`)
		end
	end
	table.sort(changed)
	return if #changed > 0 then table.concat(changed, ", ") else "all as they came"
end

const function missing(): string
	const parts = {}
	for _, line in (SelfCheck()) do
		if not line.OK then
			table.insert(parts, `{line.Name} ({line.Feature}): {line.Error or "missing"}`)
		end
	end
	return if #parts > 0 then table.concat(parts, "\n") else "nothing"
end

const function Text(): string
	const ok, summary = pcall(Hive.Read)
	const check_ok, check = pcall(FarmCheck.Text)
	const config = State.SelectedConfig
	const elapsed = math.max(os.clock() - Session.Start, 1)
	const now = `{State.StatusText or "nothing"}, field {tostring(State.FieldName)}, {State.Bees or 0} bees`
	return Errors.Clean(table.concat({
		Errors.Text(),
		"\n== Now",
		`{now}, {if ok then summary.Color else "unknown"} hive, config {if type(config) == "string"
				and config ~= ""
			then config
			else "none"}`,
		`uptime {Format.FormatTime(elapsed)}, {Format.FormatNum(Session.Honey / elapsed * 3600)} honey per hour`,
		"\n== Farming Check",
		if check_ok then check else "could not be read",
		"\n== Hive",
		HiveText(),
		"\n== Last boosts",
		History.Text(),
		"\n== Missing",
		missing(),
		"\n== Changed options",
		options(),
		"\n== Console",
		table.concat(State.Log, "\n"),
	}, "\n"))
end

const function Copy()
	const text = Text()
	pcall(function()
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(PATH, text)
	end)
	const ok = pcall(setclipboard, text)
	const notify = assert(State.Notify)
	notify(
		"Report",
		if ok then "Copied, paste it where you ask for help" else `Your executor can't copy. It is in {PATH}`,
		{ Type = if ok then "success" else "warning", Duration = 8 }
	)
end

return { Text = Text, Copy = Copy }
