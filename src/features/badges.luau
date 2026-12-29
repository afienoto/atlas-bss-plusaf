-- Reads and claims badges.
const Remotes = require("@s/remotes")
const ReplicatedStorage = require("@s/services").ReplicatedStorage
const GameModule = require("@s/features/beesmas/game_module")
const Core = require("@s/features/badges_core")

const Badges = GameModule(ReplicatedStorage:FindFirstChild("Badges"))

type SetData = {
	Set: { Task: { Zone: string? }? }?,
	LastTier: number?,
	NextTier: number?,
	CurrentAmount: number?,
	GoalAmount: number?,
	Collectible: boolean?,
}

const function each(visit: (name: string, data: SetData) -> ())
	if not Badges then
		return
	end
	const cache = Remotes.Cache()
	for name in Badges.GetSets() do
		const ok, data = pcall(Remotes.SecureCall, Badges.GetSetData, ReplicatedStorage.ClientStatTools, name, cache)
		if ok and type(data) == "table" then
			visit(name, data :: any)
		end
	end
end

--- Badges that can be claimed now
const function Ready(): { string }
	const names = {}
	each(function(name, data)
		if data.Collectible then
			table.insert(names, name)
		end
	end)
	table.sort(names)
	return names
end

const function Claim(name: string)
	Remotes.Event.BadgeEvent("Collect", name)
end

--- Badges for collecting pollen in one field that are not finished
const function InFields(allowed: (field: string) -> boolean): { Core.BadgeState }
	const list: { Core.BadgeState } = {}
	each(function(name, data)
		const info = if data.Set then data.Set.Task else nil
		const field = if info then info.Zone else nil
		if field and data.NextTier and data.GoalAmount and allowed(field) then
			table.insert(list, {
				Name = name,
				Field = field,
				Tier = data.LastTier or 0,
				Current = data.CurrentAmount or 0,
				Goal = data.GoalAmount,
			})
		end
	end)
	return list
end

return {
	Available = Badges ~= nil,
	Ready = Ready,
	Claim = Claim,
	InFields = InFields,
}
