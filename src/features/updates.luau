-- Tells when a newer version is on GitHub. Only downloads a small text file, nothing about the player is sent.
const State = require("@s/state")
const Title = require("@s/build_title")
const SOURCE_URL = require("@s/utils/constants/source_url")
const Core = require("@s/features/updates_core")
const Errors = require("@s/core/errors")

const VERSION_URL = string.gsub(SOURCE_URL, "script%.lua$", "version.txt")

local told: string?
local starting = false

const function get(url: string): string?
	const ok, text = pcall(function(): unknown
		return (game :: any):HttpGet(url)
	end)
	return if ok and type(text) == "string" then text else nil
end

--- `ask`: the player pressed the button, so say something in any case
const function Check(ask: boolean?)
	const notify = State.Notify
	const latest = get(VERSION_URL)
	if not notify then
		return
	elseif not latest then
		if ask then
			notify("Updates", "GitHub did not answer", { Type = "warning" })
		end
	elseif Core.Newer(latest, Title) then
		if ask or told ~= latest then
			told = latest
			notify(
				"Update",
				`{Core.Name(latest)} is out, you have {Core.Name(Title)}. Settings > Update Now`,
				{ Type = "info", Duration = 20 }
			)
		end
	elseif ask then
		notify("Updates", `{Core.Name(Title)} is the newest`, { Type = "success" })
	end
end

--- Starts the newest version in place of this one. This one goes on when the download can't be used.
const function UpdateNow()
	const notify = assert(State.Notify)
	if starting then
		return
	end
	starting = true
	notify("Update", "Downloading", { Type = "info" })
	const code = get(SOURCE_URL)
	local start, problem
	if code and string.find(code, "Atlas BSS Plus", 1, true) then
		start, problem = loadstring(code)
	else
		start, problem = nil, "the download failed"
	end
	starting = false
	if not start then
		Errors.Record("update", tostring(problem))
		notify("Update", `Not updated: {problem}`, { Type = "error", Duration = 10 })
		return
	end
	--the new one closes this window when it opens its own
	task.spawn(start)
end

return { Check = Check, UpdateNow = UpdateNow }
