-- Decisions for the Robo Bear Challenge. Nothing in here touches the game, src/tasks/main/10.rbc.luau does.
-- Based on the RBC code in https://github.com/Chris12089/atlasbss/pull/46
const Types = require("@s/types")

export type RBCPhase = "quest" | "bee" | "upgrade" | "end"

export type RBCState = {
	--the menu waiting for an answer
	Phase: RBCPhase?,
	Options: { any },
	MaxRerolls: number?,
	PhaseAt: number,

	--the last answer, kept until the game reacts to it
	Sent: { Phase: RBCPhase, Options: { any }, MaxRerolls: number?, At: number }?,
	Retries: number,

	Starting: boolean?,
	StartedAt: number,
	Attempts: number,

	Bought: boolean?,
	RoundStartedAt: number?,

	--the game answered, so there's no need to wait any longer
	Answer: boolean?,
}

--- The button that starts a challenge or its next round. By the text, because events add others before it.
const function StartOption(texts: { string }): number?
	for i, text in texts do
		if string.find(text, "Spend 1 Robo Pass", 1, true) or string.find(text, "Start Round", 1, true) then
			return i
		end
	end
	return nil
end

const RESPONSE_TIMEOUT = 6
const MAX_RETRIES = 3

const State: RBCState = {
	Options = {},
	PhaseAt = 0,
	Retries = 0,
	StartedAt = 0,
	Attempts = 0,
}

const function ClearMenu()
	State.Phase = nil
	State.Options = {}
	State.MaxRerolls = nil
	State.Sent = nil
	State.Retries = 0
	State.Starting = nil
end

const function Reset()
	ClearMenu()
	State.Attempts = 0
	State.StartedAt = 0
	State.Bought = nil
	State.RoundStartedAt = nil
end

const function SetPhase(phase: RBCPhase, options: { any }?, max_rerolls: number?, now: number)
	ClearMenu()
	State.Phase = phase
	State.Options = if type(options) == "table" then options else {}
	State.MaxRerolls = max_rerolls
	State.PhaseAt = now
	State.Attempts = 0

	if phase == "quest" then
		State.Bought = nil
		State.RoundStartedAt = nil
	end
end

--- Call before sending an answer, the reply can be a new menu
const function Answered(now: number)
	const phase = State.Phase
	if phase then
		State.Sent = {
			Phase = phase,
			Options = State.Options,
			MaxRerolls = State.MaxRerolls,
			At = now,
		}
		State.Phase = nil
	end
end

--- Brings the last menu back if the game never reacted to the answer
const function Recover(now: number): boolean
	const sent = State.Sent
	if not sent or State.Phase or now - sent.At < RESPONSE_TIMEOUT or State.Retries >= MAX_RETRIES then
		return false
	end

	State.Phase = sent.Phase
	State.Options = sent.Options
	State.MaxRerolls = sent.MaxRerolls
	State.PhaseAt = now
	State.Sent = nil
	State.Retries += 1
	return true
end

const function Active(data: Types.PlusCache): Types.RBCChallenge?
	const log = data.RoboChallenges
	return if log then log.ActiveChallenge else nil
end

const function Running(challenge: Types.RBCChallenge): boolean
	const state = challenge.RoundState
	return state ~= nil and state ~= false and state ~= "Complete" and state ~= "Lost"
end

--- Round is the finished round until the next one's menus open
const function Completed(challenge: Types.RBCChallenge, in_menu: boolean): number
	return if challenge.RoundState == "Complete" and not in_menu then challenge.Round else challenge.Round - 1
end

const function normal_color(color: string?): string
	return if color == "Blue" or color == "Red" then color else "White"
end

const function quest_color(quest: Types.RBCQuest, zone_color: (string) -> string?): string?
	for _, task in quest.Tasks do
		if task.Color then
			return normal_color(task.Color)
		end

		const zone = task.Zone
		const color = if zone then zone_color(zone) else nil
		if color then
			return color
		end
	end
	return nil
end

const function needs_convert(quest: Types.RBCQuest): boolean
	for _, task in quest.Tasks do
		if task.Type == "Convert Pollen" then
			return true
		end
	end
	return false
end

--- What the priority sliders mean: 0 is never (for a bee: last), this is automatic, and more goes first
const AUTOMATIC = 5

--- This many seconds more are worth a Cog, and a round that is expected to take longer than the second can be lost
const COG_SECONDS, SAFE_SECONDS = 15, 250
--- In Cogs, the reward of a round is 10 to 20
const STOP_COST = 4
const MONSTER_COST = 3

const function ChooseQuest(
	options: { any },
	config: Types.StateConfig,
	round: number,
	available: (string) -> boolean,
	zone_color: (string) -> string?,
	seconds_of: ((Types.RBCQuest) -> number)?
): number?
	const highest = config.rbc_highest_cog and round <= config.rbc_cog_max_round
	const wanted = config.rbc_preset
	local best: number?
	local best_score = -math.huge

	for i, option in options do
		if type(option) ~= "table" or type(option.Tasks) ~= "table" then
			continue
		end

		const quest = option :: Types.RBCQuest
		local score = quest.Reward or 0

		if seconds_of then
			--faster rounds bring more Cogs and are not lost, and after this long a Cog more is not worth it
			const seconds = seconds_of(quest)
			score -= seconds / (if highest then COG_SECONDS * 2 else COG_SECONDS)
			if seconds > SAFE_SECONDS then
				score -= 1000 + seconds
			end
		elseif not highest and quest_color(quest, zone_color) == wanted then
			score += 1000
		end

		--every extra field is a walk, and monsters have to be waited for
		const zones: { [string]: boolean? } = {}
		local stops = 0
		for _, task in quest.Tasks do
			const zone = task.Zone
			if zone then
				if not available(zone) then
					score -= 100000
				end
				if seconds_of then
					continue
				end
				if not zones[zone] then
					zones[zone] = true
					stops += 1
				end
			elseif task.MonsterType then
				score -= MONSTER_COST
			end
		end
		score -= if seconds_of then 0 else math.max(stops - 1, 0) * STOP_COST

		--going back to the hive takes too long
		if not (highest and config.rbc_cog_convert) and needs_convert(quest) then
			score -= 10000
		end

		if score > best_score then
			best = i
			best_score = score
		end
	end

	return best
end

const function ShouldRerollQuest(
	options: { any },
	config: Types.StateConfig,
	challenge: Types.RBCChallenge,
	max_rerolls: number?,
	zone_color: (string) -> string?
): boolean
	if
		not config.rbc_reroll_quests
		or challenge.Round < config.rbc_reroll_quests_min
		or not max_rerolls
		or (challenge.QuestRerolls or 0) >= max_rerolls
	then
		return false
	end

	for _, option in options do
		if
			type(option) == "table"
			and type(option.Tasks) == "table"
			and quest_color(option, zone_color) == config.rbc_preset
			and not needs_convert(option)
		then
			return false
		end
	end
	return #options > 0
end

--- RoboBearChallengeConstants.GetBeeRerollCost, the upgrade one is the same
const function RerollCost(rerolls: number, round: number): number
	const base = 4 + 8 * (round - 1) / 24
	return math.floor(base + base * 0.5 * rerolls + 0.5)
end

--- Less than a bee of the right color is worth, more than any level
const COMBO_POINTS = 300
--- More than the right color is worth
const PRIORITY_POINTS = 10000

--- Returns the best bee, and if it's the digital bee.
--- `combo_share` is how much of a Hive Combo would be active with that bee, from 0 to 1, and `priority_of` is
--- what the player set for a type of bee.
const function ChooseBee(
	options: { any },
	preset: string,
	get_bee: (any) -> (Types.BeeFile?, string?),
	combo_share: ((any) -> number)?,
	priority_of: ((string) -> number)?
): (number?, boolean)
	local best: number?
	local best_score = -math.huge

	for i, option in options do
		if type(option) ~= "table" then
			continue
		end

		const bee, color = get_bee(option)
		if not bee then
			continue
		elseif bee.Type == "Digital" then
			return i, true
		end

		--colorless bees have no color type
		const bee_color = normal_color(color)
		const score = (bee.Lvl or 0)
			+ (if bee_color == preset then 1000 elseif bee_color == "White" then 500 else 0)
			+ (if combo_share then combo_share(option) * COMBO_POINTS else 0)
			+ (if priority_of then (priority_of(bee.Type) - AUTOMATIC) * PRIORITY_POINTS else 0)

		if score > best_score then
			best = i
			best_score = score
		end
	end

	return best, false
end

const function upgrade_level(challenge: Types.RBCChallenge, name: string): number
	for _, upgrade in challenge.ActiveUpgrades or {} do
		if upgrade[1] == name then
			return upgrade[2]
		end
	end
	return 0
end

const LAST_ROUND = 25
const COLORS: { [string]: boolean? } = { Red = true, Blue = true, White = true }
--- About how much of the pollen of a hive comes from one source. Estimates, the game does not tell.
const TAG_SHARES: { [string]: number } = {
	["Bee Gather"] = 0.2,
	["Bee Ability"] = 0.25,
	Tool = 0.15,
	Bomb = 0.1,
}
const FAVORITE_TAGS: { [string]: string } = { Red = "Flame", Blue = "Bubble" }
const FAVORITE_SHARE = 0.35
const OTHER_SHARE = 0.05
--- A bigger bag only helps when it gets full, and a giant one not more than a big one
const CAPACITY_SHARE = 0.25
const CAPACITY_MOST = 0.15
--- Red hives live from critical hits: Precise Bees raise their chance and power
const CRITICAL_SHARES: { [string]: number } = { Red = 0.6, Blue = 0.35, White = 0.35 }
--- What a Cog more in each round that is left is worth, next to a pollen bonus
const COG_WORTH = 0.002

--- The value of a bonus with that many levels, like the game works it out
const function value_at(mod: Types.RBCUpgradeMod, level: number, stacks: number): number?
	const first, last = mod.MinValue or mod.Value, mod.MaxValue
	if first and last and stacks > 1 then
		return first + (last - first) / (stacks - 1) * (level - 1)
	end
	return first
end

--- How much one more level changes it, 0.25 for 25% more
const function gain_of(mod: Types.RBCUpgradeMod, level: number, stacks: number): number
	const after = value_at(mod, level + 1, stacks)
	if not after then
		return 0
	end
	const before = if level > 0 then value_at(mod, level, stacks) else nil
	if mod.Op == "Mul" then
		return after / math.max(before or 1, 0.01) - 1
	end
	return after - (before or 0)
end

--- The part of the pollen a bonus is for
const function share_of(mod: Types.RBCUpgradeMod, preset: string, zone_share: (string) -> number): number
	const params = mod.Params
	if not params then
		return 1
	end

	--some name the color as a tag
	const tag = params.Tag
	const color = params.Color or if tag and COLORS[tag] then tag else nil
	if color then
		return if color == preset then 1 else 0
	elseif params.Zone then
		return zone_share(params.Zone)
	elseif tag then
		return if tag == FAVORITE_TAGS[preset] then FAVORITE_SHARE else TAG_SHARES[tag] or OTHER_SHARE
	end
	return 1
end

--- What one more level of an upgrade is worth for a hive of a color
const function UpgradeWorth(
	upgrade: Types.RBCUpgrade,
	level: number,
	preset: string,
	round: number,
	zone_share: (string) -> number
): number
	const stacks, critical = upgrade.MaxStacks or 1, CRITICAL_SHARES[preset] or 0
	--bonuses multiply: twice the pollen without the critical hits can still be less
	local worth = 1
	for _, mod in upgrade.BuffMods or {} do
		const gain = gain_of(mod, level, stacks)
		if mod.Type == "PollenBonus" then
			worth *= 1 + gain * share_of(mod, preset, zone_share)
		elseif mod.Type == "ContainerSpaceMultiplier" then
			worth *= 1 + math.min(gain * share_of(mod, preset, zone_share) * CAPACITY_SHARE, CAPACITY_MOST)
		elseif mod.Type == "CriticalPower" or mod.Type == "CriticalChance" and mod.Op ~= "Mul" then
			worth *= 1 + gain * critical * 0.5
		elseif mod.Type == "CriticalChance" then
			worth *= 1 + gain * critical
		elseif mod.Type == "CogsPerRound" then
			worth *= 1 + gain * COG_WORTH * math.max(LAST_ROUND - round, 0)
		end
	end
	return worth - 1
end

--- `priority_of` is what the player set for an upgrade, and `zone_share` how much of the time goes to a field.
--- Returns the option, and what it is worth.
const function ChooseUpgrade(
	options: { any },
	challenge: Types.RBCChallenge,
	cogs: number,
	config: Types.StateConfig,
	upgrades: { [string]: Types.RBCUpgrade? },
	priority_of: (string) -> number,
	zone_share: (string) -> number
): (number?, number)
	local best: number?
	local best_score = 0

	for i, option in options do
		--bought ones turn into "None"
		if type(option) ~= "table" then
			continue
		end

		const name, cost = option[1], option[2]
		const upgrade = upgrades[name]

		if not upgrade or type(cost) ~= "number" or cost > cogs then
			continue
		end

		const level = upgrade_level(challenge, name)
		if level >= (upgrade.MaxStacks or math.huge) then
			continue
		end

		const priority = if config.rbc_upgrades then priority_of(name) else AUTOMATIC
		if priority <= 0 then
			continue
		end

		local score = 0
		if config.rbc_homepage and name == "Homepage" and level < config.rbc_homepage_min then
			score = 1000
		end

		if config.rbc_cog_upgrades then
			for _, mod in upgrade.BuffMods or {} do
				const gain = mod.Value or mod.MinValue or 0
				if (mod.Type == "CogsPerRound" or mod.Type == "RBCMonetize") and gain > 0 then
					score = math.max(score, 100 + gain)
				end
			end
		end

		if config.rbc_upgrades then
			--Cogs are what runs out, so what counts is how much each of them buys
			const worth = UpgradeWorth(upgrade, level, config.rbc_preset, challenge.Round, zone_share)
			score = math.max(score, worth * 10 / math.max(cost, 1))
			if priority > AUTOMATIC then
				score = math.max(score, 0) + (priority - AUTOMATIC) * 10000
			elseif priority < AUTOMATIC then
				score *= 0.001 * priority
			end
		end

		if score > best_score then
			best = i
			best_score = score
		end
	end

	return best, best_score
end

--- Cogs a round brings at least, more when it is finished fast
const LEAST_REWARD = 10

--- The option to keep for the next round: the best one that is too expensive now and will not be then. The game
--- offers a locked one again, also after a reroll. Nil when it is locked already or nothing is worth it.
const function ChooseLock(
	options: { any },
	challenge: Types.RBCChallenge,
	cogs: number,
	config: Types.StateConfig,
	upgrades: { [string]: Types.RBCUpgrade? },
	priority_of: (string) -> number,
	zone_share: (string) -> number
): number?
	if challenge.Round >= LAST_ROUND then
		return nil
	end
	const later = {}
	for i, option in options do
		const cost = if type(option) == "table" then option[2] else nil
		later[i] = if type(cost) == "number" and cost > cogs then option else "None"
	end
	const best = ChooseUpgrade(later, challenge, cogs + LEAST_REWARD, config, upgrades, priority_of, zone_share)
	return if best and not options[best][3] then best else nil
end

export type RBCFieldOptions = {
	read available: (string) -> boolean,
	--best field for a color
	read best: (string) -> string?,
	--field a monster is in
	read monster: (string) -> string?,
	--color of a field
	read color: (string) -> string?,
	--field being farmed now
	read current: string?,
}

const ZONE_POINTS = 4
const COLOR_POINTS = 2
const MONSTER_POINTS = 1

--- The field that moves the most unfinished tasks forward at once
const function ChooseField(
	quest: Types.RBCQuest,
	progress: { [number]: { number } },
	preset: string,
	options: RBCFieldOptions
): string?
	const open: { Types.RBCQuestTask } = {}
	const fields: { string } = {}

	const function add(field: string?)
		if field and options.available(field) and not table.find(fields, field) then
			table.insert(fields, field)
		end
	end

	for i, task in quest.Tasks do
		const done = progress[i]
		if done and done[1] >= 1 then
			continue
		end
		table.insert(open, task)
		add(task.Zone)
		if task.Color and not task.Zone then
			add(options.best(normal_color(task.Color)))
		end
		if task.MonsterType then
			add(options.monster(task.MonsterType))
		end
	end

	local best: string?
	local best_points = 0
	for _, field in fields do
		local points = 0
		for _, task in open do
			if task.Zone then
				points += if task.Zone == field then ZONE_POINTS else 0
			elseif task.Color then
				points += if options.color(field) == normal_color(task.Color) then COLOR_POINTS else 0
			elseif task.MonsterType and options.monster(task.MonsterType) == field then
				points += MONSTER_POINTS
			end
		end

		if points > best_points or points == best_points and points > 0 and field == options.current then
			best = field
			best_points = points
		end
	end

	return best or fields[1] or options.best(preset)
end

const function QuestDone(quest: Types.RBCQuest, progress: { [number]: { number } }): boolean
	for i in quest.Tasks do
		const task = progress[i]
		if not task or task[1] < 1 then
			return false
		end
	end
	return #quest.Tasks > 0
end

--- Pollen to convert, honey to make, and if there's nothing else left to do
const function ConvertLeft(quest: Types.RBCQuest, progress: { [number]: { number } }): (number, number, boolean)
	local pollen = 0
	local honey = 0
	local only = true

	for i, task in quest.Tasks do
		const done = progress[i]
		const part = if done then done[1] else 0

		if part < 1 then
			const left = (task.Amount or 0) * (1 - part)
			if task.Type == "Convert Pollen" then
				pollen += left
			elseif task.Type == "Make Honey" then
				honey += left
			else
				only = false
			end
		end
	end
	return pollen, honey, only
end

const DRIVES: { [string]: { Tag: string, Item: string, Honey: number, Cogs: number } } = {
	Blue = { Tag = "RBBDrive", Item = "BlueDrive", Honey = 250000, Cogs = 50 },
	Red = { Tag = "RBRDrive", Item = "RedDrive", Honey = 250000, Cogs = 50 },
	White = { Tag = "RBWDrive", Item = "WhiteDrive", Honey = 250000, Cogs = 50 },
	Glitched = { Tag = "RBGDrive", Item = "GlitchedDrive", Honey = 1000000, Cogs = 100 },
}

--- Only buys drives you have none of
const function CanBuyDrive(name: string, data: Types.PlusCache, honey: number): boolean
	const drive = DRIVES[name]
	const eggs = data.Eggs

	if not drive or (eggs[drive.Item] or 0) > 0 or (eggs.Cog or 0) < drive.Cogs then
		return false
	end

	const bundles = if data.Totals then (data.Totals :: any).Bundles else nil
	const count = (if bundles then bundles[drive.Tag] or 0 else 0) + 1
	if honey < drive.Honey * count * count then
		return false
	end

	if name == "Glitched" then
		return (eggs.RedDrive or 0) >= 5 and (eggs.WhiteDrive or 0) >= 5 and (eggs.BlueDrive or 0) >= 5
	end
	return true
end

return {
	State = State,
	StartOption = StartOption,
	Reset = Reset,
	ClearMenu = ClearMenu,
	SetPhase = SetPhase,
	Answered = Answered,
	Recover = Recover,

	Active = Active,
	Running = Running,
	Completed = Completed,
	NormalColor = normal_color,

	ChooseQuest = ChooseQuest,
	ShouldRerollQuest = ShouldRerollQuest,
	RerollCost = RerollCost,
	ChooseBee = ChooseBee,
	ChooseUpgrade = ChooseUpgrade,
	ChooseLock = ChooseLock,
	UpgradeWorth = UpgradeWorth,
	AUTOMATIC = AUTOMATIC,
	ChooseField = ChooseField,
	QuestDone = QuestDone,
	ConvertLeft = ConvertLeft,
	CanBuyDrive = CanBuyDrive,
}
