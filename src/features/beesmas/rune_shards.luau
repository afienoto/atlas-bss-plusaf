-- Rune Shards: an item that starts the anomaly of the field one stands in, in the Rose, Sunflower and Bamboo Field.
const Remotes = require("@s/remotes")
const State = require("@s/state")
const Services = require("@s/services")
const GameModule = require("@s/features/beesmas/game_module")
const Anomalies = require("@s/features/beesmas/anomalies")

const NAME, KIND = "Rune Shards", "RuneShards"
--- The game plays an animation before the anomaly starts
const START_SECONDS = 20

const Gui = Services.ReplicatedStorage:FindFirstChild("Gui")
const _, QuestionBox = GameModule(if Gui then Gui:FindFirstChild("QuestionBox") else nil)

const function Amount(): number
	return Remotes.Cache().Eggs[KIND] or 0
end

--- Server time of the last one, or nil
const function LastUse(): number?
	return Remotes.Cache().PlayerActiveTimes[NAME]
end

--- Seconds the game wants between two
const function Cooldown(): number
	const def: any = Remotes.EggTypes[KIND]
	return if type(def) == "table" and type(def.UseCooldown) == "number" then def.UseCooldown else 240
end

--- The game asks whether one should really be used. The player said so already, so this question gets its yes. All
--- others are still for the player.
const function answer_question(): () -> ()
	const ask = if QuestionBox then QuestionBox.Ask else nil
	if type(ask) ~= "function" then
		return function() end
	end
	local answered = false
	pcall(function()
		QuestionBox.Ask = function(text: unknown, ...: unknown): ...unknown
			const lower = string.lower(tostring(text))
			if not answered and (string.find(lower, "rune", 1, true) or string.find(lower, "anomal", 1, true)) then
				answered = true
				return true
			end
			return ask(text, ...)
		end
	end)
	return function()
		pcall(function()
			QuestionBox.Ask = ask
		end)
	end
end

--- Uses one in the field the player stands in. Returns whether the anomaly started.
const function Use(field: string): boolean
	const context = State.Context
	const restore = answer_question()
	Remotes.Event.PlayerActivesCommand({ Name = NAME })
	const started = Services.WaitWhile(function()
		return not context.Cancelled and not Anomalies.LeftIn(field)
	end, START_SECONDS)
	restore()
	if not started or context.Cancelled and not Anomalies.LeftIn(field) then
		return false
	end
	Anomalies.Claim(field)
	return true
end

return {
	Amount = Amount,
	LastUse = LastUse,
	Cooldown = Cooldown,
	Use = Use,
}
