--!strict
-- Reads what was measured while farming and says what costs the most, with no Roblox access. Every advice is
-- about an option or a bee the player can change. It never changes anything itself.

const ReportTime = require("@s/utils/report_time")
const Journal = require("@s/utils/report_journal")
const Still = require("@s/plus/still_core")
const Watch = require("@s/plus/target_watch_core")

export type FarmMeasure = {
	Farm: number,
	Convert: number,
	Way: number,
	--- Seconds of every task that is not farming, by its name
	Errands: { [string]: number },
	--- Bags that were converted at the hive
	Trips: number,
	--- Seconds in the field with a bag that takes no more
	Full: number,
	Frames: number,
	--- Seconds in the field the player chose
	Own: number,
	PrecisionSum: number,
	Targets: number,
	Hit: number,
	--- Three targets of one bee, and the ones where all three were hit
	Groups: number,
	Complete: number,
	--- Falling stars, and the ones the player stood under
	Fallen: number,
	Caught: number,
	--- The same for coconuts
	Nuts: number,
	NutsCaught: number,
	--- Seconds in the field without a step, by what was done
	Stood: { [string]: number },
	SpeedSum: number,
	--- Studs that were really walked in the field, and tokens that were picked up there
	Walked: number,
	Tokens: number,
	--- Targets that were missed, by the reason
	Missed: { [string]: number },
	--- Seconds in a star, and the flames near the player in them
	StarSeconds: number,
	StarFlames: number,
	--- Seconds from standing on a target to the answer of the server, and how long targets stay
	Answer: number?,
	Stay: number?,
	Stars: number,
	StarSum: number,
	--- Seconds with Flame Heat
	Heat: number,
	Deaths: number,
	--- Attacks the player got out of the way of, and the ones that hit in these fights
	Dodged: number,
	Hurt: number,
	Honey: number,
}

export type FarmSetup = {
	Color: string,
	Field: string,
	Precise: boolean,
	PreciseBees: number,
	Flames: boolean,
	XFlame: boolean,
	Scorching: boolean,
	RedBoostFirst: boolean,
	Cannon: boolean,
	--- The Red Cannon lands in this field
	CannonField: boolean,
	Micro: boolean,
	Micros: number,
	AvoidMobs: boolean,
	AfterBoost: boolean,
	--- Whether errands wait for a while of farming
	Stay: boolean,
}

export type FarmAdvice = { Text: string, Share: number }

const LEAST_SECONDS = 300
const SLOW_FPS = 20
const BUSY_SHARE, FULL_SHARE, ERRAND_SHARE = 0.2, 0.08, 0.25
const LEAST_TARGETS = 15
const GOOD_PRECISION, GOOD_GROUPS = 8, 0.35
const RED_LEAST, RED_MOST = 9, 12
const LEAST_HEAT = 0.4
--- A star lasts 45 seconds and needs 60 to come back, so about 5 fit in ten minutes
const FEW_STARS = 2
const WEAK_STAR = 120

const NAMES: { [string]: string } = {
	toys = "toys and boosters",
	planters = "planters",
	mobs = "mobs",
	bosses = "bosses",
	vicious = "Vicious Bee",
	windy = "Windy Bee",
	mondo = "Mondo Chick",
	claim_quests = "claiming quests",
	quest_items = "quest items",
	sprouts = "sprouts",
	puffshrooms = "puffshrooms",
	ant_challenge = "the Ant Challenge",
	snowbear = "the Snowbear",
	roboparty = "Robo Party",
	gummy = "Gummy Bee",
	dapper_shop = "Dapper Bear",
	planter_field = "planters",
	runes = "Runes",
	anomaly = "anomalies",
	rbc = "the Robo Bear Challenge",
}

--- With quests in other fields it is about half
const LEAST_OWN = 0.4

const function New(): FarmMeasure
	return {
		Farm = 0,
		Convert = 0,
		Way = 0,
		Errands = {},
		Trips = 0,
		Full = 0,
		Frames = 0,
		Own = 0,
		PrecisionSum = 0,
		Targets = 0,
		Hit = 0,
		Groups = 0,
		Complete = 0,
		Fallen = 0,
		Caught = 0,
		Nuts = 0,
		NutsCaught = 0,
		Stood = {},
		SpeedSum = 0,
		Walked = 0,
		Tokens = 0,
		Missed = {},
		StarSeconds = 0,
		StarFlames = 0,
		Stars = 0,
		StarSum = 0,
		Heat = 0,
		Deaths = 0,
		Dodged = 0,
		Hurt = 0,
		Honey = 0,
	}
end

const function errand_seconds(m: FarmMeasure): number
	local sum = 0
	for _, seconds in m.Errands do
		sum += seconds
	end
	return sum
end

const function Total(m: FarmMeasure): number
	return m.Farm + m.Convert + m.Way + errand_seconds(m)
end

const function percent(value: number): string
	return `{math.floor(value * 100 + 0.5)}%`
end

--- What costs the most, the worst first. Nil until enough was measured.
const function Advice(m: FarmMeasure, setup: FarmSetup): { FarmAdvice }?
	const total = Total(m)
	if total < LEAST_SECONDS then
		return nil
	end
	const advice: { FarmAdvice } = {}
	const function add(share: number, text: string)
		table.insert(advice, { Share = share, Text = text })
	end
	const farm = math.max(m.Farm, 1)

	const fps = m.Frames / total
	if m.Frames > 0 and fps < SLOW_FPS then
		add(
			0.3 * (1 - fps / SLOW_FPS) + 0.1,
			`Your device runs at {math.floor(fps + 0.5)} FPS, targets are missed because of that. Lower the graphics of Roblox, or choose something under Settings > Anti Lag yourself`
		)
	end

	const trips = math.max(m.Trips, 1)
	const busy = (m.Convert + m.Way) / total
	if busy >= BUSY_SHARE and m.Trips > 0 then
		const each = math.floor((m.Convert + m.Way) / trips + 0.5)
		local text = `{percent(busy)} of the time goes to converting, {each} seconds for every bag`
		if not setup.Micro and setup.Micros > 0 then
			text ..= `. You have {setup.Micros} Micro-Converters: turn on Instant Convert with Micro Converter`
		elseif not setup.Cannon and setup.CannonField then
			text ..= `. Use Red Cannon makes the way to {setup.Field} shorter`
		else
			text ..= ". A bigger bag or Micro-Converters help"
		end
		add(busy, text)
	end

	const full = m.Full / farm
	if full >= FULL_SHARE then
		add(
			full,
			`The bag was full for {percent(full)} of the farming`
				.. (
					if not setup.Micro
						then ". It waits for the end of a star or boost. Instant Convert with Micro Converter empties it at once"
						elseif
							setup.AfterBoost
						then ". Convert After Field Boost makes it wait, turn it off if you rarely boost"
						else ". Convert Honey At can be lower"
				)
		)
	end

	if setup.Precise and m.Targets >= LEAST_TARGETS then
		const average = m.PrecisionSum / farm
		--only three targets of one bee together give a stack
		const complete = if m.Groups > 0 then m.Complete / m.Groups else m.Hit / m.Targets
		if average < GOOD_PRECISION then
			local text = string.format("Precision was x%.1f on average", average)
			if complete < GOOD_GROUPS then
				text ..= `, all three targets were hit for {percent(complete)} of the bees. More speed (Haste, Oil) or a faster connection helps`
			elseif setup.PreciseBees < RED_LEAST then
				text ..= `. You have {setup.PreciseBees} Precise Bees, red hives use {RED_LEAST} to {RED_MOST}`
			else
				text ..= ", although the targets were hit. It grows while you stay in the field"
			end
			add(0.2 * (1 - average / 10), text)
		end
	elseif not setup.Precise and setup.PreciseBees >= 2 then
		add(0.2, `Farm Precise is off, but you have {setup.PreciseBees} Precise Bees`)
	end

	if setup.Color == "Red" then
		const heat = m.Heat / farm
		if heat < LEAST_HEAT and not setup.Flames then
			add(0.2 * (1 - heat), `Flame Heat was on for {percent(heat)} of the farming. Farm Fires is off`)
		end
		if setup.Scorching then
			const per_ten = m.Stars / total * 600
			if per_ten < FEW_STARS then
				add(
					0.15 * (1 - per_ten / 5),
					`{m.Stars} Scorching Stars in {math.floor(total / 60)} minutes. 30 Boost tokens start one`
						.. (
							if setup.RedBoostFirst
								then ", so more bees with Red Boost help"
								else ": put Red Boost in Priority Tokens"
						)
				)
			elseif m.Stars > 0 and m.StarSum / m.Stars < WEAK_STAR and not (setup.Flames and setup.XFlame) then
				add(
					0.12,
					`Scorching Stars ended at {math.floor(m.StarSum / m.Stars)} of 250. They grow near flames: turn on Farm Fires and Auto Line Up X-Flame`
				)
			end
		end
	end

	const errands, own = errand_seconds(m), m.Own / total
	if own < LEAST_OWN then
		add(
			1 - own,
			`Only {percent(own)} of the time was spent in {setup.Field}, where a hive earns most. Quests and errands take the rest: `
				.. (
					if setup.Stay
						then "Farming > Stay In The Field can be longer, or turn off quests for other fields"
						else "Farming > Stay In The Field is off, 15 minutes there keep you in the field"
				)
		)
	elseif errands / total >= ERRAND_SHARE then
		const list: { { Name: string, Seconds: number } } = {}
		for name, seconds in m.Errands do
			table.insert(list, { Name = NAMES[name] or name, Seconds = seconds })
		end
		table.sort(list, function(a: { Name: string, Seconds: number }, b: { Name: string, Seconds: number }): boolean
			return if a.Seconds ~= b.Seconds then a.Seconds > b.Seconds else a.Name < b.Name
		end)
		const parts = {}
		for i = 1, math.min(#list, 2) do
			parts[i] = `{list[i].Name} {percent(list[i].Seconds / total)}`
		end
		add(errands / total, `{percent(errands / total)} of the time went to other things: {table.concat(parts, ", ")}`)
	end

	if m.Deaths >= 2 then
		add(
			math.min(m.Deaths * 20 / total, 0.5),
			`Died {m.Deaths} times` .. (if setup.AvoidMobs then "" else ". Auto Avoid Mobs is off")
		)
	end

	table.sort(advice, function(a: FarmAdvice, b: FarmAdvice): boolean
		return if a.Share ~= b.Share then a.Share > b.Share else a.Text < b.Text
	end)
	return advice
end

--- Short lines with every number
const function Numbers(m: FarmMeasure, format: (number) -> string): { string }
	const breakdown, measured = ReportTime.Detail(m.Farm, m.Convert, m.Way, errand_seconds(m), m.Own)
	if measured == 0 then
		return {
			"time unavailable, hourly rate unavailable",
			breakdown,
			"FPS and bag data unavailable",
			"Target data unavailable",
			"Star data unavailable",
		}
	end
	const total = math.max(measured, 1)
	const farm = math.max(m.Farm, 1)
	const lines = {
		if measured >= 1
			then `{ReportTime.Duration(measured)}, {format(m.Honey / total * 3600)} honey per hour`
			else `{ReportTime.Duration(measured)}, hourly rate unavailable`,
		breakdown,
		`{math.floor(m.Frames / total + 0.5)} FPS, {m.Trips} bags at the hive, bag full {percent(m.Full / farm)}`,
		string.format("Precision x%.1f, %s", m.PrecisionSum / farm, Journal.HitText(m.Hit, m.Targets)),
		`{m.Stars} stars, {if m.Stars > 0 then math.floor(m.StarSum / m.Stars) else 0} of 250 on average, Flame Heat {percent(
			m.Heat / farm
		)}`,
	}
	local walk = string.format("Walk speed %.0f", m.SpeedSum / farm)
	if m.Groups > 0 then
		walk ..= `, {m.Complete} of {m.Groups} target groups complete`
	end
	if m.Fallen > 0 then
		walk ..= `, {m.Caught} of {m.Fallen} falling stars caught`
	end
	if m.Nuts > 0 then
		walk ..= `, {m.NutsCaught} of {m.Nuts} coconuts caught`
	end
	walk ..= string.format(", really moved at %.0f", m.Walked / farm)
	if m.Answer and m.Stay then
		walk ..= string.format(", targets stay %.1f s, the server answers after %.2f s", m.Stay, m.Answer)
	end
	table.insert(lines, walk)
	const missed = Watch.Text(m.Missed, Still.Name)
	if missed then
		table.insert(lines, missed)
	end
	local picked = string.format("%.0f tokens a minute", m.Tokens / farm * 60)
	if m.StarSeconds > 0 then
		picked ..= string.format(", %.1f flames around you in stars", m.StarFlames / m.StarSeconds)
	end
	table.insert(lines, picked)
	const stood: { { What: string, Seconds: number } } = {}
	local stood_sum = 0
	for what, seconds in m.Stood do
		table.insert(stood, { What = what, Seconds = seconds })
		stood_sum += seconds
	end
	if #stood > 0 then
		table.sort(stood, function(a: { What: string, Seconds: number }, b: { What: string, Seconds: number }): boolean
			return if a.Seconds ~= b.Seconds then a.Seconds > b.Seconds else a.What < b.What
		end)
		const parts = {}
		for i = 1, math.min(#stood, 3) do
			parts[i] = string.format("%s %.0f s", Still.Name(stood[i].What), stood[i].Seconds)
		end
		table.insert(
			lines,
			string.format(
				"Stood still for %.1f%% of the farming: %s",
				stood_sum / farm * 100,
				table.concat(parts, ", ")
			)
		)
	end
	if m.Dodged + m.Hurt > 0 then
		table.insert(lines, `Got out of the way of {m.Dodged} attacks, hit {m.Hurt} times in these fights`)
	end
	if m.Deaths > 0 then
		table.insert(lines, `{m.Deaths} deaths`)
	end
	return lines
end

return { New = New, Total = Total, Advice = Advice, Numbers = Numbers, LeastSeconds = LEAST_SECONDS }
