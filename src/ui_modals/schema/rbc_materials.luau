const Materials = require("@s/features/materials")
const MakeFolders = require("@s/ui_modals/schema/material_folders")
const UI = require("@s/ui_schema/builder")

return UI.Tab("Materials (RBC)", "", MakeFolders(Materials.ListRBC, Materials.ConfigPrefixRBC))
