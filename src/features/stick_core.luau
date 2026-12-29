--!strict
-- Decisions for the Stick Bug Challenge, with no Roblox access. For ten minutes Stick Bug hops from field to field.
-- At 0 health he only gets a level and a new health bar, so the score depends on staying near him.

export type StickTotem = { Field: string, Distance: number, Key: any }

--- Seconds between two free entries
const FREE_ENTRY = 129600
--- The attack radius from the monster data of the game, and a bit to react
const BOSS_RADIUS = 15 + 6
const NYMPH_RADIUS = 4.5 + 3
const WALK_SPEED = 35
const BREAK_SECONDS = 10

--- "Lvl 3 at Sunflower Field" from the window of the challenge
const function ParseTarget(text: string): (number?, string?)
	const level, field = string.match(text, "^Lvl (%d+) at (.+)$")
	return if level then tonumber(level) else nil, field
end

--- Seconds from "9:32" or "1:02:03"
const function ParseClock(text: string): number?
	local seconds: number? = nil
	for part in string.gmatch(text, "%d+") do
		seconds = (seconds or 0) * 60 + (tonumber(part) :: number)
	end
	return seconds
end

const function ParseScore(text: string): number?
	return tonumber((string.gsub(text, "[^%d]", "")))
end

--- Studs to keep from a monster of the challenge, nil for others
const function Radius(name: string): number?
	if string.find(name, "Stick Bug", 1, true) then
		return BOSS_RADIUS
	elseif string.find(name, "Nymph", 1, true) then
		return NYMPH_RADIUS
	end
	return nil
end

--- A totem takes a quarter of the damage. Going there costs the other three quarters for the way there and back and
--- the time to break it, so it pays when at least four times that is left.
const function TotemPays(distance: number, left: number): boolean
	return left >= 4 * (2 * distance / WALK_SPEED + BREAK_SECONDS)
end

--- The field to be in, and the totem to break there. `boss` is where he was seen, `target` what the game says.
const function Goal(
	boss: string?,
	target: string?,
	totems: { StickTotem },
	left: number,
	break_totems: boolean,
	allowed: (field: string) -> boolean
): (string?, StickTotem?)
	if break_totems then
		local best: StickTotem?
		for _, totem in totems do
			if
				TotemPays(totem.Distance, left)
				and allowed(totem.Field)
				and (not best or totem.Distance < best.Distance)
			then
				best = totem
			end
		end
		if best then
			return best.Field, best
		end
	end
	if boss and allowed(boss) then
		return boss, nil
	end
	return if target and allowed(target) then target else nil, nil
end

--- What to press when he talks. Nil presses what is always pressed: Cancel, or the last choice.
--- Tickets are never paid.
const function Choice(options: { string }): number?
	for i, text in options do
		if
			string.find(text, "Use free entry to start the challenge", 1, true)
			--"(12:34:56)" behind it: not ready yet
			and not string.find(text, "(", 1, true)
		then
			return i
		end
	end
	for i, text in options do
		if string.find(text, "Talk to Stick Bug", 1, true) then
			return i
		end
	end
	return nil
end

export type StickStep = { X: number, Y: number, Z: number, Half: number }

--- The way up over things to stand on, each one a jump from the last. The last one is where `goal` can be reached
--- from. Nil when a step is too high or too far. `Half` is half the size of a step.
const function Climb(
	steps: { StickStep },
	start: StickStep,
	goal: StickStep,
	height: number,
	reach: number
): { number }?
	const function can(from: StickStep, to: StickStep): boolean
		const gap = math.sqrt((to.X - from.X) ^ 2 + (to.Z - from.Z) ^ 2) - from.Half - to.Half
		return to.Y - from.Y <= height and gap <= reach
	end

	const before: { [number]: number } = {}
	const queue: { number } = {}
	const seen: { [number]: boolean } = {}
	if can(start, goal) then
		return {}
	end
	for i, step in steps do
		if can(start, step) then
			seen[i] = true
			table.insert(queue, i)
		end
	end
	local head = 1
	while queue[head] do
		const at = queue[head]
		head += 1
		if can(steps[at], goal) then
			const way = { at }
			local i: number? = before[at]
			while i do
				table.insert(way, 1, i)
				i = before[i]
			end
			return way
		end
		for i, step in steps do
			if not seen[i] and can(steps[at], step) then
				seen[i] = true
				before[i] = at
				table.insert(queue, i)
			end
		end
	end
	return nil
end

--- How high and how far one jump goes, with some room for error
const function Jump(jump_speed: number, gravity: number, walk_speed: number): (number, number)
	const height = jump_speed * jump_speed / (2 * gravity)
	return height * 0.9, walk_speed * (2 * jump_speed / gravity) * 0.7
end

return {
	FreeEntry = FREE_ENTRY,
	ParseTarget = ParseTarget,
	ParseClock = ParseClock,
	ParseScore = ParseScore,
	Radius = Radius,
	TotemPays = TotemPays,
	Goal = Goal,
	Choice = Choice,
	Climb = Climb,
	Jump = Jump,
}
