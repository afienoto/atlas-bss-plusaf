-- Keeps the player in the own field between two trips, see errands_core.luau.
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Core = require("@s/plus/errands_core")
const Star = require("@s/plus/stars")
const FormatTime = require("@s/utils/format").FormatTime

const errands = Core.New()
local trip_since: number?

const function stay(): number
	return StateConfig.errands_stay * 60
end

const function say(text: string)
	const console = State.Console
	if console then
		console.Event("Farm", text)
	end
end

const function came_home(now: number)
	const since = trip_since
	trip_since = nil
	const took = if since then `The trip took {FormatTime(now - since)}. ` else ""
	say(`{took}Staying in {StateConfig.field} for {StateConfig.errands_stay} minutes`)
end

--- Whether toys, mobs, planters and so on may be done now. `urgent`: a field booster is ready.
const function Allowed(urgent: boolean): boolean
	const now = os.clock()
	const allowed, began = Core.Look(errands, now, stay(), StateConfig.errands_quests * 60, urgent, Star())
	if began == "Trip" then
		trip_since = now
		say(if urgent then "A field booster is ready, time for a trip" else "Time for a trip: toys, mobs, quests")
	elseif began == "Home" then
		came_home(now)
	end
	return allowed
end

--- The errands are done, the main loop is about to farm
const function Passed()
	Core.Passed(errands, os.clock(), stay())
end

--- The number of the trip that is going on, nil while the own field or a quest is farmed. For things that are done
--- once per trip. 0 when nothing waits for trips.
const function Trip(): number?
	return if stay() <= 0 then 0 elseif errands.Phase == "Trip" then errands.Trips else nil
end

--- Whether quests may farm other fields than the own one. On a trip they only get a turn when the rest waits for a
--- star in the own field, and leaving would waste that.
const function QuestFields(): boolean
	return errands.Phase == "Quests" or stay() <= 0
end

--- Quests have nothing to do in other fields
const function Home()
	const now = os.clock()
	if Core.Home(errands, now, stay()) then
		came_home(now)
	end
end

--- Starts a trip now
const function Go()
	Core.Go(errands, os.clock())
	trip_since = os.clock()
end

--- For the menu
const function Describe(): string
	if stay() <= 0 then
		return "Errands are done as soon as they are ready"
	end
	const left = Core.Left(errands, os.clock(), stay())
	return if left
		then `Next trip in {FormatTime(left)}`
		elseif errands.Phase == "Quests" then "Doing quests in other fields"
		else "On a trip"
end

return {
	Allowed = Allowed,
	Passed = Passed,
	Trip = Trip,
	QuestFields = QuestFields,
	Home = Home,
	Go = Go,
	Describe = Describe,
}
