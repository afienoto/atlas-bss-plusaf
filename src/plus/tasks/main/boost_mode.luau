-- While a boost runs, nothing else gets a turn: mobs, planters, toys and quests can wait a few minutes.
const Manager = require("@s/core/manager")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Remotes = require("@s/plus/remotes")
const Field = require("@s/movement/field")
const Toys = require("@s/features/toys")
const Core = require("@s/plus/boost_core")
const Mode = require("@s/plus/boost_mode")
const Mondo = require("@s/plus/mondo")
const is_free = require("@s/plus/free_toy")

--- Free, and worth it right before a boost, in the order of the guides
const HELPFUL = { "Honeyday Candles", "Honey Wreath", "Onett's Lid Art" }

--- Uses the booster that can pick the field. Returns false when it was cancelled on the way.
const function use_booster(field: string): boolean
	const name = Core.BoosterOf(field)
	--the player keeps boosters for the Robo Bear Challenge
	const kept = StateConfig.rbc_enabled and StateConfig.rbc_boosters and StateConfig.rbc_booster_srbc
	if not name or not StateConfig.boost_booster or kept then
		return true
	end

	const toy = workspace.Toys:FindFirstChild(name)
	const platform = if toy then toy:FindFirstChild("Platform") else nil
	if not toy or not platform or not platform:IsA("BasePart") then
		return true
	elseif Toys.GetCooldown(name, toy, Remotes.Cache()) > 0 then
		return true
	end
	return Toys.DoToy(name, { Instance = toy, Position = platform.Position }) or not State.Context.Cancelled
end

--- Mondo Chick when he is there or comes soon, then the toys. Nil when nothing is left to do.
const function fetch(tried: { [string]: boolean? }): (boolean | string)?
	const minutes = StateConfig.boost_ready_mondo
	if minutes > 0 then
		const mondo = Mondo.Here()
		if mondo then
			Mondo.Kill(mondo)
			tried["Mondo Chick"] = true
			return false
		elseif not tried["Mondo Chick"] and Mondo.Coming(minutes * 60) then
			return Mondo.Wait()
		end
	end

	for _, name in if StateConfig.boost_ready_toys then HELPFUL else {} do
		const toy = workspace.Toys:FindFirstChild(name)
		const platform = if toy then toy:FindFirstChild("Platform") else nil
		if
			tried[name] ~= nil
			or not toy
			or not platform
			or not platform:IsA("BasePart")
			or not is_free(name)
			or Toys.GetCooldown(name, toy, Remotes.Cache()) > 0
		then
			continue
		end
		const used = Toys.DoToy(name, { Instance = toy, Position = platform.Position })
		if used or not State.Context.Cancelled then
			tried[name] = used
		end
		return false
	end
	return nil
end

Manager.Add("boost_mode", function(context)
	const run = Mode.Current()
	if not run or run.Level == "Watch" and not StateConfig.boost_watch_stay then
		return true
	end

	const console = assert(State.Console)
	if run.Phase == "Fetch" then
		if not run.Fetched then
			console.Status(true, `{Mode.Title(run.Level)}: {Mode.Describe()}`)
			const result = fetch(run.Tried)
			if result ~= nil then
				return result
			end
			run.Fetched = true
		end
	elseif run.Phase == "Booster" and not run.BoosterDone then
		if use_booster(run.Field) then
			run.BoosterDone = true
		end
		return false
	end

	const field = Mode.FieldOf(run)
	Field.Farm(field)
	console.Status(true, `{Mode.Title(run.Level)}: {Mode.Describe()}`)
	return "farm"
end)

return nil
