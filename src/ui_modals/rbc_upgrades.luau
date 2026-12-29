const CreateList = require("@s/ui_modals/option_list")
const Folders = require("@s/ui_modals/schema/rbc_upgrades").Children

return CreateList("Upgrade Priorities", Folders, {
	Notes = { "0 never, 5 automatic, 10 first.", "Needs Buy Custom Upgrades." },
	Headers = true,
})
