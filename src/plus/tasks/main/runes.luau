const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Runes = require("@s/plus/beesmas/runes")
const Core = require("@s/plus/beesmas/runes_core")
const Anomalies = require("@s/plus/beesmas/anomalies")
const Wants = require("@s/plus/quest_wants").Now
const Reach = require("@s/plus/reach")
const WaitWhile = require("@s/services").WaitWhile
const GetPath = require("@s/movement/pathfinding").GetPath
const FarmParticle = require("@s/movement").FarmParticle
const Player = require("@s/services").LocalPlayer

const CHECK_INTERVAL = 5
const RETRY_COOLDOWN = 300
--- The light flies from the hive to the Rune and into the field first
const START_SECONDS = 20

local next_check = 0
--- Runes that could not be reached or pressed
const retry_at: { [number]: number? } = {}

const function action_for(rune: Types.Rune, combos: number): string?
	const field = rune.Field
	if not field or StateConfig.rune_fields_bl[field] or os.clock() < (retry_at[rune.ID] or 0) then
		return nil
	end
	return Core.Action(rune.Status, rune.ChangeLeft, StateConfig.rune_change, combos)
end

--- A Rune that starts an anomaly goes before one that only gets another shape
const function get_ready(): (Types.Rune?, string?)
	const combos = if StateConfig.rune_change then Runes.RunningCombos() else 0
	local change: Types.Rune?
	for _, rune in Runes.List() do
		const action = action_for(rune, combos)
		if action == "Press" then
			return rune, action
		elseif action then
			change = change or rune
		end
	end
	return change, if change then "Change" else nil
end

const function find(id: number): Types.Rune?
	for _, rune in Runes.List() do
		if rune.ID == id then
			return rune
		end
	end
	return nil
end

--- To the first spot in front of the Rune that has a way to it
const function walk_to(rune: Types.Rune): boolean
	if Runes.InReach(rune, State.Root.Position) then
		return true
	end
	const from = Player.SpawnPos.Value.Position
	for _, spot in Runes.StandAt(rune) do
		if GetPath(from, spot, StateConfig.cannon, StateConfig.jump_shortcuts) then
			--a walk may end a few studs before its end
			return Reach(spot, "Rune")
				and (Runes.InReach(rune, State.Root.Position) or FarmParticle(spot, 3))
				and Runes.InReach(rune, State.Root.Position)
		end
	end
	return false
end

Manager.Add("runes", function(context)
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_INTERVAL

	const rune, action = get_ready()
	if not rune then
		return true
	end

	const console = assert(State.Console)
	const field = rune.Field or "a field"
	console.Status(
		true,
		if action == "Press" then `Activating the Rune in {field}` else `Changing the shape of the Rune in {field}`
	)

	if not walk_to(rune) then
		if not context.Cancelled then
			console.Warn("Could not reach the Rune in", field)
			retry_at[rune.ID] = os.clock() + RETRY_COOLDOWN
		end
		return false
	end

	--someone else may have used it on the way here
	const now = find(rune.ID)
	if not now or action_for(now, Runes.RunningCombos()) ~= action then
		return false
	end
	Runes.Press(now)

	const done = WaitWhile(function()
		const after = find(rune.ID)
		return not context.Cancelled
			and after ~= nil
			and (if action == "Press" then after.Status == "Ready" else after.Shape == rune.Shape)
	end, 5)
	if context.Cancelled then
		return false
	elseif not done then
		console.Warn("The Rune in", field, "did not react")
		retry_at[rune.ID] = os.clock() + RETRY_COOLDOWN
		return false
	end

	if action == "Change" then
		const after = find(rune.ID)
		console.Log(
			`The Rune in {field} has another shape{if after and after.Status == "Ready"
				then ", and you have a combo for it"
				else ""}`
		)
		--when it fits, it is activated in the next pass
		next_check = 0
		return false
	end

	console.Log(`Activated the Rune in {field}`)
	if
		StateConfig.anomaly_farm
		and rune.Field
		and (not StateConfig.anomaly_fields_bl[rune.Field] or Wants.Anomalies[rune.Field])
	then
		--walking away now would only mean coming back
		WaitWhile(function()
			return not context.Cancelled and not Anomalies.LeftIn(field)
		end, START_SECONDS)
	end
	return false
end, { "Passive", "Stay" })

const function refresh()
	next_check = 0
	table.clear(retry_at)
	Manager.Cancel("runes", Runes.Available and StateConfig.rune_auto, State.Task1, "Cancelled", true)
end

Config.OnChange("rune_auto", refresh)
Config.OnChange("rune_change", refresh)
Config.OnChange("rune_fields_bl", refresh)
refresh()

return nil
