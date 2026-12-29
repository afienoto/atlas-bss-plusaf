-- Options most players never touch. They are hidden until "Show All Options" is on; what they are set to counts
-- either way. A folder without any other option is hidden with them.
const IDS = [[
	best_field best_fields field_report_clear
	guidingfieldsbl follow follow_fields_bl follow_sprinkler_only badges_bl badges_prio
	smiley honey_tokens fuzzbombs leaves clouds scorching_score xflame_tokens combo_amount
	convert_wait convert_wait_time convert_precise_stand_at convert_coconut_stand convert_coconut_stand_at
	convert_coconut_use convert_coconut_use_at convert_allowed_instants convert_field convert_reset
	convert_balloon_at convert_balloon_every convert_balloon_size convert_balloon_least convert_enzymes convert_balloon_bag convert_balloon_bloat convert_honey_mask
	convert_honey_mask_wreath convert_cool_breeze convert_snowflake convert_snowflake_at
	sprouts_rarity_bl sprouts_plant_day sprouts_plant_night sprouts_amount
	puffs_maintain puffs_min_lvl puffs_max_lvl puffs_min_time puffs_min_rarity puffs_field_prio
	puffs_priority_fields puffs_hunt_rarity puffs_hunt_after

	stingers_wl starsaw starsaw_wl amulet_kb_old vicious_daily vicious_gifted vicious_ignore vicious_min vicious_max
	windy_min windy_max windy_max_kills vials_donate vials_min crab_oil mondo_time amulet_snail_old amulet_ant_old
	roboparty_spawn roboparty_mobs_bl

	quest_best_blue_field quest_best_red_field quest_best_white_field quest_goo_method quest_xmas_prio
	quest_rage_tokens quest_near_blooms quest_craft_keep quest_tools quest_allowed_planters
	quest_planters_ignore_smoking quest_treats_keep quest_treats_most quest_rj_keep quest_rj_bee_bl

	planters_nectar_ignore_smoking planters_nectar_ignore_field_degradation planters_nectar_fields_bl
	planters_nectar_harvest_at_percentage planters_nectar_harvest_at planters_nectar_harvest_after_time
	planters_nectar_time_to_harvest

	gummy_beacon_fields_bl memorymatch_bl_open check_gingerbread_house boosters_required boosters_fields_bl
	boosters_min boosters_wanted boosters_dice_time boosters_dice_keep windshrine_check_favour
	stacker_keep_tickets discard_keep printer_eggs dapper_keep_tickets bq_real_pot bq_wax_predictor
	condenser_nectars condenser_hours rune_fields_bl anomaly_fields_bl combo_runes combo_max_swaps
	combo_keep_swappers catalog_keep_snowflakes catalog_keep_gingerbread

	rbc_pass_cooldown rbc_precise_min rbc_reroll_bees rbc_reroll_bees_max rbc_gold_cog_max rbc_booster_srbc
	rbc_boosters_round rbc_stacker_rbc rbc_stacker_round rbc_best_blue_field rbc_best_red_field
	rbc_best_white_field rbc_goo_method rbc_homepage rbc_homepage_min rbc_highest_cog rbc_cog_convert
	rbc_cog_max_round rbc_reroll_quests rbc_reroll_quests_min rbc_cog_upgrades rbc_reroll_upgrades
	rbc_reroll_upgrades_max rbc_upgrades rbc_mask_min_round rbc_tool_min_round rbc_blue_mask rbc_red_mask
	rbc_white_mask rbc_blue_tool rbc_red_tool rbc_white_tool amulet_cog_old

	webhook_balloon webhook_nectars webhook_planters webhook_items webhook_console webhook_quest_done
	webhook_stickers webhook_beequips webhook_drives webhook_dappershop webhook_disconnect_id
	enable_websocket errors_copy show_unfinished slider_text_boxes start_minimized window_title color
	hide_honey_tokens hide_particles_bl
]]
--- Every option that starts like this
const PREFIXES = { "face_", "planters_cycles_", "planters_manual_planter2", "planters_manual_planter3" }

const ids: { [string]: boolean? } = {}
for id in string.gmatch(IDS, "%S+") do
	ids[id] = true
end

return {
	IDs = ids,
	--- Whether an option is hidden in the simple view
	Is = function(id: string): boolean
		if ids[id] then
			return true
		end
		for _, prefix in PREFIXES do
			if string.sub(id, 1, #prefix) == prefix then
				return true
			end
		end
		return false
	end,
}
