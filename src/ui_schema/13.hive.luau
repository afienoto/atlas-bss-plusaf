const UI = require("@s/ui_schema/builder")

const function setup(color: string)
	return UI.Button(`Set Up For A {color} Hive`, `hive_setup_{string.lower(color)}`, {
		Confirm = `Change your farming options to the ones for a {color} hive? Undo puts yours back`,
	})
end

return UI.Tab("Hive", "rbxassetid://1472135114", {
	UI.Folder("Your Hive", {
		UI.Label("Reading your hive...", "hive_color"),
		UI.Label("", "hive_levels"),
		UI.Label("", "hive_gifted"),
		UI.Label("", "hive_combos"),
	}, { Enabled = true }),

	UI.Folder("What To Improve", {
		UI.Label("", "hive_advice1"),
		UI.Label("", "hive_advice2"),
		UI.Label("", "hive_advice3"),
		UI.Label("", "hive_advice4"),
		UI.Label("", "hive_advice5"),
		UI.Label("", "hive_advice6"),
		UI.Button("Read In Full", "hive_read"),
	}, { Right = true, Enabled = true }),

	UI.Folder("Farming Setup", {
		UI.Label("Sets field, tokens, stars, RBC and nectars."),
		UI.Label("Never turns on anything that spends items."),
		setup("Red"),
		setup("Blue"),
		setup("White"),
		UI.Button("Undo Setup", "hive_undo"),
	}, { Enabled = true }),
})
