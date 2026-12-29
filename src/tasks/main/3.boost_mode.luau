-- While a boost runs, nothing else gets a turn: mobs, planters, toys and quests can wait a few minutes.
const Manager = require("@s/core/manager")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Remotes = require("@s/remotes")
const Field = require("@s/movement/field")
const Toys = require("@s/features/toys")
const Core = require("@s/features/boost_core")
const Mode = require("@s/features/boost_mode")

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

Manager.Add("boost_mode", function(context)
	const run = Mode.Current()
	if not run then
		return true
	end

	const console = assert(State.Console)
	if run.Phase == "Booster" and not run.BoosterDone then
		if use_booster(run.Field) then
			run.BoosterDone = true
		end
		return false
	end

	const field = Mode.FieldOf(run)
	if field ~= State.FieldName then
		Field.Set(field, true, true)
	end
	console.Status(true, `{run.Level} boost: {Mode.Describe()}`)
	return "farm"
end)

return nil
