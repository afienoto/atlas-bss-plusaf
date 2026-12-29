-- The hive balloon: what is in it, what it gave before and whether to convert it now.
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Remotes = require("@s/remotes")
const Boosts = require("@s/features/boosts")
const Core = require("@s/features/balloon_core")

const Services = require("@s/services")
const HttpService = Services.HttpService
const Player = Services.LocalPlayer

const PATH = `atlas/_balloon_{Player.UserId}.json`
const BLESSING = "Balloon Blessing"
const BLESSING_SECONDS = 3600
const HIVE_RANGE = 30
const STRONG_BOOST = 2
const STARS = { "Scorching Star Aura", "Pop Star Aura", "Gummy Star Aura" }

type Record = {
	Pairs: { Core.Pair },
	Rate: number?,
	--- The last balloon: when it was done, its pollen, the seconds it took and the blessing after it
	At: number?,
	Pollen: number?,
	Seconds: number?,
	Stacks: number?,
}

const record: Record = { Pairs = {} }
do
	const ok, saved = pcall(function(): any
		return if isfile(PATH) then HttpService:JSONDecode(readfile(PATH)) else nil
	end)
	if ok and type(saved) == "table" then
		for _, pair in if type(saved.Pairs) == "table" then saved.Pairs else {} do
			if type(pair) == "table" and tonumber(pair.Pollen) and tonumber(pair.Stacks) then
				Core.Learn(record.Pairs, pair.Pollen, pair.Stacks)
			end
		end
		record.Rate, record.At = tonumber(saved.Rate), tonumber(saved.At)
		record.Pollen, record.Seconds = tonumber(saved.Pollen), tonumber(saved.Seconds)
		record.Stacks = tonumber(saved.Stacks)
	end
end

const function Save()
	pcall(function()
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(PATH, HttpService:JSONEncode(record))
	end)
end

--- Pollen in the balloon at the hive, 0 without one
const function Pollen(): number
	const balloon = Remotes.Cache().HiveBalloon
	return if balloon and type(balloon.Pollen) == "number" then balloon.Pollen else 0
end

--- Stacks and seconds left of the blessing
const function Blessing(): (number, number)
	const start, stacks = Remotes.GetBuffInfo(BLESSING)
	if not start then
		return 0, 0
	end
	return stacks or 1, math.max(BLESSING_SECONDS - (workspace:GetServerTimeNow() - start), 0)
end

const function busy(): boolean
	if State.Boosting then
		return true
	end
	for _, star in STARS do
		if Remotes.GetBuffInfo(star) then
			return true
		end
	end
	const field = State.FieldName
	const boost = if field then Boosts.Running()[field] else nil
	return boost ~= nil and boost.Stacks >= STRONG_BOOST
end

const function Look(): Core.Look
	const stacks, left = Blessing()
	return {
		Pollen = Pollen(),
		Stacks = stacks,
		Left = left,
		Since = if record.At then math.max(workspace:GetServerTimeNow() - record.At, 0) else nil,
		Rate = record.Rate,
		Busy = busy(),
		AtHive = (Player.SpawnPos.Value.Position - State.Root.Position).Magnitude <= HIVE_RANGE,
		Pairs = record.Pairs,
	}
end

--- Whether to convert the balloon now, and why or when
const function Decide(look: Core.Look?): (boolean, string)
	return Core.Decide(look or Look(), {
		When = StateConfig.convert_balloon_when,
		Timer = StateConfig.convert_balloon_at * 60,
		Every = StateConfig.convert_balloon_every * 60,
		Size = Core.ParseAmount(tostring(StateConfig.convert_balloon_size)) or 1e12,
		Least = Core.ParseAmount(tostring(StateConfig.convert_balloon_least)) or 0,
		Hold = StateConfig.convert_balloon_hold,
	})
end

local wanted, looked_at = false, -math.huge

--- The same as `Decide`, but asked many times a second while farming, so it only looks once a second
const function Wanted(): boolean
	const now = os.clock()
	if now - looked_at >= 1 then
		looked_at = now
		wanted = (Decide())
	end
	return wanted
end

--- A balloon is empty. `before` is the blessing from before it: with the same stacks it only started the hour again,
--- and says nothing about what this much pollen gives.
const function Finished(pollen: number, seconds: number, before: number): number
	const stacks = Blessing()
	record.At = workspace:GetServerTimeNow()
	record.Pollen, record.Seconds, record.Stacks = pollen, seconds, stacks
	if seconds >= 3 then
		const rate = pollen / seconds
		record.Rate = if record.Rate then record.Rate * 0.5 + rate * 0.5 else rate
	end
	if stacks > before then
		Core.Learn(record.Pairs, pollen, stacks)
	end
	Save()
	return stacks
end

return {
	Record = record,
	Pollen = Pollen,
	Blessing = Blessing,
	Look = Look,
	Decide = Decide,
	Wanted = Wanted,
	Finished = Finished,
}
