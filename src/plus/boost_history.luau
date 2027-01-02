-- The last boosts, the ones of Boost Mode and the ones the player made, kept between sessions.
const HttpService = require("@s/services").HttpService
const Format = require("@s/utils/format")

const PATH = "atlas/_boosts.json"
const MOST = 10

export type BoostRecord = {
	--- When it ended, by os.time
	At: number,
	Level: string,
	Field: string,
	Seconds: number,
	--- Stacks of the field boost on average
	Stacks: number,
	Honey: number,
	Used: { [string]: number },
	--- Scorching Stars, and how far they grew on average
	Stars: number,
	Star: number,
}

local list: { BoostRecord }?

const function is_record(entry: any): boolean
	if type(entry) ~= "table" or type(entry.Used) ~= "table" or type(entry.Level) ~= "string" then
		return false
	end
	for _, name in { "At", "Seconds", "Stacks", "Honey", "Stars", "Star" } do
		if type(entry[name]) ~= "number" then
			return false
		end
	end
	return type(entry.Field) == "string"
end

--- The newest first
const function List(): { BoostRecord }
	if list then
		return list
	end
	const found: { BoostRecord } = {}
	const ok, saved = pcall(function()
		return if isfile(PATH) then HttpService:JSONDecode(readfile(PATH)) else nil
	end)
	for _, entry in if ok and type(saved) == "table" then saved else {} do
		if is_record(entry) and #found < MOST then
			table.insert(found, entry :: any)
		end
	end
	list = found
	return found
end

const function Add(record: BoostRecord)
	const all = List()
	table.insert(all, 1, record)
	all[MOST + 1] = nil
	pcall(function()
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(PATH, HttpService:JSONEncode(all))
	end)
end

const function used_text(used: { [string]: number }): string
	const parts = {}
	for item, count in used do
		if type(count) == "number" and count > 0 then
			table.insert(parts, `{count} {item}`)
		end
	end
	table.sort(parts)
	return if #parts > 0 then table.concat(parts, ", ") else "nothing"
end

--- One boost in a line, short for Home
const function Line(record: BoostRecord, short: boolean?): string
	const minutes = math.max(record.Seconds / 60, 1 / 60)
	const text = string.format(
		"%s %s, %d min x%.1f: %s, %s a minute",
		if record.Level == "Watch" then "Yours" else record.Level,
		record.Field,
		math.floor(minutes + 0.5),
		record.Stacks,
		Format.FormatNum(record.Honey),
		Format.FormatNum(record.Honey / minutes)
	)
	if short then
		return text
	end
	const stars = if record.Stars > 0 then `, {record.Stars} stars of {math.floor(record.Star)}` else ""
	return `{text}{stars}. Used {used_text(record.Used)}`
end

--- All of them, one in a line
const function Text(): string
	const lines = {}
	for i, record in List() do
		lines[i] = `{os.date("%d.%m %H:%M", record.At)}  {Line(record)}`
	end
	return if #lines > 0 then table.concat(lines, "\n") else "no boost yet"
end

return { List = List, Add = Add, Line = Line, Text = Text }
