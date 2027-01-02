--!strict
-- Which bee to change into which, with what, and what that costs. No Roblox access.
-- A Royal Jelly makes a random bee: first the rarity, then any bee of it. The bee keeps its level and loses that it is
-- gifted, its mutation and its place in a combo. So those bees are left alone.

export type MakerBee = {
	X: number,
	Y: number,
	Type: string,
	Level: number,
	Gifted: boolean,
	Mutated: boolean,
	Equipped: boolean,
	--- In a combo that runs
	Busy: boolean,
	Rarity: string,
}
export type MakerRules = {
	Gifted: boolean,
	Mutated: boolean,
	Equipped: boolean,
	--- Kinds the player never wants to lose
	Types: { [string]: boolean? },
}
export type MakerMissing = { Bee: string, Count: number, Rarity: string }
--- What one jelly can become: the chance of a rarity, and how many kinds of bees it has
export type MakerOdds = { Rates: { [string]: number }, Pools: { [string]: number } }
export type MakerLimits = {
	--- Royal Jellies that may be spent, and how many for one bee
	Jellies: number,
	MostForOne: number,
	--- The least chance that has to be there before a bee is given up, 0 to 1
	LeastChance: number,
	--- Eggs and jellies of one kind of bee, and the ones for a mythic bee
	UseOwn: boolean,
	UseMythic: boolean,
	UseTreats: boolean,
}
export type MakerStep = {
	Kind: "own" | "mythic" | "jelly" | "treat" | "mutate",
	X: number,
	Y: number,
	Type: string,
	Level: number,
	--- The bees it may become
	With: { string },
	Item: string,
	--- Something the game asks for with the item
	Choice: string?,
	--- Jellies it takes on average, how many may be used, and the chance that those are enough
	Expected: number?,
	Budget: number?,
	Chance: number,
	--- Nothing keeps it from being done now
	Ready: boolean,
}

const JELLY, TREAT, CHOOSE = "RoyalJelly", "StarTreat", "Choose-A-Mythic"
const BERRY, NEON = "Bitterberry", "Neonberry"
--- The chance of a mutation from a Bitterberry on a bee that a Neonberry made radioactive
const BERRY_CHANCE = 0.01
--- All of them make a random mythic bee
const MYTHICS = { "MythicJelly", "Mythic", "GiftedMythic" }
const RANK: { [string]: number } = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Event = 5, Mythic = 6 }

--- The chance that one jelly gives one of these bees
const function Chance(missing: { MakerMissing }, odds: MakerOdds): number
	local sum = 0
	for _, entry in missing do
		const pool = odds.Pools[entry.Rarity] or 0
		if pool > 0 then
			sum += (odds.Rates[entry.Rarity] or 0) / pool
		end
	end
	return math.min(sum, 1)
end

--- The chance that `count` jellies are enough
const function Within(chance: number, count: number): number
	if chance <= 0 or count <= 0 then
		return 0
	end
	return 1 - (1 - chance) ^ count
end

--- Only the bees a jelly can become in a lifetime. A mythic one takes 25000 of them for any kind.
const function Rollable(missing: { MakerMissing }, odds: MakerOdds): { MakerMissing }
	const list = {}
	for _, entry in missing do
		if entry.Rarity ~= "Mythic" and entry.Count > 0 and (odds.Rates[entry.Rarity] or 0) > 0 then
			table.insert(list, entry)
		end
	end
	return list
end

--- Chance that `mean` hits on average are at least `count`
const function at_least(count: number, mean: number): number
	local term = math.exp(-mean)
	local below = term
	for i = 1, count - 1 do
		term *= mean / i
		below += term
	end
	return math.max(1 - below, 0)
end

--- About how many jellies it takes until all of them are there. Every jelly can give any bee that is still missing.
const function ForAll(missing: { MakerMissing }, odds: MakerOdds): number
	const needs: { { Chance: number, Count: number } } = {}
	local longest = 0
	for _, entry in Rollable(missing, odds) do
		const chance = Chance({ entry }, odds)
		if chance <= 0 then
			return math.huge
		end
		table.insert(needs, { Chance = chance, Count = entry.Count })
		longest = math.max(longest, entry.Count / chance)
	end
	if #needs == 0 then
		return 0
	end
	local total, used = 0, 0
	const step = longest / 60
	while used < longest * 12 do
		used += step
		local done = 1
		for _, need in needs do
			done *= at_least(need.Count, need.Chance * (used - step / 2))
		end
		total += (1 - done) * step
		if 1 - done < 1e-4 then
			break
		end
	end
	return total
end

--- Why a bee is never changed, nil when it may be
const function Protected(bee: MakerBee, rules: MakerRules, only_gifted: boolean): string?
	if bee.Busy then
		return "in a running combo"
	elseif bee.Rarity == "Mythic" then
		return "mythic"
	elseif bee.Rarity == "Event" then
		return "event bees"
	elseif rules.Types[bee.Type] then
		return "chosen by you"
	elseif bee.Gifted and (rules.Gifted or only_gifted) then
		return "gifted"
	elseif bee.Mutated and rules.Mutated then
		return "mutated"
	elseif bee.Equipped and rules.Equipped then
		return "with a beequip"
	end
	return nil
end

--- The bees that may go, in the order they were given, and how many may not for which reason
const function Free(surplus: { MakerBee }, bees: { MakerBee }, rules: MakerRules): ({ MakerBee }, { [string]: number })
	const gifted: { [string]: number } = {}
	for _, bee in bees do
		if bee.Gifted then
			gifted[bee.Type] = (gifted[bee.Type] or 0) + 1
		end
	end
	const free: { MakerBee } = {}
	const kept: { [string]: number } = {}
	for _, bee in surplus do
		--the last gifted bee of a kind has a bonus for the whole hive
		const reason = Protected(bee, rules, gifted[bee.Type] == 1)
		if reason then
			kept[reason] = (kept[reason] or 0) + 1
		else
			table.insert(free, bee)
			if bee.Gifted then
				gifted[bee.Type] -= 1
			end
		end
	end
	return free, kept
end

--- An egg or jelly the player has that always gives this bee, the ones that stay first
const function OwnItem(bee: string, items: { [string]: number? }): string?
	for _, name in { `{bee}BeeJelly`, `Gifted{bee}Bee`, `{bee}Bee` } do
		if (items[name] or 0) > 0 then
			return name
		end
	end
	return nil
end

const function names_of(missing: { MakerMissing }): { string }
	const names = {}
	for i, entry in missing do
		names[i] = entry.Bee
	end
	return names
end

--- The mythic bee the hive has the least of, compared with how many it wants
const function rarest(missing: { MakerMissing }, wanted: { [string]: number? }): MakerMissing?
	local best: MakerMissing?
	local best_share = -1
	for _, entry in missing do
		const share = entry.Count / math.max(wanted[entry.Bee] or entry.Count, 1)
		if entry.Rarity == "Mythic" and entry.Count > 0 and share > best_share then
			best, best_share = entry, share
		end
	end
	return best
end

--- Every change that can be planned now: what is free first, then mythic bees, then Royal Jellies. `free` are the bees
--- that may go, the least missed first. `wanted` is how many of a bee the goal has.
const function Steps(
	missing: { MakerMissing },
	free: { MakerBee },
	items: { [string]: number? },
	odds: MakerOdds,
	limits: MakerLimits,
	wanted: { [string]: number? }
): { MakerStep }
	const left: { MakerMissing } = {}
	for i, entry in missing do
		left[i] = table.clone(entry)
	end
	const stock = table.clone(items)
	const steps: { MakerStep } = {}
	local slot = 1
	const function add(kind: "own" | "mythic" | "jelly", item: string, with: { string }, ready: boolean): MakerStep?
		const bee = free[slot]
		if not bee then
			return nil
		end
		slot += 1
		const step: MakerStep = {
			Kind = kind,
			X = bee.X,
			Y = bee.Y,
			Type = bee.Type,
			Level = bee.Level,
			With = with,
			Item = item,
			Chance = 1,
			Ready = ready,
		}
		table.insert(steps, step)
		return step
	end

	for _, entry in left do
		while entry.Count > 0 and free[slot] do
			const item = OwnItem(entry.Bee, stock)
			if not item then
				break
			end
			add("own", item, { entry.Bee }, limits.UseOwn)
			stock[item] = (stock[item] or 0) - 1
			entry.Count -= 1
		end
	end

	while free[slot] and (stock[CHOOSE] or 0) > 0 do
		const entry = rarest(left, wanted)
		if not entry then
			break
		end
		const step = add("mythic", CHOOSE, { entry.Bee }, limits.UseMythic)
		if step then
			step.Choice = entry.Bee
		end
		stock[CHOOSE] = (stock[CHOOSE] or 0) - 1
		entry.Count -= 1
	end
	for _, item in MYTHICS do
		while free[slot] and (stock[item] or 0) > 0 do
			const mythics: { MakerMissing } = {}
			for _, entry in left do
				if entry.Rarity == "Mythic" and entry.Count > 0 then
					table.insert(mythics, entry)
				end
			end
			if #mythics == 0 then
				break
			end
			const step = add("mythic", item, names_of(mythics), limits.UseMythic)
			if step then
				step.Chance = math.min(#mythics / math.max(odds.Pools.Mythic or 1, 1), 1)
			end
			stock[item] = (stock[item] or 0) - 1
			--nobody knows which one it will be, so count it for the one that is missing the most
			const likely = rarest(mythics, wanted)
			if likely then
				likely.Count -= 1
			end
		end
	end

	--any bee that is still missing is fine, so the jellies look for all of them at once
	const rolls = Rollable(left, odds)
	local count = 0
	for _, entry in rolls do
		count += entry.Count
	end
	const chance = Chance(rolls, odds)
	local jellies = limits.Jellies
	for _ = 1, if chance > 0 then count else 0 do
		const budget = math.max(math.min(limits.MostForOne, jellies), 0)
		const enough = Within(chance, budget)
		const step = add("jelly", JELLY, names_of(rolls), enough >= limits.LeastChance)
		if not step then
			break
		end
		step.Expected, step.Budget, step.Chance = 1 / chance, budget, enough
		jellies -= math.min(1 / chance, budget)
	end
	return steps
end

--- Which bees to make gifted first. The first gifted bee of a kind also has a bonus for the whole hive.
const function Gifts(bees: { MakerBee }, going: { [number]: boolean? }): { MakerBee }
	const gifted: { [string]: boolean? } = {}
	for _, bee in bees do
		if bee.Gifted then
			gifted[bee.Type] = true
		end
	end
	const list: { MakerBee } = {}
	for _, bee in bees do
		if not bee.Gifted and not going[bee.X * 100 + bee.Y] then
			table.insert(list, bee)
		end
	end
	const function value(bee: MakerBee): number
		return (if gifted[bee.Type] then 0 else 100) + (RANK[bee.Rarity] or 0) * 10 + math.min(bee.Level, 30) / 10
	end
	table.sort(list, function(a: MakerBee, b: MakerBee): boolean
		const first, second = value(a), value(b)
		if first ~= second then
			return first > second
		end
		return a.X * 100 + a.Y < b.X * 100 + b.Y
	end)
	return list
end

--- Star Treats for them, one each
const function Treats(gifts: { MakerBee }, count: number, allowed: boolean): { MakerStep }
	const steps: { MakerStep } = {}
	for i = 1, math.min(#gifts, count) do
		const bee = gifts[i]
		steps[i] = {
			Kind = "treat",
			X = bee.X,
			Y = bee.Y,
			Type = bee.Type,
			Level = bee.Level,
			With = { bee.Type },
			Item = TREAT,
			Chance = 1,
			Ready = allowed,
		}
	end
	return steps
end

export type MutationWish = { Bee: string, Count: number, Mutation: string, Combo: boolean }
export type MutationLimits = {
	--- Bitterberries that may be spent, how many for one bee, and the Neonberries there are
	Berries: number,
	MostForOne: number,
	Neons: number,
	LeastChance: number,
	Allowed: boolean,
}

--- Bees to mutate, the ones a combo needs first. A combo wants one kind of mutation, all others are fine with any that
--- is `good` for their kind: the kinds are not equally likely, Movespeed is 1 in 58 and Attack 1 in 5. `shares` tells
--- that. The best bee of a kind goes first.
const function Mutations(
	bees: { MakerBee },
	wishes: { MutationWish },
	good: (bee: string) -> { string },
	shares: { [string]: number },
	limits: MutationLimits
): { MakerStep }
	const order = table.clone(bees)
	table.sort(order, function(a: MakerBee, b: MakerBee): boolean
		if a.Gifted ~= b.Gifted then
			return a.Gifted
		elseif a.Level ~= b.Level then
			return a.Level > b.Level
		end
		return a.X * 100 + a.Y < b.X * 100 + b.Y
	end)
	const taken: { [MakerBee]: boolean? } = {}
	const steps: { MakerStep } = {}
	local berries = limits.Berries
	for _, combo in { true, false } do
		for _, wish in wishes do
			if wish.Combo ~= combo then
				continue
			end
			const kinds = if combo then { wish.Mutation } else good(wish.Bee)
			local share = 0
			for _, kind in kinds do
				share += shares[kind] or 0
			end
			local left = wish.Count
			for _, bee in order do
				if left <= 0 or share <= 0 then
					break
				elseif bee.Type ~= wish.Bee or bee.Mutated or taken[bee] then
					continue
				end
				taken[bee] = true
				left -= 1
				const chance = BERRY_CHANCE * share
				const budget = math.max(math.min(limits.MostForOne, berries), 0)
				const enough = Within(chance, budget)
				const step: MakerStep = {
					Kind = "mutate",
					X = bee.X,
					Y = bee.Y,
					Type = bee.Type,
					Level = bee.Level,
					With = kinds,
					Item = BERRY,
					Expected = 1 / chance,
					Budget = budget,
					Chance = enough,
					Ready = limits.Allowed and limits.Neons - #steps > 0 and enough >= limits.LeastChance,
				}
				table.insert(steps, step)
				berries -= math.min(1 / chance, budget)
			end
		end
	end
	return steps
end

--- Bees in the words of a plan, as `Missing` of a combo has them. nil when one of them needs more than being there.
const function PlainBees(missing: { string }): { string }?
	const bees = {}
	for i, text in missing do
		const bee = string.match(text, "^(%a+) Bee$")
		if not bee then
			return nil
		end
		bees[i] = bee
	end
	return bees
end

const function number_text(value: number): string
	const grouped = string.gsub(string.reverse(tostring(math.floor(value + 0.5))), "(%d%d%d)", "%1,")
	return (string.gsub(string.reverse(grouped), "^,", ""))
end

const function or_list(names: { string }, most: number): string
	if #names <= most then
		return table.concat(names, " or ")
	end
	return `{table.concat(names, ", ", 1, most)} or {#names - most} more`
end

--- A step in words. `name_of` tells what an item is called.
const function Describe(step: MakerStep, name_of: (item: string) -> string, most: number?): string
	const bee = `{step.Type} {step.Level} (column {step.X}, row {step.Y})`
	if step.Kind == "treat" then
		return `{bee}: gifted with a {name_of(step.Item)}`
	end
	const with = or_list(step.With, most or 3)
	if step.Kind == "mutate" then
		const percent = math.floor(step.Chance * 100 + 0.5)
		return `{bee} with {with}: a Neonberry and about {number_text(step.Expected or 0)} Bitterberries, `
			.. `{percent}% with {number_text(step.Budget or 0)}`
	end
	if step.Kind == "jelly" then
		const percent = math.floor(step.Chance * 100 + 0.5)
		const limit = number_text(step.Budget or 0)
		return `{bee} to {with}: about {number_text(step.Expected or 0)} Royal Jellies, {percent}% with {limit}`
	end
	return `{bee} to {with}: with your {name_of(step.Item)}`
end

return {
	Chance = Chance,
	Within = Within,
	ForAll = ForAll,
	Rollable = Rollable,
	Free = Free,
	Steps = Steps,
	Gifts = Gifts,
	Treats = Treats,
	Mutations = Mutations,
	PlainBees = PlainBees,
	NumberText = number_text,
	Describe = Describe,
	JELLY = JELLY,
	TREAT = TREAT,
	BERRY = BERRY,
	NEON = NEON,
}
