const GameModule = require("@s/plus/beesmas/game_module")

const BeeStats = require("@s/services").ReplicatedStorage:FindFirstChild("BeeStats")
const BeeMutations = GameModule(if BeeStats then BeeStats:FindFirstChild("BeeMutations") else nil)

--- Kinds of mutations of a bee, like "Gather Amount". The game has several of each kind.
return function(mutas: any): { [string]: boolean? }?
	if type(mutas) ~= "table" or type(BeeMutations) ~= "table" then
		return nil
	end
	const groups: { [string]: boolean? } = {}
	for name in mutas do
		const def = BeeMutations.GetMutationDef(name)
		if def and def.Group then
			groups[def.Group] = true
		end
	end
	return groups
end
