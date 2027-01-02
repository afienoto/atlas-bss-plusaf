-- The beequips of the player: what each one is worth, which ones to wear, and wearing them. All of it is free and can
-- be undone.
const Types = require("@s/types")
const Services = require("@s/services")
const Remotes = require("@s/plus/remotes")
const StateConfig = require("@s/core/config").State
const GameModule = require("@s/plus/beesmas/game_module")
const Hive = require("@s/plus/hive")
const Goals = require("@s/plus/constants/hive_goals")
const Combos = require("@s/plus/beesmas/combos")
const Value = require("@s/plus/beesmas/combo_value")
const Core = require("@s/plus/beequips_core")
const HttpService, ReplicatedStorage = Services.HttpService, Services.ReplicatedStorage

const function find(parent: Instance?, name: string): Instance?
	return if parent then parent:FindFirstChild(name) else nil
end

const folder = ReplicatedStorage:FindFirstChild("Beequips")
const Files = GameModule(find(folder, "BeequipFile"))
const Kinds = GameModule(find(folder, "BeequipTypes"))
const Stats = GameModule(find(ReplicatedStorage:FindFirstChild("BeeStats"), "BeeStatMods"))
const StatModifiers = GameModule(ReplicatedStorage:FindFirstChild("StatModifiers"))

const BACKUP_PATH = "atlas/_beequips.json"
--- Everything outside of the case. An inbox has to be emptied by the player
const PLACES = { "Storage", "Permanents" }
--- A kind that guides of the color name is a bit better than its numbers say
const GUIDE_BONUS = 0.004
--- How well a bee fits: what guides say first, and never one that the Hive Maker may change
const GUIDE_BEE, SPARE_BEE, MYTHIC_BEE, GIFTED_BEE = 10, -8, -2, 0.5
--- Times to look whether the server did it, and the time between them
const LOOKS, LOOK_SECONDS = 6, 0.35

export type JudgedBeequip = Types.OwnBeequip & { File: any, Text: string }
export type BeequipLook = {
	Items: { Types.JudgedBeequip },
	Plan: Types.WearPlan,
	Steps: { Types.WearStep },
	--- Why it can't be done
	Reason: string?,
	CaseSize: number,
	--- Beequips that wait in the inbox
	Inbox: number,
}

const function key_of(ids: any): string
	return if type(ids) == "table" then table.concat(ids, ":") else ""
end

const function bee_at(slot: number): any
	const column = (Remotes.Cache() :: any).Honeycomb[`x{slot // 100}`]
	return if type(column) == "table" then column[`y{slot % 100}`] else nil
end

const function number_of(value: any, otherwise: number): number
	return if type(value) == "number" then value else otherwise
end

--- What the game says about a bonus
const function bonus_text(bonus: any, of_bee: boolean?): string?
	const plain = table.clone(bonus)
	--else it also says how much of it is from wax
	plain.FromUpgrade = nil
	const ok, text = pcall(function()
		return if of_bee
			then (Stats.GetTypes()[plain.Stat].Desc(plain))
			else StatModifiers.Description(plain, nil, 10000)
	end)
	return if ok and type(text) == "string" and text ~= "" then text else nil
end

const known: { [string]: { Score: number, Text: string } } = {}

--- What a beequip is worth for this hive and what it gives in words
const function judge(file: any, color: string, bees: number): (number, string)
	const look = `{key_of(file.IDs)} {file.S} {file.UC} {color} {StateConfig.field}`
	const before = known[look]
	if before then
		return before.Score, before.Text
	end
	Files.FromData(file)
	const mods, bonuses, abilities = Files.GenerateModifiers(file)
	const names = {}
	for i, ability in abilities or {} do
		names[i] = tostring(ability[1])
	end
	local score = Value.Score({ HiveBonus = bonuses or {} }, {
		Color = color,
		Field = StateConfig.field,
		Bees = bees,
		Slots = 1,
		Now = Combos.StatNow,
	})
	const kinds = Stats.GetTypes()
	score += Core.OwnScore(mods or {}, names, color, bees, function(stat)
		return if kinds[stat] then kinds[stat].Op else nil
	end)
	const guide = Goals.Guides[color]
	for _, entry in if guide then guide.Beequips else {} do
		if entry.Name == file.T then
			score += GUIDE_BONUS
		end
	end

	const parts = {}
	for _, name in names do
		table.insert(parts, `{name} token`)
	end
	const sorted = table.clone(bonuses or {})
	table.sort(sorted, function(a: any, b: any): boolean
		const function worth(bonus: any): number
			return Value.Score(
				{ HiveBonus = { bonus } },
				{ Color = color, Field = StateConfig.field, Bees = bees, Slots = 1 }
			)
		end
		return worth(a) > worth(b)
	end)
	for _, bonus in sorted do
		const text = if #parts < 2 then bonus_text(bonus) else nil
		if text then
			table.insert(parts, text)
		end
	end
	for _, mod in mods or {} do
		const text = if #parts < 2 then bonus_text(mod, true) else nil
		if text then
			table.insert(parts, `{text} for the bee`)
		end
	end
	const text = table.concat(parts, ", ")
	known[look] = { Score = score, Text = text }
	return score, text
end

--- Asks the server for the beequips and the bees, the copy of the game is a minute old at times
const function Refresh()
	for _, path in { "Beequips", "Honeycomb" } do
		const fresh = Remotes.Event.RetrievePlayerStat(path)
		if type(fresh) == "table" and next(fresh) then
			Remotes.SetCache(path, fresh)
		end
	end
end

--- Every beequip, the one of a bee is in the file of the bee
const function read_items(color: string, bees: number): { Types.JudgedBeequip }
	const own: any = (Remotes.Cache() :: any).Beequips
	const items: { Types.JudgedBeequip } = {}
	const function add(file: any, ids: any, place: string, on: number?)
		const def = if type(file) == "table" and file.T then Kinds.Get(file.T) else nil
		if not def then
			return
		end
		const ok, score, text = pcall(judge, file, color, bees)
		table.insert(items, {
			Key = key_of(ids),
			Type = file.T,
			Place = place,
			On = on,
			Score = if ok then score else 0,
			Limit = if type(def.EquipLimit) == "number" then def.EquipLimit else nil,
			File = file,
			Text = if ok then text else "",
		})
	end
	for _, entry in if type(own) == "table" and type(own.Case) == "table" then own.Case else {} do
		if entry.File then
			add(entry.File, entry.IDs or entry.File.IDs, "Case")
		elseif entry.IDs and entry.BX and entry.BY then
			const slot = entry.BX * 100 + entry.BY
			const bee = bee_at(slot)
			for _, file in if bee and type(bee.Equips) == "table" then bee.Equips else {} do
				if key_of(file.IDs) == key_of(entry.IDs) then
					add(file, entry.IDs, "Case", slot)
				end
			end
		end
	end
	for _, place in PLACES do
		for _, file in if type(own) == "table" and type(own[place]) == "table" then own[place] else {} do
			add(file, file.IDs, place)
		end
	end
	return items
end

const allowed: { [string]: boolean } = {}
--- Whether the game lets this bee wear that kind. The same bees are asked about again and again, so it is kept
const function may_wear(kind: string, bee: any, slot: number): boolean
	const question = `{kind} {bee.Type} {bee.Level} {bee.Gifted} {bee.Mutated}`
	local answer = allowed[question]
	if answer == nil then
		const ok, result = pcall(Kinds.CheckReqs, Kinds.Get(kind), bee_at(slot))
		answer = ok and not not result
		allowed[question] = answer
	end
	return answer
end

--- `wear` is what should be worn, nil for the best
const function Look(wear: { { Item: Types.OwnBeequip, On: number } }?): BeequipLook?
	const own: any = (Remotes.Cache() :: any).Beequips
	if not Files or not Kinds or not Stats or type(own) ~= "table" then
		return nil
	end
	const summary = Hive.Read()
	const color = if summary.Color == "Mixed" then "Red" else summary.Color
	const items = read_items(color, summary.Bees)
	const case_size = math.min(number_of(own.CaseSize, 0), 25)
	const storage = if type(own.Storage) == "table" then #own.Storage else 0

	const bees = Hive.List()
	const _, progress = Hive.CompareGoal(StateConfig.hive_goal, bees :: any)
	const spare: { [number]: boolean? } = {}
	for _, bee in progress.Surplus do
		spare[bee.X * 100 + bee.Y] = true
	end
	const slots: { number } = {}
	const by_slot: { [number]: any } = {}
	for i, bee in bees do
		slots[i] = bee.X * 100 + bee.Y
		by_slot[slots[i]] = bee
	end
	const guide = Goals.Guides[color]
	const function fits(item: Types.OwnBeequip, slot: number): number?
		const bee = by_slot[slot]
		if not may_wear(item.Type, bee, slot) then
			return nil
		end
		local rating = bee.Level / 100 + if bee.Gifted then GIFTED_BEE else 0
		rating += if bee.Rarity == "Mythic" then MYTHIC_BEE else 0
		rating += if spare[slot] then SPARE_BEE else 0
		for _, entry in if guide then guide.Beequips else {} do
			if entry.Name == item.Type and table.find(entry.On, bee.Type) then
				rating += GUIDE_BEE
			end
		end
		return rating
	end

	const plan = if wear
		then { Wear = wear, Off = {}, Gain = 0 }
		else Core.Choose(items :: any, case_size, slots, fits, StateConfig.bq_keep)
	const steps, reason =
		Core.Steps(plan.Wear, items :: any, case_size, math.max(number_of(own.StorageSize, 10) - storage, 0))
	return {
		Items = items,
		Plan = plan,
		Steps = steps or {},
		Reason = reason,
		CaseSize = case_size,
		Inbox = if type(own.Inbox) == "table" then #own.Inbox else 0,
	}
end

const function Describe(entry: { Item: Types.OwnBeequip, On: number }): string
	const def = Kinds.Get(entry.Item.Type)
	const name = def and def.DisplayName or entry.Item.Type
	const bee = bee_at(entry.On)
	const text = (entry.Item :: any).Text
	const where =
		`{if bee then `{bee.Type} {bee.Lvl or 1}` else "a bee"} (column {entry.On // 100}, row {entry.On % 100})`
	return `{name} on {where}{if text ~= "" then `: {text}` else ""}`
end

--- What would change, in words
const function Changes(look: BeequipLook): { string }
	const lines = {}
	for _, entry in look.Plan.Wear do
		if entry.Item.On ~= entry.On then
			table.insert(lines, Describe(entry))
		end
	end
	for _, item in look.Plan.Off do
		const def = Kinds.Get(item.Type)
		table.insert(lines, `{def and def.DisplayName or item.Type} comes off: {(item :: any).Text}`)
	end
	return lines
end

--- Remembers what is worn now, for putting it back
const function save(items: { Types.JudgedBeequip })
	const worn = {}
	for _, item in items do
		if item.On then
			table.insert(worn, { Key = item.Key, On = item.On })
		end
	end
	pcall(function()
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(BACKUP_PATH, HttpService:JSONEncode({ Worn = worn }))
	end)
end

--- What was worn before the last change. nil when nothing was changed.
const function Before(): BeequipLook?
	const ok, saved = pcall(function()
		return if isfile(BACKUP_PATH) then HttpService:JSONDecode(readfile(BACKUP_PATH)) else nil
	end)
	const now = Look()
	if not ok or type(saved) ~= "table" or type(saved.Worn) ~= "table" or not now then
		return nil
	end
	const wear: { { Item: Types.OwnBeequip, On: number } } = {}
	for _, entry in saved.Worn do
		for _, item in now.Items do
			if item.Key == entry.Key and type(entry.On) == "number" and bee_at(entry.On) then
				table.insert(wear, { Item = item, On = entry.On })
			end
		end
	end
	return Look(wear)
end

const function is_done(step: Types.WearStep): boolean
	const own: any = (Remotes.Cache() :: any).Beequips
	for _, entry in own.Case or {} do
		if key_of(entry.IDs or entry.File and entry.File.IDs) == step.Item.Key then
			const on = if entry.BX and entry.BY then entry.BX * 100 + entry.BY else nil
			if step.Do == "Equip" then
				return on == step.On
			elseif step.Do == "Unequip" then
				return on == nil
			end
			return step.Do == "MoveToCase"
		end
	end
	return step.Do == "Store"
end

--- Does all steps and looks after each of them whether the server did it. Returns how many were done and why it ended.
const function Apply(look: BeequipLook, remember: boolean, stop: () -> boolean): (number, string?)
	if remember then
		save(look.Items)
	end
	const ids: { [string]: any } = {}
	for _, item in look.Items do
		ids[item.Key] = item.File.IDs
	end
	for i, step in look.Steps do
		if stop() then
			return i - 1, "stopped"
		end
		const data: any = { BeequipIDs = ids[step.Item.Key] }
		if step.On then
			data.X, data.Y = step.On // 100, step.On % 100
		end
		const _, why = Remotes.Event.BeequipEvent(step.Do, data)
		local done = false
		for _ = 1, LOOKS do
			Refresh()
			done = is_done(step)
			if done then
				break
			end
			task.wait(LOOK_SECONDS)
		end
		if not done then
			return i - 1, if type(why) == "string" then why else `the game refused to move the {step.Item.Type}`
		end
	end
	return #look.Steps, nil
end

return {
	Refresh = Refresh,
	Look = Look,
	Changes = Changes,
	Before = Before,
	Apply = Apply,
	Worth = Core.Worth,
	Describe = Describe,
}
