-- Throws away stickers the player chose. This can't be undone, so everything unclear stays.
const State = require("@s/state")
const Remotes = require("@s/remotes")
const Config = require("@s/core/config")
const StateConfig = Config.State
const Core = require("@s/features/stickers_core")

--- The copy of the book on this device may still have them for a while
const gone: { [string]: boolean? } = {}

--- Throws away one sticker. Returns whether there was one.
const function Once(): boolean
	const chosen: any = Config.Values.discard_stickers
	if type(chosen) ~= "table" or not next(chosen) then
		return false
	end
	const for_stack: any = Config.Values.stacker_stickers
	const wanted: { [string]: boolean? } = {}
	for name, on in chosen do
		wanted[name] = on and not (type(for_stack) == "table" and for_stack[name])
	end

	const files: { [string]: any } = {}
	const list: { Core.StickerInfo } = {}
	for _, file in (Remotes.Cache() :: any).Stickers.Book do
		const def = file:GetTypeDef()
		const key = `{file.CreatorID}/{file.CreationID}/{file.RandomID}`
		--two with the same key can't be told apart
		if def and not gone[key] and not files[key] then
			files[key] = file
			table.insert(list, {
				Key = key,
				Name = def.Name,
				Kind = file:GetCosmeticType(),
				Placed = file:IsPlaced(),
			})
		end
	end

	const key = Core.Extra(list, wanted, StateConfig.discard_keep)[1]
	if not key then
		return false
	end
	gone[key] = true
	const console = assert(State.Console)
	console.Log("Discarded", files[key]:GetDisplayName())
	Remotes.Event.StickerDiscard(files[key], false)
	return true
end

return { Once = Once }
