const Types = require("@s/types")
const Manager = require("@s/core/manager")
const State = require("@s/state")

const Config = require("@s/core/config")
const StateConfig = Config.State

const Quests = require("@s/features/quests")
const StateQuests = Quests.State
const Rank = require("@s/plus/quests_core").Rank
const QuestTasks = StateQuests.Tasks

const Field = require("@s/movement/field")
const FieldNames = Field.FieldNames

const Items = require("@s/listeners/state").Items
const Remotes = require("@s/plus/remotes")
const Errands = require("@s/plus/errands")
const IsMobReady = Remotes.IsMobReady
const Cache = Remotes.Cache
const Equip = require("@s/features/equipment").Equip
const CanSwitchTo = require("@s/plus/tool_shops").CanSwitchTo
const PetalFields = require("@s/utils/constants/petal_fields")

const field_fallbacks: { [string]: { string }? } = {
	["Stump Field"] = { "Pine Tree Forest", "Bamboo Field" },
	["Coconut Field"] = { "Spider Field" },
}

const function field_available(field: string): boolean
	return FieldNames[field] == true
		and (field ~= "Stump Field" or not IsMobReady("StumpSnail"))
		and (field ~= "Coconut Field" or not IsMobReady("CoconutCrab"))
		and (field ~= "Mountain Top Field" or not Items.Mondo)
end

const function find_available(list: { string }?): string?
	if list then
		for _, field in list do
			if field_available(field) then
				return field
			end
		end
	end

	return nil
end

const function get_best_field(color: string): string?
	local field: string
	local list: { string }

	if color == "Blue" then
		field, list = StateConfig.quest_best_blue_field, Field.ListBlue()
	elseif color == "Red" then
		field, list = StateConfig.quest_best_red_field, Field.ListRed()
	elseif color == "White" then
		field, list = StateConfig.quest_best_white_field, Field.ListWhite()
	else
		return nil
	end

	if not FieldNames[field] then
		--on Auto the field that is farmed anyway comes first, then no quest of its color needs a walk
		const own = StateConfig.field
		field = if Field.FieldColors[own] == color and field_available(own) then own else list[#list]
	end

	if not field then
		return nil
	end

	return if field_available(field) then field else find_available(field_fallbacks[field])
end

const function get_quest_field(quest: Types.QuestData): string?
	const field = quest.Field
	if field then
		return if field_available(field) then field else nil
	end

	const color = quest.Color
	if not color then
		return nil
	end

	if quest.Type ~= "Petals" then
		return get_best_field(color)
	end

	return if color == "Any" then StateConfig.field else find_available(PetalFields[color])
end

const function get_target(quest: Types.QuestData): string
	if quest.Type == "Duped" then
		return "duped tokens"
	elseif quest.Type == "Goo" then
		return "goo"
	end

	const name = if quest.Type == "Petals" then "petals" else "pollen"
	return if quest.Color then `{string.lower(quest.Color)} {name}` else name
end

const TOOL_RETRY_SECONDS = 300
--- The tool to go back to when no quest needs another one
local own_tool: string?
local tool_retry_at = 0

--- Returns false when the tool is not in hand, so the quest would not progress
const function use_tool(tool: string): boolean
	const equipped = Cache().EquippedCollector
	if equipped == tool then
		return true
	elseif os.clock() < tool_retry_at or not equipped or not CanSwitchTo(equipped) then
		return false
	end

	Equip(tool)
	if Cache().EquippedCollector == tool then
		own_tool = own_tool or equipped
		return true
	end

	if not State.Context.Cancelled then
		tool_retry_at = os.clock() + TOOL_RETRY_SECONDS
	end
	return false
end

const function restore_tool()
	const tool = own_tool
	if not tool or os.clock() < tool_retry_at then
		return
	end

	if Cache().EquippedCollector ~= tool then
		Equip(tool)
	end
	if Cache().EquippedCollector == tool then
		own_tool = nil
	else
		tool_retry_at = os.clock() + TOOL_RETRY_SECONDS
	end
end

const function get_works(): { Types.QuestWork }
	const works: { Types.QuestWork } = {}
	for i, quest in StateQuests.List do
		const field = get_quest_field(quest)
		if field then
			table.insert(works, {
				Index = i,
				Field = field,
				--petals only drop in some fields of their color
				Color = if quest.Type ~= "Petals" and not quest.Field then quest.Color else nil,
				Tool = quest.Tool,
				Score = Quests.Score(quest),
				Amount = quest.Amount or math.huge,
				Current = Quests.IsCurrent(quest),
			})
		end
	end
	return works
end

const function color_of(field: string): string?
	return Field.FieldColors[field]
end

const FlowersToggle = require("@s/listeners/events/flowers")
const Wants = require("@s/plus/quest_wants").Now
local wanted_leaves: boolean?

Manager.Add("quests", function(context)
	Quests.Refresh()
	if Wants.Leaves ~= wanted_leaves then
		wanted_leaves = Wants.Leaves
		FlowersToggle()
	end
	table.clear(QuestTasks)

	const away = Errands.QuestFields()
	for _, spot in Rank(get_works(), color_of) do
		const field = spot.Field
		const quest = StateQuests.List[spot.Leader]
		--quests of other fields wait for the next trip. Duped tokens are gone by then.
		if not away and field ~= StateConfig.field and quest.Type ~= "Duped" then
			continue
		elseif field == StateConfig.field then
			Errands.Home()
		end

		if spot.Tool then
			if not use_tool(spot.Tool) then
				if context.Cancelled then
					return false
				end
				continue
			end
		else
			restore_tool()
			if context.Cancelled then
				return false
			end
		end

		Field.Farm(field)

		for _, index in spot.Matched do
			const kind = StateQuests.List[index].Type
			if kind == "Duped" then
				QuestTasks.DupedTokens = true
			elseif kind == "Petals" then
				QuestTasks.Petals = true
				QuestTasks.Blooms = StateConfig.quest_near_blooms or nil
			elseif kind == "Goo" and StateConfig.quest_goo_method == "Gumdrops" then
				context.Gumdrops = true
				Manager.EnabledTasks.materials = true
			end
		end

		StateQuests.Current = quest
		const others = #spot.Matched - 1
		const more = if others > 0 then ` and {others} more` else ""
		const console = assert(State.Console)
		console.Status(true, `Auto Quest: Collecting {get_target(quest)} in {field} ({quest.Title}{more})`)
		return "farm"
	end

	Errands.Home()
	StateQuests.Current = nil
	restore_tool()
	return not context.Cancelled
end)

Config.OnChange("quest_ants", FlowersToggle)
FlowersToggle()

const BloomsToggle = require("@s/listeners/hooks/blooms")
Config.OnChange("quest_near_blooms", BloomsToggle)
BloomsToggle()

const function refresh()
	Quests.Reset()
	Manager.Cancel("quests", StateConfig.quest_enabled, State.Task1, "Cancelled", true)
end

for _, name in
	{
		"quest_enabled",
		"quest_all_npcs",
		"quest_stickbug",
		"quest_anywhere",
		"quest_rage_tokens",
		"quest_best_blue_field",
		"quest_best_red_field",
		"quest_best_white_field",
		"quest_goo_method",
		"quest_tools",
		"quest_xmas",
		"quest_xmas_prio",
		"quest_pollen",
		"quest_goo",
		"quest_petals",
	}
do
	Config.OnChange(name, refresh)
end

refresh()
return nil
