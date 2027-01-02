-- The Sticker Stack boost: with stickers the player chose, or with Tickets.
const Remotes = require("@s/plus/remotes")
const Config = require("@s/core/config")
const StateConfig = Config.State
const GameModule = require("@s/plus/beesmas/game_module")
const ReplicatedStorage = require("@s/services").ReplicatedStorage

const Stack = GameModule(ReplicatedStorage:FindFirstChild("StickerStack"))
const TICKETS = 25

--- What to put in now and its name, nil when the boost runs or nothing may be used
const function Next(): (unknown?, string?)
	const data = Remotes.Cache()
	if not Stack or not Stack.IsOffCooldown(data) then
		return nil, nil
	end

	const chosen: any = Config.Values.stacker_stickers
	if type(chosen) == "table" and next(chosen) then
		for _, file in Stack.GetDonatableStickerFiles(data) do
			const def = file:GetTypeDef()
			--skins, star signs and other cosmetics are worth far more, and a placed sticker is wanted where it is
			const plain = def and file:GetCosmeticType() == "Sticker" and not string.find(def.Name, "Star Sign", 1, true)
			if plain and chosen[def.Name] and not file:IsPlaced() then
				return file, file:GetDisplayName()
			end
		end
	end

	if StateConfig.stacker_tickets and (data.Eggs.Ticket or 0) >= TICKETS + StateConfig.stacker_keep_tickets then
		return "Tickets", `{TICKETS} Tickets`
	end
	return nil, nil
end

return { Available = Stack ~= nil, Next = Next }
