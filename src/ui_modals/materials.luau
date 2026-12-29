const EggTypes = require("@s/services").ReplicatedStorage.EggTypes
const Materials = require("@s/features/materials")
const CreateList = require("@s/ui_modals/option_list")

const function icon_of(name: string): string?
	const decal = EggTypes:FindFirstChild(Materials.EggType(name) .. "Icon")
	return if decal and decal:IsA("Decal") then decal.Texture else nil
end

return {
	Farm = CreateList("Materials", require("@s/ui_modals/schema/materials").Children, { Icon = icon_of }),
	RBC = CreateList("Materials (RBC)", require("@s/ui_modals/schema/rbc_materials").Children, {
		Notes = { "Used in a round instead of the others.", "Snowflakes do nothing in a round." },
		Icon = icon_of,
	}),
}
