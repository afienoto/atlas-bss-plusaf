-- Options that are saved but do nothing yet. Remove an id from here in the change that makes it work;
-- tests/unfinished.luau fails when code starts to read one that is still listed.
return {
	-- Combat
	mondo_prep = true,
	mondo_prep_time = true,
	windy_degrade = true,
	-- Planters
	planters_rewards_caustic = true,
	planters_rewards_caustic_p = true,
	planters_rewards_enabled = true,
	planters_rewards_open = true,
	planters_rewards_print_timers = true,
	planters_rewards_swirled = true,
	planters_rewards_swirled_p = true,
	-- RBC
	rbc_beepriority_open = true,
	rbc_materials = true,
	rbc_materials_open = true,
	rbc_stacker = true,
	rbc_stacker_rbc = true,
	rbc_stacker_round = true,
	rbc_upgrades_open = true,
	-- Settings
	anonymous = true,
	window_background = true,
	-- Toys
	bq_del = true,
	bqs_del_open = true,
	winds_farm = true,
	winds_fields_bl = true,
	-- Webhook
	dashboard = true,
	dashboard_copy = true,
	dashboard_key = true,
	webhook_graph = true,
	webhook_graph_test = true,
} :: { [string]: boolean? }
