const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Remotes = require("@s/remotes")
const Reach = require("@s/features/reach")
const Shops = require("@s/movement/shops")
const Dapper = require("@s/features/dapper")
const Core = require("@s/features/dapper_core")
const Player = require("@s/services").LocalPlayer

const CHECK_SECONDS = 30
const RETRY = 900

local next_check = 0
const refused: { [string]: boolean? } = {}

Manager.Add("dapper", function(context)
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS

	const offer = Core.Pick(
		Dapper.Offers(),
		StateConfig.dapper_beequips,
		refused,
		Player.CoreStats.Honey.Value,
		Remotes.Cache().Eggs,
		StateConfig.dapper_keep_tickets
	)
	if not offer then
		return true
	end

	const console = assert(State.Console)
	console.Status(nil, "Buying", offer.Beequip, "from Dapper Bear")
	if not Reach(Shops.DapperBeequipShop, "Dapper Bear's Shop") then
		if not context.Cancelled then
			next_check = os.clock() + RETRY
			console.Warn("Could not get into Dapper Bear's shop. It needs a nice hat and cool boots")
		end
		return false
	end

	--one try for each offer: a new one is a new chance
	refused[offer.Key] = true
	if Remotes.Event.ItemPackageEvent("Purchase", { Type = offer.Bundle, Category = "Bundle" }) then
		console.Log("Bought", offer.Beequip)
	else
		console.Warn("The game refused to sell", offer.Beequip)
	end
	return false
end, nil, { "Passive", "Stay" })

const function refresh()
	next_check = 0
	table.clear(refused)
	Manager.Cancel("dapper", StateConfig.dapper, State.Task1, "Cancelled", true)
end
refresh()
for _, id in { "dapper", "dapper_beequips", "dapper_keep_tickets" } do
	Config.OnChange(id, refresh)
end
return nil
