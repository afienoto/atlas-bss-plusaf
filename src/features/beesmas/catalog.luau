const Types = require("@s/types")
const Remotes = require("@s/remotes")
const Services = require("@s/services")
const GameModule = require("@s/features/beesmas/game_module")
const StateConfig = require("@s/core/config").State
const Core = require("@s/features/beesmas/catalog_core")

type Price = { Category: string, Type: string?, Amount: number }

type Bundle = {
	Name: string,
	Tag: string,
	DisplayName: string,
	Limit: number?,
	Expiration: number?,
	--- Some bundles have a function here; those of the catalog have a list
	Cost: any,
}

const BundleTypes: any = GameModule(Services.ReplicatedStorage:FindFirstChild("BundleTypes"))

const function ids(): { string }
	return if BundleTypes then BundleTypes.XMAS_SORTED_LIST_26 or {} else {}
end

const function Offers(): { Types.CatalogOffer }
	const bought = Remotes.Cache().Totals.Bundles or {}
	const now = workspace:GetServerTimeNow()
	const offers: { Types.CatalogOffer } = {}

	for _, id in ids() do
		const bundle: Bundle? = BundleTypes.Get(id)
		if not bundle or type(bundle.Cost) ~= "table" or bundle.Expiration and bundle.Expiration <= now then
			continue
		end

		const cost: { [string]: number } = {}
		for _, item: Price in bundle.Cost do
			const currency = item.Type or item.Category
			cost[currency] = (cost[currency] or 0) + item.Amount
		end

		table.insert(offers, {
			ID = id,
			Name = bundle.DisplayName,
			Cost = cost,
			Limit = bundle.Limit,
			Bought = bought[bundle.Tag] or 0,
		})
	end
	return offers
end

--- Names for the dropdown, without what is already bought.
const function Names(): { [string]: boolean? }
	const names = {}
	for _, offer in Offers() do
		if not Core.SoldOut(offer) then
			names[offer.Name] = true
		end
	end
	return names
end

const function reserve(): { [string]: number? }
	return {
		Snowflake = StateConfig.catalog_keep_snowflakes,
		GingerbreadBear = StateConfig.catalog_keep_gingerbread,
	}
end

const function Next(): Types.CatalogOffer?
	return Core.Next(Offers(), StateConfig.catalog_items, Remotes.Cache().Eggs, reserve())
end

const function Total(): { [string]: number }
	return Core.Total(Offers(), StateConfig.catalog_items)
end

--- Buys one, like the button in the shop. Returns whether the server accepted.
const function Buy(offer: Types.CatalogOffer): boolean
	return Remotes.Event.ItemPackageEvent("Purchase", {
		Category = "Bundle",
		Type = offer.ID,
		Amount = 1,
	}) == true
end

return {
	Offers = Offers,
	Names = Names,
	Next = Next,
	Total = Total,
	Buy = Buy,
}
