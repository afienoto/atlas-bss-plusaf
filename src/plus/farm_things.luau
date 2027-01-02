-- Everything in a field that is worth walking to, for the plan in farm_plan.luau: what it is worth now, in seconds of
-- farming, and when the player has to be there. The server sees the player a moment later, so everything has to be
-- reached a bit earlier than it looks.
const Types = require("@s/types")
const State = require("@s/state")
const Manager = require("@s/core/manager")
const Quests = require("@s/features/quests").State.Tasks
const Config = require("@s/core/config")
const StateConfig = Config.State
const Core = require("@s/plus/plan_core")
const Value = require("@s/plus/token_value_core")
const LobsCore = require("@s/plus/lobs_core")
const Lobs = require("@s/plus/lobs")
const Red = require("@s/plus/red")
const Targets = require("@s/plus/precise")
const Hint = require("@s/plus/showers").Hint
const Coconuts = require("@s/plus/coconuts")
const WantsList = require("@s/plus/quest_wants")
const Wants = WantsList.Now
const Priorities = require("@s/utils/farm_priorities")
const Remotes = require("@s/remotes")
const GetBuffTile, GetBuffInfo = Remotes.GetBuffTile, Remotes.GetBuffInfo
const BestSpot = require("@s/plus/red_core").BestSpot
const FindField = require("@s/movement/field").Find
const Items = require("@s/listeners/state").Items
const CoreStats = require("@s/services").LocalPlayer.CoreStats

const GetField = require("@s/listeners/get_item_field")
const CheckRange = require("@s/tasks/farm/utils/check_range")

--- What is collected now
export type Wanted = {
	Targets: boolean?,
	Tokens: boolean?,
	Lobs: boolean?,
	--- Petals, bubbles, clouds, fuzz bombs and flames
	Rest: boolean?,
}
--- Something that is picked up by walking over it
export type Near = {
	--- Of the item in the plan
	ID: any,
	X: number,
	Z: number,
	Range: number,
	--- Where it is taken out of, nil for tokens
	Bucket: any?,
	Key: any?,
}

--- Targets count within 4.25 studs, stars within 4, tokens within 4 and lobs within 9. The server sees some places of
--- the way only, so a bit less
const TARGET_RADIUS, STAR_RADIUS, TOKEN_RADIUS, LOB_RADIUS = 2.6, 2.4, 3.4, 5
const PICK_UP = 4
--- Seconds from the warning until a star is down
const STAR_SECONDS = 2
--- The player has to be there from a bit before until a bit after
const EARLY, LATE = 0.07, 0.1
--- A target that is hit leaves a Focus token, one that is not a Red Boost. All three collect every ability token and
--- give a stack of Precision, which is worth more while there are not ten of them
const TARGET_VALUE, GROUP_VALUE, PRECISION_VALUE = 1.5, 3, 8
--- Standing on a hit target while the bee shoots also collects every ability token
const SHOT_SECONDS = 0.2
const SHOT_VALUE, CONVERT_VALUE = 0.5, 4
--- A caught star is a stack of Inspire and converts some pollen
const STAR_EXTRA = 5
--- The place a shower goes to, before the first star is there
const GUIDE_RADIUS, GUIDE_VALUE = 6, 0.8
--- A coconut is 13 studs wide. The first drop of a combo only goes on in this field when it is caught within 5.85
const NUT_RADIUS, FIRST_RADIUS = 7, 3
--- It turns pollen into honey tokens. A combo is up to x2 pollen for half a minute, and lost when it is missed
--- With a full bag it is also room for more. Stars empty the bag of a red hive, so other ones are only worth a short way
const NUT_VALUE, NUT_FULL, COMBO_VALUE = 1.5, 6, 14
--- How long before the end Atlas wants to be there, the duration of the game is not always right
const NUT_SECONDS = 2.5
--- A lob is caught when it is close to the ground
const LOB_EARLY, LOB_LATE = 0.15, 0.02
const LOB_VALUE, LOB_PRIORITY, LOB_QUEST = 0.5, 0.25, 6
--- Things that lie or fly around: petals by their priority, bubbles, clouds (+25% pollen) and fuzz bombs
const PETAL_RADIUS, PETAL_VALUE, PETAL_QUEST = 4.5, 1, 4
const BUBBLE_RADIUS, BUBBLE_VALUE, BUBBLE_STAR = 8, 0.7, 2.5
--- A second under a cloud is worth about a tenth of a second of farming, and clouds drift. Going after them costs more
--- targets than they give, so they only decide between two ways that are as good
const CLOUD_RADIUS, CLOUD_VALUE, CLOUD_WAIT = 7, 0.3, 0.3
const FUZZ_RADIUS, FUZZ_VALUE = 1.8, 1.5
--- Around a Puffshroom, a bloom or a monster that is fought, what is further away is worth this much of it, and
--- nothing when that is too little to leave for. Without anything else it goes back there
const OUTSIDE, LEAST_OUTSIDE, RETURN_VALUE = 0.1, 0.5, 6
--- Of the tokens that are there, some would be collected anyway
const LINK_SHARE = 0.7
const MORE_HEIGHT = 6
--- A star grows while flames are within 15 studs. What lies near them is worth more until it is big, and without
--- anything else the place with the most flames is
const FLAME_RANGE, FLAME_BONUS, FLAMES_MOST, FLAME_VALUE = 15, 0.25, 4, 1.5
--- Flame Heat makes the shots of the bees up to four times as strong. It is renewed when it is this old
const HEAT_SECONDS, HEAT_VALUE = 4, 3
--- Chosen by the player, and rare things
const CHOSEN, CHOSEN_LOOT, STICKER_VALUE, HONEY_VALUE = 1.25, 5, 8, 0.3
--- A quest counts these tokens
const QUEST_TOKEN = 4
--- One place up in Farming Priorities
const PLACE = 1.3

--- Since when the player stands on a target, for the ones that are not counted as reached yet
const Stood: { [any]: number? } = {}

const weights: { [string]: number } = {}
const function read_priorities(text: Types.ConfigValue?)
	const default = Priorities.Parse(Priorities.Default)
	const order = if type(text) == "string" then Priorities.Parse(text) else default
	for i, name in default do
		const place = table.find(order, name) or i
		weights[name] = math.clamp(PLACE ^ (i - place), 0.2, 5)
	end
end
read_priorities(StateConfig.farm_priorities)
Config.Subscribe("farm_priorities", read_priorities)

const function weight(name: string): number
	return weights[name] or 1
end

const function buff(name: string): Value.TokenBuff?
	const tile = GetBuffTile(name)
	if not tile then
		return nil
	end
	const left = tile.TimerStart + tile.TimerDur - workspace:GetServerTimeNow()
	return if left > 0 then { Left = left, Stacks = tile.Combo or 1 } else nil
end

const function under_cloud(): boolean
	const now = workspace:GetServerTimeNow()
	for _, name in { "Cloud Boost", "Cloud Boost+" } do
		const started = GetBuffInfo(name)
		if started and now - started < 3 then
			return true
		end
	end
	return false
end

const function near_flames(
	context: Types.Context,
	field: string,
	items: { Core.PlanItem },
	add: (any, number, number, number, number, number, number) -> Core.PlanItem,
	grow: boolean,
	heat: boolean
)
	const flames: { { X: number, Z: number } } = {}
	for pos, data in Items.Flame do
		if GetField(pos, data, Items.Flame, pos) == field and CheckRange(pos, context.Origin, context.Range) then
			table.insert(flames, { X = pos.X, Z = pos.Z })
		end
	end
	if #flames == 0 then
		return
	end
	const function count(x: number, z: number): number
		local found = 0
		for _, flame in flames do
			const dx, dz = flame.X - x, flame.Z - z
			if dx * dx + dz * dz <= FLAME_RANGE * FLAME_RANGE then
				found += 1
				if found >= FLAMES_MOST then
					break
				end
			end
		end
		return found
	end
	if grow then
		for _, item in items do
			item.Value *= 1 + FLAME_BONUS * count(item.X, item.Z)
		end
	end
	const root = State.Root.Position
	const here = count(root.X, root.Z)
	if here < FLAMES_MOST and (grow or here == 0) then
		const spot, most = BestSpot(flames, FLAME_RANGE)
		if spot and most > here and (spot.X - root.X) ^ 2 + (spot.Z - root.Z) ^ 2 > (FLAME_RANGE / 3 + 1) ^ 2 then
			add("flames", spot.X, spot.Z, FLAME_RANGE / 3, 0, 60, if heat then HEAT_VALUE else FLAME_VALUE)
		end
	end
end

--- Petals, bubbles, clouds and fuzz bombs
const function flying(
	context: Types.Context,
	field: string,
	near: { Near },
	add: (any, number, number, number, number, number, number) -> Core.PlanItem
)
	const now = os.clock()
	const config: any = Config.Values
	const origin, range = context.Origin, context.Range

	const petal_quest = Quests.Petals
	const bucket = if config.petals or petal_quest then Items.Field[field] else nil
	const petals: any = if bucket then bucket.Petal else {}
	for pos, data in petals do
		const color = if data.Color then string.lower(data.Color) else nil
		if color and not petal_quest and not config[`petals_{color}`] or not CheckRange(pos, origin, range) then
			continue
		end
		const prio = if color then config[`petals_{color}_prio`] else nil
		const value = (if petal_quest then PETAL_QUEST else PETAL_VALUE)
			+ (if type(prio) == "number" then prio * LOB_PRIORITY else 0)
		add(pos, pos.X, pos.Z, PETAL_RADIUS, 0, data.End - now, value * weight("petals"))
		table.insert(near, { ID = pos, X = pos.X, Z = pos.Z, Range = PETAL_RADIUS, Bucket = petals, Key = pos })
	end

	const popping = config.pop_star and (GetBuffInfo("Pop Star Aura") or GetBuffInfo("Tidal Surge")) ~= nil
	if next(Items.Bubble) ~= nil and (config.bubbles or Wants.Bubbles or popping) then
		const value = (if popping or Wants.Bubbles then BUBBLE_STAR else BUBBLE_VALUE) * weight("bubbles")
		for id, data in Items.Bubble do
			const pos = data.Position
			if GetField(pos, data, Items.Bubble, id) == field and CheckRange(pos, origin, range) then
				add(data, pos.X, pos.Z, BUBBLE_RADIUS, 0, data.End - now, value)
				table.insert(
					near,
					{ ID = data, X = pos.X, Z = pos.Z, Range = BUBBLE_RADIUS, Bucket = Items.Bubble, Key = id }
				)
			end
		end
	end

	if Manager.EnabledTasks.clouds and next(Items.Cloud) ~= nil and not under_cloud() then
		for id, data in Items.Cloud do
			const pos = data.Plane.Position
			if GetField(pos, data, Items.Cloud, id) == field and CheckRange(pos, origin, range) then
				--it takes a moment until the boost is there
				add(data, pos.X, pos.Z, CLOUD_RADIUS, CLOUD_WAIT, 60, CLOUD_VALUE * weight("clouds"))
			end
		end
	end

	if Manager.EnabledTasks.fuzz_bombs and next(Items.Fuzzbomb) ~= nil then
		for id, data in Items.Fuzzbomb do
			const pos = data.Plane.Position
			if GetField(pos, data, Items.Fuzzbomb, id) == field and CheckRange(pos, origin, range) then
				add(data, pos.X, pos.Z, FUZZ_RADIUS, 0, 60, FUZZ_VALUE * weight("fuzz_bombs"))
				table.insert(
					near,
					{ ID = data, X = pos.X, Z = pos.Z, Range = FUZZ_RADIUS + 0.2, Bucket = Items.Fuzzbomb, Key = id }
				)
			end
		end
	end
end

--- Everything worth walking to, how many of each group of targets are open, and what a complete group is worth.
--- `late` is how much later the server sees the player. The tokens are given to `near` to pick them up on the way.
const function Collect(
	context: Types.Context,
	field: string,
	wanted: Wanted,
	late: number,
	near: { Near }
): ({ Core.PlanItem }, { [any]: number }, number)
	const now = os.clock()
	const items: { Core.PlanItem } = {}
	const open: { [any]: number } = {}
	const origin, range = context.Origin, context.Range
	const root = State.Root.Position
	local group_value = GROUP_VALUE

	local kind = "tokens"
	const function add(id: any, x: number, z: number, radius: number, from: number, to: number, value: number)
		const item: Core.PlanItem =
			{ ID = id, X = x, Z = z, Radius = radius, From = from, To = to, Hold = 0, Value = value, Kind = kind }
		table.insert(items, item)
		return item
	end

	const star = buff("Scorching Star Aura") ~= nil
	const moment: Value.TokenMoment = {
		Buff = buff,
		StarWaits = StateConfig.scorching and Items.Scorching ~= nil and not star,
		Star = star,
	}

	--every ability token comes along with a Token Link, three targets or a shot
	local linked = 0
	const bucket = if wanted.Tokens then Items.Field[field] else nil
	if bucket then
		--`everywhere`: also outside of the range around a bloom
		const function token(id: number, pos: Vector3, value: number, ability: boolean, everywhere: boolean?)
			const data = Items.TokensIdMap[id]
			const left = if data then data.End - now else 60
			if ability and left > 0.5 then
				linked += value * LINK_SHARE
			end
			if not context.IgnoreHeight and math.abs(pos.Y - root.Y) > MORE_HEIGHT then
				return
			end
			if (context.XFlame or not everywhere) and not CheckRange(pos, origin, range) then
				return
			end
			table.insert(near, { ID = id, X = pos.X, Z = pos.Z, Range = PICK_UP })
			add(id, pos.X, pos.Z, TOKEN_RADIUS, 0, left - late, value)
		end
		const function name_of(id: number): string?
			const data = Items.TokensIdMap[id]
			return if data then data.Name else nil
		end

		const chosen, plain = weight("prio_token"), weight("token")
		for id, pos in bucket.PriorityToken do
			const name = name_of(id)
			if bucket.Sticker[id] then
				token(id, pos :: Vector3, STICKER_VALUE * chosen, false, true)
			elseif bucket.ItemToken[id] then
				token(id, pos :: Vector3, CHOSEN_LOOT * chosen, false, true)
			else
				const quest = if name and Items.TaskPrioTokens[name] then QUEST_TOKEN else 0
				token(id, pos :: Vector3, (Value.Ability(name, moment) * CHOSEN + quest) * chosen, true, true)
			end
		end
		for id, data in bucket.BuffToken do
			const info: any = data
			if info.Name == "Precision" then
				--three targets come from it
				const worth = if wanted.Targets then TARGET_VALUE * 2 + GROUP_VALUE else Value.Other
				const more = if wanted.Targets and Red.NeedsPrecision() then PRECISION_VALUE else 0
				token(id, info.Pos, (worth + more) * chosen, true, true)
			else
				token(id, info.Pos, Value.Ability(info.Name, moment) * plain, true)
			end
		end
		for id, pos in bucket.Token do
			token(id, pos :: Vector3, Value.Ability(name_of(id), moment) * plain, bucket.ItemToken[id] == nil)
		end
		if StateConfig.honey_tokens or Wants.Honey then
			for id, pos in bucket.TreatToken do
				token(id, pos :: Vector3, (if Wants.Honey then 1 else HONEY_VALUE) * plain, false)
			end
		end
		const link = weight("token_link")
		for id, pos in bucket.TokenLink do
			token(id, pos :: Vector3, (Value.Other + linked) * link, false, true)
		end
	end

	kind = "targets"
	if wanted.Targets then
		const precise = weight("precise")
		const stay = Targets.Confirm.Stay()
		group_value = (GROUP_VALUE + linked + (if Red.NeedsPrecision() then PRECISION_VALUE else 0)) * precise
		const convert = StateConfig.convert_precise_stand
			and CoreStats.Pollen.Value / CoreStats.Capacity.Value * 100 >= StateConfig.convert_precise_stand_at
		for id, target in Items.Precise do
			if target.Field ~= field then
				continue
			end
			const pos, left = target.Position, target.End - now - late
			if target.Touched then
				--the shot comes a moment after it is too late to touch it
				const shot = left + SHOT_SECONDS
				if shot > 0 and (linked > 1 or convert) then
					const item = add(
						`shot {id}`,
						pos.X,
						pos.Z,
						TARGET_RADIUS,
						shot + LATE,
						math.max(shot - EARLY, 0.02),
						(SHOT_VALUE + linked + (if convert then CONVERT_VALUE else 0)) * precise
					)
					item.Either = Items.PreciseGroup[id]
				end
				continue
			elseif Targets.Confirm.Waiting(id, now) then
				continue
			end
			const group = Items.PreciseGroup[id] or 0
			open[group] = (open[group] or 0) + 1
			if context.XFlame and not CheckRange(pos, origin, range) then
				continue
			end
			const item = add(id, pos.X, pos.Z, TARGET_RADIUS, 0, left, TARGET_VALUE * precise)
			item.Group = group
			item.Hold = math.max(stay - (now - (Stood[id] or now)), 0)
		end
	end

	const delay = Targets.Confirm.Delay()
	kind = "stars"
	if StateConfig.showers or Wants.Showers then
		const value = (Value.Ability("Inspire", moment) + STAR_EXTRA) * weight("showers")
		for pos, star_data in Items.Shower do
			const down = star_data.Start + STAR_SECONDS - delay - now
			if down > 0 and GetField(pos, star_data, Items.Shower, pos) == field and CheckRange(pos, origin, range) then
				add(pos, pos.X, pos.Z, STAR_RADIUS, down + LATE, math.max(down - EARLY, 0.02), value)
			end
		end
	end

	const function nut(pos: Vector3, data: any, from: any, early: number, value: number)
		const down = data.End - delay - now
		if
			down > 0
			and GetField(pos, data, from, pos) == field
			and (value >= COMBO_VALUE or not context.XFlame or CheckRange(pos, origin, range))
		then
			const radius = if data.First then FIRST_RADIUS else NUT_RADIUS
			add(pos, pos.X, pos.Z, radius, down + LATE, math.max(down - early, 0.02), value)
		end
	end
	kind = "coconuts"
	if Coconuts.Wanted() then
		const value = (if Coconuts.Converts() then NUT_FULL else NUT_VALUE) * weight("coconuts")
		for pos, data in Items.Coconut do
			nut(pos, data, Items.Coconut, math.max(data.End - data.Start - NUT_SECONDS, EARLY), value)
		end
	end
	if Coconuts.ComboWanted() then
		for pos, data in Items.ComboCoconut do
			nut(pos, data, Items.ComboCoconut, EARLY, COMBO_VALUE)
		end
	end

	kind = "stars"
	const guide, left = Hint()
	if guide and FindField(guide) == field and CheckRange(guide, origin, range) then
		const dx, dz = guide.X - root.X, guide.Z - root.Z
		if dx * dx + dz * dz > GUIDE_RADIUS * GUIDE_RADIUS then
			add(guide, guide.X, guide.Z, GUIDE_RADIUS - 1, 0, left, GUIDE_VALUE * weight("showers"))
		end
	end

	kind = "lobs"
	if wanted.Lobs and next(Items.Lob) ~= nil and not Lobs.Luck.Paused(now) then
		const config: any = Config.Values
		for id, data in Items.Lob do
			const key = LobsCore.Key(data.Name)
			const quest = WantsList.Lob(data.Name)
			if not quest and not (config.lobs and config[key]) then
				Items.Lob[id] = nil
				continue
			elseif GetField(data.Pos, data, Items.Lob, id) ~= field then
				continue
			end
			const prio = config[`{key}_prio`]
			const value = LOB_VALUE
				+ (if type(prio) == "number" then prio else 1) * LOB_PRIORITY
				+ (if quest then LOB_QUEST else 0)
			--one that has to bounce is left alone until the last time it comes down
			const all = data.Landings
			for i, landing in all do
				const down = landing.At - delay - now
				if
					down > 0
					and (not Wants.LobBounces or i == #all)
					and CheckRange(Vector3.new(landing.X, root.Y, landing.Z), origin, range)
				then
					const item = add(
						id,
						landing.X,
						landing.Z,
						LOB_RADIUS,
						down + LOB_LATE,
						math.max(down - LOB_EARLY, 0.02),
						value * weight("lobs")
					)
					item.Either = `lob {id}`
				end
			end
		end
	end

	kind = "petals, bubbles and clouds"
	if wanted.Rest then
		flying(context, field, near, add)
	end

	kind = "flames"
	if wanted.Rest and next(Items.Flame) ~= nil then
		const _, size = GetBuffInfo("Scorching Star Aura")
		const full = StateConfig.scorching_score ~= 0 and (size or 0) >= StateConfig.scorching_score
		const grow = star and StateConfig.scorching and not full
		const warm = GetBuffInfo("Flame Heat")
		const heat = Wants.Flames == true
			or StateConfig.flames and not (warm and workspace:GetServerTimeNow() - warm <= HEAT_SECONDS)
		if grow or heat then
			near_flames(context, field, items, add, grow, heat)
		end
	end
	if origin and range and not context.XFlame then
		const limit = range * range
		for i = #items, 1, -1 do
			const item = items[i]
			if (item.X - origin.X) ^ 2 + (item.Z - origin.Z) ^ 2 > limit then
				item.Value *= OUTSIDE
				if item.Value < LEAST_OUTSIDE then
					table.remove(items, i)
				end
			end
		end
		if (root.X - origin.X) ^ 2 + (root.Z - origin.Z) ^ 2 > limit then
			add("origin", origin.X, origin.Z, range * 0.7, 0, 60, RETURN_VALUE)
		end
	end
	return items, open, group_value
end

return { Stood = Stood, Collect = Collect, TargetRadius = TARGET_RADIUS }
