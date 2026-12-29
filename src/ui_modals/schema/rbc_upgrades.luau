const Types = require("@s/types")
const UI = require("@s/ui_schema/builder")
const List = require("@s/utils/constants/rbc_upgrades")

const folders: { Types.SchemaFolder } = {}
for _, group in List.Groups do
	const controls: { Types.SchemaItem? } = {}
	for _, name in group.Names do
		table.insert(controls, UI.Slider(name, List.Id(name), 0, 10, 5, { Scale = true }))
	end
	table.insert(folders, UI.Folder(group.Rarity, controls))
end

return UI.Tab("Upgrade Priorities", "", folders)
