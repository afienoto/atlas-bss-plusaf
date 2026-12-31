--!strict
-- The error log and the decision to pause a task that keeps failing, with no Roblox access.

export type ErrorEntry = { Source: string, Message: string, Count: number, At: string }

const LIMIT = 50
const MESSAGE_LIMIT = 1500

const SHORT_LIMIT = 260

-- Diagnostic text only. Keep the helpers independent of the runtime and game state.
local function safePrefix(text, limit)
	local prefix = string.sub(text, 1, limit)
	local length, invalid = utf8.len(prefix)
	if not length and invalid then
		prefix = string.sub(prefix, 1, invalid - 1)
	end
	-- Some UTF-8 libraries accept encoded UTF-16 surrogates. Those bytes are never valid text.
	local surrogate = string.find(prefix, "\237[\160-\191]")
	return surrogate and string.sub(prefix, 1, surrogate - 1) or prefix
end

local REMOVED = "[private line removed]"
local privateKeys = {
	"authorization[:=]", "cookie[:=]", "webhook[:=]", "password[:=]", "token[:=]",
	"apikey[:=]", "secret[:=]", "sessionid[:=]", "roblosecurity[:=]",
	"sessionkey[:=]", "accesskey[:=]", "accesskeyid[:=]", "webhookurl[:=]",
	"auth[:=]", "privatekey[:=]", "passwd[:=]",
}

-- A timestamp contains colons but has no letter before the separator. Avoid testing
-- every private key for those lines. A second key may still need a continuation.
local function privateAssignment(line)
	local key = string.gsub(line, "[%s\"'_-]+", "")
	if not string.find(key, "%a[:=]") then
		return nil
	end
	local pending = nil
	for _, pattern in ipairs(privateKeys) do
		if string.find(key, pattern) then
			if
				string.find(key, pattern .. "$")
				or string.find(key, pattern .. "bearer$")
				or string.find(key, pattern .. "basic$")
			then
				return true
			end
			pending = false
		end
	end
	return pending
end

-- Check the complete line before shortening it. A private marker can be past the byte limit.
local function classifyLine(line, pending)
	local lower = string.lower(line)
	-- A folded authorization header can span a label, a scheme and a value.
	if pending and string.find(lower, "^%s*basic%s*$") then
		return REMOVED, true
	end
	if string.find(lower, "\\/", 1, true) then
		lower = string.gsub(lower, "\\/", "/")
	end
	if string.find(lower, ":", 1, true) or string.find(lower, "=", 1, true) then
		local continues = privateAssignment(lower)
		if continues ~= nil then
			return REMOVED, continues
		end
	end
	if string.find(lower, "bearer", 1, true) then
		if string.find(lower, "^%s*bearer%s*$") then
			return REMOVED, true
		elseif string.find(lower, "bearer%s+%S") then
			return REMOVED, false
		end
	end
	if
		string.find(lower, "http://", 1, true)
		or string.find(lower, "https://", 1, true)
		or string.find(lower, "ws://", 1, true)
		or string.find(lower, "wss://", 1, true)
		or string.find(lower, ".roblosecurity", 1, true)
	then
		return REMOVED, false
	end
	return line, false
end

-- A dangling assignment masks the next nonblank line, within this message only.
local function newRedactor()
	local pending = false
	return function(line)
		if pending and not string.find(line, "%S") then
			return line
		end
		local hide = pending
		local result, continues = classifyLine(line, pending)
		pending = continues
		return hide and REMOVED or result
	end
end

local function redactLines(text)
	return (string.gsub(text, "[^\r\n]+", newRedactor()))
end

-- Searching from the first non-space guarantees the greedy match succeeds on its first attempt.
local function trimLine(line)
	local first = string.find(line, "%S")
	return first and string.match(line, ".*%S", first) or ""
end

local function shortText(message, limit)
	local lines = {}
	local redact = newRedactor()
	for line in string.gmatch(message, "[^\r\n]+") do
		local text = redact(trimLine(line))
		if text ~= "" and not string.find(text, "^stack traceback") then
			table.insert(lines, string.sub(text, 1, limit))
			if #lines == 3 or #text >= limit then
				break
			end
		end
	end
	return safePrefix(table.concat(lines, " < "), limit)
end

--- One line of an error with its traceback, for the console: what went wrong and where
const function Short(message: string): string
	return shortText(message, SHORT_LIMIT)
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
		text = redactLines(text)
		for _, word in hide or {} do
			if #word > 2 then
				const pattern = string.gsub(word, "%W", "%%%0")
				text = string.gsub(text, pattern, "<player>")
			end
		end
		return text
	end

	const function clean(text: string): string
		return safePrefix(self.Clean(text), MESSAGE_LIMIT)
	end

	--- True when this error was not in the log yet
	function self.Record(source: string, message: string, at: string): boolean
		const text = clean(message)
		const from = clean(source)
		const timestamp = clean(at)
		for i, entry in entries do
			if entry.Source == from and entry.Message == text then
				entry.Count += 1
				entry.At = timestamp
				table.remove(entries, i)
				table.insert(entries, entry)
				return false
			end
		end

		table.insert(entries, { Source = from, Message = text, Count = 1, At = timestamp })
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
		const lines = { self.Clean(header), `{#entries} different errors (warnings not included)` }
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
