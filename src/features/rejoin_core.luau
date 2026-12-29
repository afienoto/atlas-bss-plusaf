--!strict
-- When and how fast to join again, with no Roblox access.

const FIRST = 10
const LONGEST = 300

--- Words of messages after which joining again is wrong: the player was removed on purpose, or plays
--- somewhere else now.
const STOP = { "ban", "kicked", "moderat", "another device", "same account", "different device", "273", "267" }

const function Wait(attempt: number): number
	return math.min(FIRST * 2 ^ (attempt - 1), LONGEST)
end

const function May(message: string): boolean
	const text = string.lower(message)
	for _, word in STOP do
		if string.find(text, word, 1, true) then
			return false
		end
	end
	return text ~= ""
end

--- Runs after the teleport. Says what is wrong instead of failing silently when the download does not work.
const function StartCode(url: string): string
	return table.concat({
		`local ok, code = pcall(function() return game:HttpGet("{url}") end)`,
		"local start = ok and loadstring(code)",
		--the loader keeps this one, right after a lost connection the download can fail as well
		'if not start then pcall(function() start = loadstring(readfile("atlas/_script.lua")) end) end',
		'if start then start() else warn("Atlas BSS Plus could not be downloaded after the rejoin") end',
	}, "\n")
end

return { Wait = Wait, May = May, StartCode = StartCode }
