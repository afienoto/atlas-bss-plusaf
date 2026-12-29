const CreateList = require("@s/ui_modals/option_list")
const Folders = require("@s/ui_modals/schema/rbc_bees").Children

return CreateList("Bee Priorities", Folders, {
	Notes = { "0 last, 5 automatic, 10 first.", "Automatic: your color, combos, level." },
	Headers = true,
})
