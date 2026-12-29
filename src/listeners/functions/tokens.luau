const Handler = require("@s/remotes/handler")
const Types = require("@s/types")
const StateConfig = require("@s/core/config").State

const StateQuests = require("@s/features/quests").State
const Core = require("@s/listeners/functions/tokens_core")
const State = require("@s/state")
const Context = State.Context
const Manager = require("@s/core/manager")

const FindField = require("@s/movement/field").Find
const CheckRange = require("@s/tasks/farm/check_range")

const StateHooks = require("@s/listeners/state")
const Hooks = StateHooks.List
const Items = StateHooks.Items

const Fields = Items.Field
const TokensIdMap = Items.TokensIdMap

const clock = os.clock

const icon_id_cache: {
	[string]: number | false,
} = {}

const buff_tokens: { read [string]: string? } = {
	["rbxassetid://1629649299"] = "Focus",
	["rbxassetid://1472256444"] = "Baby Love",
	["rbxassetid://4097473201"] = "Dark Heat",
	["http://www.roblox.com/asset/?id=253828517"] = "Melody",
	["http://www.roblox.com/asset/?id=4528208186"] = "Flame Fuel",
	["rbxassetid://8173559749"] = "Precision",
	["rbxassetid://1442859163"] = "Red Boost",
	["rbxassetid://1442863423"] = "Blue Boost",
}

const Events = require("@s/remotes").Events
const func = Handler(Events.CollectibleEvent.OnClientEvent)
local original: (...unknown) -> ...unknown

const function on_event(name: string, t: unknown): ...unknown
	if name == "Spawn" then
		const data = t :: Types.TokenSpawnData
		const dur, pos, id, icon = data.Dur, data.Pos, data.ID, data.Icon
		const rainbow = data.Rainbow

		if not dur or not pos or not id or not icon then
			return original(name, data)
		end

		const field = FindField(pos) or "None"
		const field_bucket = Fields[field]

		if field_bucket then
			local asset_id = icon_id_cache[icon]
			if asset_id == nil then
				asset_id = Core.AssetId(icon) or false
				icon_id_cache[icon] = asset_id
			end

			if asset_id == Core.ICONS["Festive Gift"] then
				Items.FestiveGift[id] = pos
			end

			local bucket1: Types.TokenBucket
			local bucket2: Types.TokenBucket?

			if icon == "rbxassetid://1472135114" or icon == "rbxassetid://2028574353" then
				const target_bucket = field_bucket.TreatToken
				target_bucket[id] = pos
				bucket1 = target_bucket
			elseif icon == "rbxassetid://1629547638" then
				const target_bucket = field_bucket.TokenLink
				target_bucket[id] = pos
				bucket1 = target_bucket
			else
				const buff_name = buff_tokens[icon]
				if
					asset_id
					and (
						Core.IsPriority(StateConfig.priority_tokens, asset_id)
						or StateQuests.RageTokens and asset_id == Core.ICONS.Rage
					)
				then
					const prio_bucket = field_bucket.PriorityToken
					prio_bucket[id] = pos
					bucket1 = prio_bucket
				elseif buff_name then
					const target_bucket = field_bucket.BuffToken
					target_bucket[id] = { Pos = pos, Name = buff_name }
					bucket1 = target_bucket
				else
					if rainbow then
						const prio_bucket = field_bucket.PriorityToken
						const loot_bucket = field_bucket.PriorityTokenLoot
						prio_bucket[id] = pos
						loot_bucket[id] = pos
						bucket1 = prio_bucket
						bucket2 = loot_bucket
					else
						const token_bucket = field_bucket.Token
						token_bucket[id] = pos
						bucket1 = token_bucket
					end
				end
			end

			TokensIdMap[id] = {
				End = clock() + dur,
				Bucket1 = bucket1,
				Bucket2 = bucket2,
			}

			-- stop walking to a random flower when there is a token to collect
			const t2 = State.Task2
			if
				t2
				and t2.Name == "flower"
				and field == State.FieldName
				and (bucket1 ~= field_bucket.TreatToken or StateConfig.honey_tokens)
				and not StateConfig.balloons
				and not StateConfig.marks
				and CheckRange(pos, Context.Origin, Context.Range)
			then
				Manager.CancelTask2("token")
			end
		end

		if not StateConfig.hide_tokens or StateConfig.hide_honey_tokens and icon ~= "rbxassetid://1472135114" then
			return original(name, data)
		end
	elseif name == "Collect" then
		const data = t :: Types.TokenCollectData
		const id = data.ID
		const token = TokensIdMap[id]

		Items.FestiveGift[id] = nil
		if token then
			TokensIdMap[id] = nil
			token.Bucket1[id] = nil

			const bucket2 = token.Bucket2
			if bucket2 then
				bucket2[id] = nil
			end
		end
	end

	if name ~= "Spawn" then
		return original(name, t)
	end
end

if func then
	original = hookfunction(func, newcclosure(on_event))
	Hooks[func] = true
end
return true
