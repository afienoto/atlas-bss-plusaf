-- Options of Atlas whose code is not public and that Plus does not have either. They would do nothing, so they are not
-- in the menu. tests/options.luau fails when code starts to read one of them.
const hidden: { [string]: boolean? } = {}
const names = [[
	combo_field
	baby_love baby_love_farm
	amulet_kb_open amulet_snail_open amulet_ant_open amulet_cog_open
	quest_bear_priority_open quest_craft
	planters_rewards_enabled planters_rewards_swirled planters_rewards_swirled_p planters_rewards_caustic
	planters_rewards_caustic_p planters_rewards_open planters_rewards_print_timers
	stacker_discard sticker_discard_open
	dapper_slots bqs_buy_open bq_del bqs_del_open bq_real_pot bq_wax_predictor
	webhook_graph webhook_graph_url webhook_graph_test
	dashboard dashboard_key dashboard_copy
	anonymous
]]
for name in string.gmatch(names, "%S+") do
	hidden[name] = true
end
--about options that Plus has
hidden["This is not done yet"] = true
return hidden
