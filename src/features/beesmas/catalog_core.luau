--!strict
-- Which item of Bee Bear's Catalog to buy next, with no Roblox access.

export type CatalogOffer = {
	ID: string,
	Name: string,
	Cost: { [string]: number },
	Limit: number?,
	Bought: number,
}

const function SoldOut(offer: CatalogOffer): boolean
	return offer.Limit ~= nil and offer.Bought >= offer.Limit
end

--- The currencies missing to buy an offer and still keep the reserve. Empty when it can be bought.
const function Shortage(
	offer: CatalogOffer,
	owned: { [string]: number? },
	reserve: { [string]: number? }
): { [string]: number }
	const missing = {}
	for currency, amount in offer.Cost do
		const short = amount + (reserve[currency] or 0) - (owned[currency] or 0)
		if short > 0 then
			missing[currency] = short
		end
	end
	return missing
end

--- The first wanted offer that can be bought, in catalog order.
const function Next(
	offers: { CatalogOffer },
	wanted: { [string]: boolean? },
	owned: { [string]: number? },
	reserve: { [string]: number? }
): CatalogOffer?
	for _, offer in offers do
		if wanted[offer.Name] and not SoldOut(offer) and next(Shortage(offer, owned, reserve)) == nil then
			return offer
		end
	end
	return nil
end

--- What all wanted offers that are left cost together.
const function Total(offers: { CatalogOffer }, wanted: { [string]: boolean? }): { [string]: number }
	const total: { [string]: number } = {}
	for _, offer in offers do
		if wanted[offer.Name] and not SoldOut(offer) then
			for currency, amount in offer.Cost do
				total[currency] = (total[currency] or 0) + amount
			end
		end
	end
	return total
end

return {
	SoldOut = SoldOut,
	Shortage = Shortage,
	Next = Next,
	Total = Total,
}
