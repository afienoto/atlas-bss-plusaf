-- Only what nothing works without. Everything else is replaced in .vscode/prelude.luau or turned off by itself.
const Screen = require("@s/plus/screen")
const Services = require("@s/services")
const ReplicatedStorage = Services.ReplicatedStorage

const CACHE_SECONDS = 60

const function works(check: () -> unknown): (boolean, string)
	const ok, result = pcall(check)
	return ok and result ~= nil and result ~= false, if ok then "gives nothing" else tostring(result)
end

--- What is missing as text, or nil when the script can start
return function(): string?
	const lines: { string } = {}
	const function need(name: string, check: () -> unknown)
		const ok, reason = works(check)
		if not ok then
			table.insert(lines, `- {name}: {reason}`)
		end
	end

	need("debug.getupvalue", function()
		const kept = {}
		const function probe()
			return kept
		end
		return debug.getupvalue(probe, 1) == kept
	end)

	local stats: any
	need("require of game modules", function()
		stats = (require :: any)(ReplicatedStorage:WaitForChild("ClientStatCache", 30))
		return stats.Get ~= nil
	end)
	if #lines > 0 then
		return `Missing or broken:\n{table.concat(lines, "\n")}\n\nTry the newest version of your executor.`
	end

	Screen.Step("waiting for your stats")
	Services.WaitWhile(function()
		const ok, cache = pcall(debug.getupvalue, stats.Get, 1)
		return not ok or type(cache) ~= "table"
	end, CACHE_SECONDS)
	need("your stats", function()
		return type(debug.getupvalue(stats.Get, 1)) == "table"
	end)
	return if #lines > 0
		then `The game did not load your stats:\n{table.concat(lines, "\n")}\n\nWait until you can walk, then run it again.`
		else nil
end
