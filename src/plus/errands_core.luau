--!strict
-- When to leave the own field: a while of farming, then everything that is ready in one trip. No Roblox access.
-- Going for every dispenser, mob and quest as soon as it is ready means never staying anywhere.

--- `Trip`: toys, mobs, planters and so on. `Quests`: farming the fields quests ask for. `Home`: the own field.
export type ErrandPhase = "Trip" | "Quests" | "Home"
export type ErrandState = { Phase: ErrandPhase, Since: number, Trips: number }

--- A trip that never ends, because something fails again and again, is over after this
const LONGEST_TRIP = 600
--- A field booster is worth a trip of its own, but not right after the last one
const LEAST_HOME = 120
--- After the start nothing is planted and most toys are ready, so the first trip comes early
const FIRST_HOME = 180
--- A star is worth waiting for, it takes 45 seconds
const LONGEST_HOLD = 120

--- Begins in the own field: somebody who presses Start wants to see farming
const function New(): ErrandState
	return { Phase = "Home", Since = 0, Trips = 0 }
end

const function change(state: ErrandState, phase: ErrandPhase, now: number)
	state.Phase = phase
	state.Since = now
	if phase == "Trip" then
		state.Trips += 1
	end
end

--- Everything may be done at once, like when the player just turned something on
const function Go(state: ErrandState, now: number)
	change(state, "Trip", now)
end

--- Once per pass, before the errands. `stay` and `quests` are seconds, a `stay` of 0 never waits. Returns whether
--- errands may be done now, and the phase that just began. `hold`: a star shines, so a trip starts a bit later.
const function Look(
	state: ErrandState,
	now: number,
	stay: number,
	quests: number,
	urgent: boolean,
	hold: boolean
): (boolean, ErrandPhase?)
	if state.Since == 0 then
		state.Since = now
	end
	if stay <= 0 then
		state.Phase = "Trip"
		return true, nil
	end

	const passed = now - state.Since
	if state.Phase == "Trip" then
		if passed >= LONGEST_TRIP then
			--quests come last, and still get their time
			change(state, "Quests", now)
			return false, nil
		end
		return true, nil
	elseif state.Phase == "Quests" then
		if passed >= quests then
			change(state, "Home", now)
			return false, "Home"
		end
		return false, nil
	end

	const longest = if state.Trips == 0 then math.min(FIRST_HOME, stay) else stay
	const due = if urgent then math.min(LEAST_HOME, stay) else longest
	if passed >= due + (if hold then LONGEST_HOLD else 0) then
		change(state, "Trip", now)
		return true, "Trip"
	end
	return false, nil
end

--- Every errand was asked and none had anything left to do
const function Passed(state: ErrandState, now: number, stay: number): boolean
	if stay <= 0 or state.Phase ~= "Trip" then
		return false
	end
	change(state, "Quests", now)
	return true
end

--- No quest needs another field, or none that is open. Returns whether that ended the trip.
const function Home(state: ErrandState, now: number, stay: number): boolean
	if stay <= 0 or state.Phase ~= "Quests" then
		return false
	end
	change(state, "Home", now)
	return true
end

--- Seconds until the next trip, nil during one
const function Left(state: ErrandState, now: number, stay: number): number?
	const longest = if state.Trips == 0 then math.min(FIRST_HOME, stay) else stay
	return if state.Phase == "Home" and stay > 0 then math.max(longest - (now - state.Since), 0) else nil
end

return { New = New, Go = Go, Look = Look, Passed = Passed, Home = Home, Left = Left }
