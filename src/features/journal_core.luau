--!strict
-- What the console keeps and what it says about the farming, with no Roblox access.

export type Kind = "Farm" | "Boost" | "Fight" | "Info" | "Warn" | "Error"
export type Entry = { Kind: Kind, Time: string, Text: string, Count: number }
export type Filter = "All" | "Farm" | "Boost" | "Fights" | "Errors"

const KEPT = 200

--- Tasks whose messages are about fights or boosts, by a part of their name
const FIGHTS =
	{ "mob", "boss", "mondo", "vicious", "windy", "ants", "snail", "snowbear", "roboparty", "gummy", "stick_bug" }
const BOOSTS = { "boost", "dice", "machines" }

const function names(list: { string }, task: string): boolean
	for _, part in list do
		if string.find(task, part, 1, true) then
			return true
		end
	end
	return false
end

--- The kind of a normal message, from the task that wrote it
const function KindOf(task: string?): Kind
	if not task then
		return "Info"
	elseif names(FIGHTS, task) then
		return "Fight"
	elseif names(BOOSTS, task) then
		return "Boost"
	end
	return "Info"
end

--- Adds a line, or counts it when it is the same as the last one. Returns the entry and whether it is new.
const function Add(entries: { Entry }, kind: Kind, time: string, text: string): (Entry, boolean)
	const last = entries[#entries]
	if last and last.Kind == kind and last.Text == text then
		last.Count += 1
		last.Time = time
		return last, false
	end
	const entry: Entry = { Kind = kind, Time = time, Text = text, Count = 1 }
	table.insert(entries, entry)
	while #entries > KEPT do
		table.remove(entries, 1)
	end
	return entry, true
end

const function Shown(entry: Entry, filter: Filter): boolean
	return filter == "All"
		or filter == "Farm" and (entry.Kind == "Farm" or entry.Kind == "Info")
		or filter == "Boost" and entry.Kind == "Boost"
		or filter == "Fights" and entry.Kind == "Fight"
		or filter == "Errors" and (entry.Kind == "Warn" or entry.Kind == "Error")
end

const function Line(entry: Entry): string
	return if entry.Count > 1 then `{entry.Time}  {entry.Text}  x{entry.Count}` else `{entry.Time}  {entry.Text}`
end

--- Tells when a value crosses a limit, and only then. Used for stars and stacks.
const function Watch(): (value: number?, limit: number) -> ("up" | "down")?
	local above = false
	return function(value, limit)
		const now = value ~= nil and value >= limit
		if now == above then
			return nil
		end
		above = now
		return if now then "up" else "down"
	end
end

export type Shares = { Farm: number, Convert: number, Way: number }

--- How the time was spent, in words
const function ShareText(seconds: Shares): string
	const total = seconds.Farm + seconds.Convert + seconds.Way
	if total <= 0 then
		return "no time measured"
	end
	const function part(value: number): string
		return `{math.floor(value / total * 100 + 0.5)}%`
	end
	return `{part(seconds.Farm)} in the field, {part(seconds.Convert)} converting, {part(seconds.Way)} travel and other activities`
end

--- How well the Precise targets went, nil without any
const function PrecisionText(targets: { [any]: boolean }, average: number): string?
	local seen, hit = 0, 0
	for _, touched in targets do
		seen += 1
		hit += if touched then 1 else 0
	end
	if seen == 0 then
		return nil
	end
	return string.format("Precision x%.1f on average, %d of %d targets hit", average, hit, seen)
end

export type TargetSeen = { Group: number, Away: number, Speed: number, Hit: boolean }

--- Why Precision is low: how many times all targets of a bee were stepped on, how far away they appeared and how fast
--- the player walked. nil without any.
const function GroupText(seen: { [any]: TargetSeen }): string?
	const groups: { [number]: { Count: number, Hit: number } } = {}
	local count, away, speed = 0, 0, 0
	for _, target in seen do
		const group = groups[target.Group] or { Count = 0, Hit = 0 }
		groups[target.Group] = group
		group.Count += 1
		group.Hit += if target.Hit then 1 else 0
		count += 1
		away += target.Away
		speed += target.Speed
	end
	if count == 0 then
		return nil
	end
	local total, complete = 0, 0
	for _, group in groups do
		total += 1
		complete += if group.Hit >= 3 then 1 else 0
	end
	return string.format(
		"Precise: groups with at least 3 hits %d of %d, %.0f studs away on average, walking speed %.0f",
		complete,
		total,
		away / count,
		speed / count
	)
end

return {
	GroupText = GroupText,
	PrecisionText = PrecisionText,
	Add = Add,
	KindOf = KindOf,
	Shown = Shown,
	Line = Line,
	Watch = Watch,
	ShareText = ShareText,
}
