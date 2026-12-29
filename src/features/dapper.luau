-- What Dapper Bear sells now.
const State = require("@s/state")
const Remotes = require("@s/remotes")
const Format = require("@s/utils/format")
const Core = require("@s/features/dapper_core")
const GameModule = require("@s/features/beesmas/game_module")
const ReplicatedStorage = require("@s/services").ReplicatedStorage

const function find(parent: Instance?, name: string): Instance?
	return if parent then parent:FindFirstChild(name) else nil
end

const Shop = GameModule(find(ReplicatedStorage:FindFirstChild("ShopTools"), "CyclingShopTools"))
const Types = GameModule(find(ReplicatedStorage:FindFirstChild("Beequips"), "BeequipTypes"))

const function Offers(): { Core.Offer }
	const ok, cache = pcall(function()
		return Shop.GetCache()
	end)
	return if ok and type(cache) == "table" then Core.Offers(cache :: any) else {}
end

--- Every beequip there is, for the list to choose from
const function Names(): { [string]: boolean? }
	const names: { [string]: boolean? } = {}
	pcall(function()
		for name in Types.GetTypes() do
			names[name] = true
		end
	end)
	return names
end

const function CostText(cost: { Core.Pack }): string
	const parts = {}
	for _, part in cost do
		const info = if part.Type then Remotes.EggTypes[part.Type] else nil
		const name = if part.Category == "Honey" then "Honey" else if info then info.DisplayName else part.Type
		table.insert(parts, `{Format.FormatNum(part.Amount or 1)} {name or "?"}`)
	end
	return table.concat(parts, ", ")
end

const function Show()
	const lines = {}
	for i, offer in Offers() do
		lines[i] = `{offer.Beequip}: {CostText(offer.Cost)}`
	end
	const notify = assert(State.Notify)
	notify(
		"Dapper Bear's Shop",
		if #lines > 0 then table.concat(lines, "\n") else "No beequips for sale, or the game did not send them yet",
		{ Type = "info", Duration = 12 }
	)
end

return { Offers = Offers, Names = Names, Show = Show }
