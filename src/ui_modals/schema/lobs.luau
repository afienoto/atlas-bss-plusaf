const Types = require("@s/types")
const UI = require("@s/ui_schema/builder")

const Lobs = require("@s/plus/constants/lobs")
const Key = require("@s/plus/lobs_core").Key
const MOST = 20

const folders: { Types.SchemaFolder } = {}

for _, lob in Lobs do
	const name = lob.Name
	const key = Key(name)

	const controls: { Types.SchemaItem? } = {
		UI.Switch(name, key, true),

		UI.Slider("Priority", `{key}_prio`, 1, MOST, 1, {
			Scale = true,
			Indent = true,
			ShowIf = { Id = key },
		}),
	}

	table.insert(folders, UI.Folder(name, controls))
end

return UI.Tab("Lob Priorities", "", folders, "lobs_open")
