--!strict
-- Which stickers are too many, with no Roblox access.

export type StickerInfo = { Key: string, Name: string, Kind: string, Placed: boolean }

--- Keys of the stickers to throw away. Of every kind `keep` stay, and a placed one counts as kept.
--- Only plain stickers: skins, vouchers and everything else are never in the list.
const function Extra(stickers: { StickerInfo }, chosen: { [string]: boolean? }, keep: number): { string }
	const have: { [string]: number } = {}
	for _, sticker in stickers do
		have[sticker.Name] = (have[sticker.Name] or 0) + 1
	end

	const extra = {}
	for _, sticker in stickers do
		if chosen[sticker.Name] and sticker.Kind == "Sticker" and not sticker.Placed and have[sticker.Name] > keep then
			have[sticker.Name] -= 1
			table.insert(extra, sticker.Key)
		end
	end
	return extra
end

return { Extra = Extra }
