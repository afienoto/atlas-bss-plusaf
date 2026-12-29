--!strict
-- The error log and the decision to pause a task that keeps failing, with no Roblox access.

export type ErrorEntry = { Source: string, Message: string, Count: number, At: string }

const LIMIT = 50
const MESSAGE_LIMIT = 1500

const SHORT_LIMIT = 260

--- One line of an error with its traceback, for the console: what went wrong and where
const function Short(message: string): string
	const lines: { string } = {}
	for line in string.gmatch(message, "[^\n]+") do
		const text = string.match(line, "^%s*(.-)%s*$") or line
		if text ~= "" and not string.find(text, "^stack traceback", 1) and #lines < 3 then
			table.insert(lines, text)
		end
	end
	return string.sub(table.concat(lines, " < "), 1, SHORT_LIMIT)
end

const FAILURES = 5
const WINDOW = 60
const PAUSE = 180
const PAUSE_LIMIT = 1800

--- `hide` holds words that must not end up in the log, like the name of the account.
const function NewLog(hide: { string }?)
	const entries: { ErrorEntry } = {}
	const self = {}

	--- Takes out the words to hide, whatever the length
	function self.Clean(text: string): string
		for _, word in hide or {} do
			if #word > 2 then
				const pattern = string.gsub(word, "%W", "%%%0")
				text = string.gsub(text, pattern, "<player>")
			end
		end
		return text
	end

	const function clean(text: string): string
		return string.sub(self.Clean(text), 1, MESSAGE_LIMIT)
	end

	--- True when this error was not in the log yet
	function self.Record(source: string, message: string, at: string): boolean
		const text = clean(message)
		const from = clean(source)
		for i, entry in entries do
			if entry.Source == from and entry.Message == text then
				entry.Count += 1
				entry.At = at
				table.remove(entries, i)
				table.insert(entries, entry)
				return false
			end
		end

		table.insert(entries, { Source = from, Message = text, Count = 1, At = at })
		if #entries > LIMIT then
			table.remove(entries, 1)
		end
		return true
	end

	function self.Count(): number
		return #entries
	end

	--- Newest first
	function self.Text(header: string): string
		const lines = { header, `{#entries} different errors` }
		for i = #entries, 1, -1 do
			const entry = entries[i]
			table.insert(lines, "")
			table.insert(lines, `[{entry.Source}] x{entry.Count}, last at {entry.At}`)
			table.insert(lines, entry.Message)
		end
		return table.concat(lines, "\n")
	end

	return self
end

--- Pauses what fails again and again, a bit longer every time.
const function NewBreaker()
	const failures: { [string]: { number } } = {}
	const paused_until: { [string]: number } = {}
	const times: { [string]: number } = {}
	const self = {}

	--- Seconds the task is paused for from now, nil while it may go on
	function self.Fail(name: string, now: number): number?
		const recent = failures[name] or {}
		failures[name] = recent
		table.insert(recent, now)
		while recent[1] and now - recent[1] > WINDOW do
			table.remove(recent, 1)
		end
		if #recent < FAILURES then
			return nil
		end

		table.clear(recent)
		times[name] = (times[name] or 0) + 1
		const seconds = math.min(PAUSE * 2 ^ (times[name] - 1), PAUSE_LIMIT)
		paused_until[name] = now + seconds
		return seconds
	end

	function self.Paused(name: string, now: number): boolean
		const time = paused_until[name]
		return time ~= nil and now < time
	end

	return self
end

return {
	NewLog = NewLog,
	NewBreaker = NewBreaker,
	Short = Short,
}
