const Remotes = require("@s/plus/remotes")
const Shops = require("@s/movement/shops")

--- Where an item is equipped
const ShopMap: { [string]: Vector3? } = {
	["Gummy Mask"] = Shops.GummyBearShop,
	["Gummyballer"] = Shops.GummyBearShop,
	["Bubble Mask"] = Shops.BlueHQ,
	["Tide Popper"] = Shops.BlueHQ,
	["Fire Mask"] = Shops.RedHQ,
	["Dark Scythe"] = Shops.RedHQ,
	["Diamond Mask"] = Shops.DiamondMaskShop,
	["Demon Mask"] = Shops.LavaShop,
	["Honey Mask"] = Shops.MasterRoomShop,
	["Petal Wand"] = Shops["Petal Shop"],

	["Scooper"] = Shops.BasicShop,
	["Rake"] = Shops.BasicShop,
	["Clippers"] = Shops.BasicShop,
	["Magnet"] = Shops.BasicShop,
	["Vacuum"] = Shops.BasicShop,

	["Super-Scooper"] = Shops.ProShop,
	["Pulsar"] = Shops.ProShop,
	["Electro-Magnet"] = Shops.ProShop,
	["Scissors"] = Shops.ProShop,
	["Honey Dipper"] = Shops.ProShop,

	["Bubble Wand"] = Shops.BlueHQ,
	["Scythe"] = Shops.RedHQ,
	["Golden Rake"] = Shops.Mountaintop,
	["Spark Staff"] = Shops.Mountaintop,
	["Porcelain Dipper"] = Shops.Mountaintop,
}

--- Whether a tool is owned and its shop is known
const function CanSwitchTo(tool: string): boolean
	return ShopMap[tool] ~= nil and table.find(Remotes.Cache().Collectors, tool) ~= nil
end

return {
	ShopMap = ShopMap,
	CanSwitchTo = CanSwitchTo,
}
