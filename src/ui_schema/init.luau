const Merge = require("@s/plus/ui/merge").Merge

const schema = {
	require("@s/ui_schema/1.home"),
	require("@s/ui_schema/2.farming"),
	require("@s/ui_schema/3.combat"),
	require("@s/ui_schema/4.quests"),
	require("@s/ui_schema/5.planters"),
	require("@s/ui_schema/6.toys"),
	require("@s/ui_schema/7.rbc"),
	require("@s/ui_schema/8.webhook"),
	require("@s/ui_schema/9.settings"),
	require("@s/ui_schema/10.config"),
	_G.dev and require("@s/ui_schema/11.dev") or nil,
}

--the options of Plus
return Merge(schema, {
	require("@s/plus/ui/pages/home"),
	require("@s/plus/ui/pages/farming"),
	require("@s/plus/ui/pages/hive"),
	require("@s/plus/ui/pages/beesmas"),
	require("@s/plus/ui/pages/combat"),
	require("@s/plus/ui/pages/quests"),
	require("@s/plus/ui/pages/toys"),
	require("@s/plus/ui/pages/rbc"),
	require("@s/plus/ui/pages/settings"),
	require("@s/plus/ui/pages/config"),
}, { Hive = "Farming", Beesmas = "Toys" }, {
	Boost = 2,
	Now = 3,
	["Farming Check"] = 4,
	["Stay In The Field"] = 2,
	["Boost Mode"] = 3,
	["Current Challenge"] = 1,
	["Ready-Made Config"] = 2,
	Problems = 2,
}, require("@s/plus/hidden"))
