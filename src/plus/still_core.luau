--!strict
-- Notices when the character stands in one place in the field although it should farm, with no Roblox access.

export type Still = {
	X: number,
	Z: number,
	Since: number,
	--- Seconds of this stand by what was done
	Tasks: { [string]: number },
	Last: number,
}
export type Stood = { Seconds: number, What: string }

--- Less than this is a step or a turn
const LEAST_SECONDS = 2
const SAME_PLACE = 1.5

const NAMES: { [string]: string } = {
	combo = "a Combo Coconut",
	coconuts = "coconuts",
	showers = "falling stars",
	precise = "Precise targets",
	precise_maintain = "Precise targets",
	markstand = "a Precise Mark",
	xflame = "flames",
	flames = "flames",
	lobs = "lobs",
	token = "tokens",
	prio_token = "priority tokens",
	token_link = "Token Link",
	sprinklers = "sprinklers",
	flower = "flowers",
	convert = "converting",
	clouds = "a cloud",
	duped_tokens = "duped tokens",
	duped_bear = "a Bear Morph",
	duped_smiley = "a Smiley",
	avoid_mobs = "mobs around it",
	move_to_field = "the way into the field",
}

const function New(): Still
	return { X = math.huge, Z = 0, Since = 0, Tasks = {}, Last = 0 }
end

--- Called a few times a second. `what` is the task that farms, nil while nothing is farmed. Returns a stand that is
--- over now, when it was long.
const function Look(still: Still, now: number, x: number, z: number, what: string?): Stood?
	const dx, dz = x - still.X, z - still.Z
	if what and dx * dx + dz * dz <= SAME_PLACE * SAME_PLACE then
		still.Tasks[what] = (still.Tasks[what] or 0) + now - still.Last
		still.Last = now
		return nil
	end

	const seconds = still.Last - still.Since
	local most, longest = nil :: string?, 0
	for name, spent in still.Tasks do
		if spent > longest or spent == longest and most and name < most then
			most, longest = name, spent
		end
	end
	still.X, still.Z, still.Since, still.Last = if what then x else math.huge, z, now, now
	table.clear(still.Tasks)
	return if most and seconds >= LEAST_SECONDS then { Seconds = seconds, What = most } else nil
end

const function Name(what: string): string
	return NAMES[what] or what
end

return { New = New, Look = Look, Name = Name, LeastSeconds = LEAST_SECONDS }
