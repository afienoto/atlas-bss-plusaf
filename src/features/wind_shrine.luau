const Types = require("@s/types")
const StateConfig = require("@s/core/config").State

const State = require("@s/state")
const Context = State.Context

const Remotes = require("@s/remotes")
const WaitWhile = require("@s/services").WaitWhile
const FormatNum = require("@s/utils/format").FormatNum

--- What a quest wants donated, goes before the choice of the player
local request: { Item: string, Amount: number }?

const function normalize(name: string): string
	return (string.gsub(string.lower(name), "%s", ""))
end

const function FindItem(): (Types.EggTypeName?, string?)
	const wanted = normalize(StateConfig.windshrine_item)

	for name, item in Remotes.EggTypes do
		if
			item.DonatableToWindShrine
			and (
				normalize(name) == wanted
				or normalize(item.DisplayName) == wanted
				or normalize(item.PluralDisplayName) == wanted
			)
		then
			return name, item.DisplayName
		end
	end

	return nil, nil
end

--- The item to donate now, its shown name and how many
const function choice(): (Types.EggTypeName?, string?, number)
	const wanted = request
	const quest_item = if wanted then (Remotes.EggTypes :: any)[wanted.Item] else nil
	if wanted and quest_item then
		return wanted.Item :: any, quest_item.DisplayName, wanted.Amount
	end
	const item, display_name = FindItem()
	return item, display_name, math.floor(StateConfig.windshrine_amount)
end

const function Request(item: string?, amount: number?)
	request = if item and amount and amount >= 1 then { Item = item, Amount = amount } else nil
end

const function time_left(data: Types.ClientStatCache): number
	const last = data.SystemTimes.WindShrine
	return if last then math.max(3600 - (workspace:GetServerTimeNow() - last), 0) else 0
end

const function GetCooldown(data: Types.ClientStatCache): number
	const remaining = time_left(data)
	if remaining > 0 then
		return remaining
	end

	const item, _, amount = choice()

	const can_donate = item and amount >= 1 and (data.Eggs[item] or 0) >= amount
	return if can_donate then 0 else 30
end

const function Donate(): boolean
	const item, display_name, amount = choice()

	const console = assert(State.Console)
	console.Status(nil, `Donating {amount}x {display_name} to Wind Shrine`)

	Remotes.Event.WindShrineDonation(assert(item), amount)
	Remotes.Event.WindShrineTrigger()

	return WaitWhile(function()
		return not Context.Cancelled and time_left(Remotes.Cache()) <= 0
	end, 4) and not Context.Cancelled
end

const function CheckFavour()
	const shrine = Remotes.Cache().WindShrine
	const notify = assert(State.Notify)
	notify("Wind Shrine", `Favour: {FormatNum(if shrine then shrine.WindyFavor or 0 else 0)}`)
end

return {
	FindItem = FindItem,
	Request = Request,
	GetCooldown = GetCooldown,
	Donate = Donate,
	CheckFavour = CheckFavour,
}
