--!strict
-- Which field moves the most quests forward, with no Roblox access.

export type QuestWork = {
	--- Position in the list the caller passed
	Index: number,
	--- Field the quest would be done in on its own
	Field: string,
	--- Set when any field of this color counts
	Color: string?,
	--- Collector the pollen has to be gathered with
	Tool: string?,
	Score: number,
	Amount: number,
	Current: boolean,
}

export type QuestSpot = {
	Field: string,
	Tool: string?,
	--- Quest that decides how to farm
	Leader: number,
	--- Every quest that moves forward there, the leader included
	Matched: { number },
}

type RankedSpot = { Spot: QuestSpot, Value: number, Amount: number }

--- Changing field costs a walk, so what is being done now needs to be clearly beaten.
const STAY = 3

const function counts(work: QuestWork, field: string, tool: string?, color_of: (string) -> string?): boolean
	if work.Tool and work.Tool ~= tool then
		return false
	end
	return work.Field == field or work.Color ~= nil and work.Color == color_of(field)
end

const function leads(a: QuestWork, b: QuestWork?): boolean
	if not b then
		return true
	elseif a.Current ~= b.Current then
		return a.Current
	elseif a.Score ~= b.Score then
		return a.Score > b.Score
	end
	return a.Amount < b.Amount
end

--- Best place first. Quests that share a field are done together instead of one after another.
const function Rank(works: { QuestWork }, color_of: (string) -> string?): { QuestSpot }
	const spots: { RankedSpot } = {}
	const seen: { [string]: boolean? } = {}

	for _, origin in works do
		const key = `{origin.Field}|{origin.Tool or ""}`
		if seen[key] then
			continue
		end
		seen[key] = true

		local leader: QuestWork?
		local value = 0
		const matched = {}

		for _, work in works do
			if not counts(work, origin.Field, origin.Tool, color_of) then
				continue
			end
			table.insert(matched, work.Index)
			value += 1
			if leads(work, leader) then
				leader = work
			end
		end

		if leader then
			value += leader.Score + (if leader.Current then STAY else 0)
			table.insert(spots, {
				Spot = { Field = origin.Field, Tool = origin.Tool, Leader = leader.Index, Matched = matched },
				Value = value,
				Amount = leader.Amount,
			})
		end
	end

	table.sort(spots, function(a: RankedSpot, b: RankedSpot): boolean
		if a.Value ~= b.Value then
			return a.Value > b.Value
		elseif a.Amount ~= b.Amount then
			return a.Amount < b.Amount
		end
		return a.Spot.Leader < b.Spot.Leader
	end)

	const result = {}
	for i, entry in spots do
		result[i] = entry.Spot
	end
	return result
end

--- What is left of a task, from the {share, done, goal} the game keeps.
const function Left(progress: { number }?): number
	if not progress then
		return 0
	end
	const done, goal = progress[2], progress[3]
	return if done and goal then math.max(math.ceil(goal - done), 0) else 0
end

--- What a task needs that no field has to be left for. `Names` are lobs, tokens or fields.
export type QuestExtra = {
	Kind: "Lobs" | "LobBounces" | "Token" | "Honey" | "Leaves" | "Coconuts" | "Showers" | "Bubbles" | "Flames" | "Anomaly" | "Option" | "Nothing",
	Names: { string }?,
	--- A switch that does this task, it has to be on
	Option: string?,
}

const ANOMALY_FIELDS: { [string]: string } = {
	SunflowerBeamsLevelUps = "Sunflower Field",
	SunflowerBeamsReachedLevel = "Sunflower Field",
	BambooShootsGrown = "Bamboo Field",
	BramblesDefeated = "Rose Field",
	TenaciousBramblesDefeated = "Rose Field",
	RosebudReachedLevel = "Rose Field",
}
--- These come in on their own while farming
const ON_THEIR_OWN: { [string]: boolean? } = {
	["Make Honey"] = true,
	["Convert Pollen"] = true,
	["Collect Items"] = true,
}
const TASKS: { [string]: string } = {
	["Catch Falling Coconuts"] = "Coconuts",
	["Catch Falling Beesmas Lights"] = "Showers",
	["Pop Bubbles"] = "Bubbles",
	["Spawn Flames"] = "Flames",
	["Collect Flame Heat"] = "Flames",
}
const TOTALS: { [string]: string } = {
	LobBounces = "LobBounces",
	BubblegumGrenadeLobsCaught = "Lobs",
	["Inspire BuffStacks"] = "Showers",
	["Conversion Links"] = "Nothing",
}
--- Done by something with a switch of its own
const OPTIONS: { [string]: string } = {
	["Defeat Snowbear"] = "snowbear",
	["Complete Robo Party Rank"] = "roboparty",
	["Complete RBC Quests"] = "rbc_enabled",
	["Complete RBC Round"] = "rbc_enabled",
	["Pick Bees In RBC"] = "rbc_enabled",
	["Give Presents"] = "presents_give",
}
const TOTAL_OPTIONS: { [string]: string } = {
	["RBCRound5+Completions"] = "rbc_enabled",
	RBCHiveCombosActivated = "rbc_enabled",
	RoboPartiesCompleted = "roboparty",
	["Robo Party Blessing BuffStacks"] = "roboparty",
	["Mondo Chick Blessing BuffStacks"] = "mondo",
	["Puffshroom Blessing BuffStacks"] = "puffs_enabled",
	DamageToPuffshrooms = "puffs_enabled",
	StickerStackActivations = "stacker",
	FieldBoostStacks = "boosters_enabled",
}
const TOKEN_OPTIONS: { [string]: string } = {
	["Stick Bug"] = "stick_bug",
	["Defense Totem"] = "stick_bug",
	["Windy Bee"] = "windy",
	["Vicious Bee"] = "vicious",
	["Mondo Chick"] = "mondo",
	["Coconut Crab"] = "crab",
	Sprout = "sprouts_enabled",
	Honeystorm = "honeystorm",
	Puffshroom = "puffs_enabled",
}
const TOKENS: { [string]: string } = {
	Lob = "Lobs",
	Honey = "Honey",
	["Honey In Hub Field"] = "Honey",
	Treat = "Honey",
	Leaves = "Leaves",
}

--- "Red Bomb+" from "Red Bomb+ Lob"
const function lob_name(tag: string): string?
	return string.match(tag, "^(.+) Lob$")
end

const function Extra(kind: string, tag: unknown, tags: unknown): QuestExtra?
	const simple = TASKS[kind]
	if simple then
		return { Kind = simple :: any }
	elseif ON_THEIR_OWN[kind] then
		return { Kind = "Nothing" }
	elseif OPTIONS[kind] then
		return { Kind = "Option", Option = OPTIONS[kind] }
	end

	if kind == "Have Total" then
		const path: { string }? = if type(tag) == "table" then tag :: any else nil
		if path and path[1] == "RuneAnomalies" then
			const field = ANOMALY_FIELDS[path[2] or ""]
			return { Kind = "Anomaly", Names = if field then { field } else nil }
		end
		const option = if type(tag) == "string" then TOTAL_OPTIONS[tag] else nil
		if option then
			return { Kind = "Option", Option = option }
		end
		const total = if type(tag) == "string" then TOTALS[tag] else nil
		return if total then { Kind = total :: any } else nil
	elseif kind ~= "Collect Tokens" then
		return nil
	end

	if type(tags) == "table" then
		const names = {}
		for _, one in tags :: { any } do
			const name = if type(one) == "string" then lob_name(one) else nil
			if name then
				table.insert(names, name)
			end
		end
		return if #names > 0 then { Kind = "Lobs", Names = names } else nil
	elseif type(tag) ~= "string" then
		return { Kind = "Nothing" }
	end
	const option = TOKEN_OPTIONS[tag]
	if option then
		return { Kind = "Option", Option = option }
	end
	const token = TOKENS[tag]
	if token then
		return { Kind = token :: any }
	end
	const lob = lob_name(tag)
	if lob then
		return { Kind = "Lobs", Names = { lob } }
	elseif string.find(tag, "Ability$") then
		return { Kind = "Nothing" }
	elseif string.find(tag, "^In ") or string.find(tag, "Planter", 1, true) then
		return nil
	end
	return { Kind = "Token", Names = { tag } }
end

--- The field of a tag like "In Mushroom Field"
const function TokenField(tag: unknown): string?
	return if type(tag) == "string" then string.match(tag, "^In (.+)$") else nil
end

return {
	Extra = Extra,
	TokenField = TokenField,
	Rank = Rank,
	Left = Left,
}
