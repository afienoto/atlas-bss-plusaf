--!strict
-- Which offer of Dapper Bear's shop to buy, with no Roblox access.

export type Pack = { Category: string?, Type: string?, Amount: number?, File: { T: string? }? }
export type BundleInfo = { Packs: { Pack }?, Cost: { Pack }?, CycleCount: number?, CycleLimit: number? }
export type Offer = { Bundle: string, Beequip: string, Cost: { Pack }, Key: string }

--- The beequips that are for sale now and not sold out, by name of the bundle
const function Offers(cache: { [string]: BundleInfo? }): { Offer }
	const offers: { Offer } = {}
	for i = 1, 6 do
		const bundle = `Dapper Bundle {i}`
		const info = cache[bundle]
		if not info or not info.Packs or not info.Cost or (info.CycleCount or 0) >= (info.CycleLimit or 1) then
			continue
		end
		for _, pack in info.Packs do
			const name = if pack.File and pack.File.T then pack.File.T else pack.Type
			if pack.Category == "Beequip" and name then
				--the same offer again after a refusal is not worth another walk
				const parts = { bundle, name }
				for _, part in info.Cost do
					table.insert(parts, `{part.Type or part.Category} {part.Amount or 1}`)
				end
				table.insert(offers, {
					Bundle = bundle,
					Beequip = name,
					Cost = info.Cost,
					Key = table.concat(parts, "|"),
				})
				break
			end
		end
	end
	return offers
end

const function CanPay(cost: { Pack }, honey: number, eggs: { [string]: number? }, keep_tickets: number): boolean
	for _, part in cost do
		const amount = part.Amount or 1
		if part.Category == "Honey" then
			if honey < amount then
				return false
			end
		elseif part.Category == "Eggs" and part.Type then
			const keep = if part.Type == "Ticket" then keep_tickets else 0
			if (eggs[part.Type] or 0) - keep < amount then
				return false
			end
		else
			--something this does not know, so better not
			return false
		end
	end
	return #cost > 0
end

--- The first offer the player wants and can pay
const function Pick(
	offers: { Offer },
	wanted: { [string]: boolean? },
	refused: { [string]: boolean? },
	honey: number,
	eggs: { [string]: number? },
	keep_tickets: number
): Offer?
	for _, offer in offers do
		if wanted[offer.Beequip] and not refused[offer.Key] and CanPay(offer.Cost, honey, eggs, keep_tickets) then
			return offer
		end
	end
	return nil
end

return { Offers = Offers, CanPay = CanPay, Pick = Pick }
