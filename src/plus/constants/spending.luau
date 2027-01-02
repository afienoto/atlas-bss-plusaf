-- Every option that uses up items, tickets or honey while farming, and what turns it off. Ready-made configs write
-- all of them, so none stays on from the config that was used before. Boost Mode is not here: the player starts it,
-- and sees what it will use.
type SpendingValue = boolean | string | { [string]: boolean? }

const options: { [string]: SpendingValue } = {
	--Farming
	convert_snowflake = false,
	convert_cool_breeze = false,
	convert_coconut_use = false,
	convert_enzymes = false,
	sprouts_plant = false,
	--Combat
	stingers = false,
	starsaw = false,
	crab_oil = false,
	vials_donate = false,
	ant_buy_pass = false,
	--Quests
	quest_items = false,
	quest_give_stickers = false,
	quest_goo_method = "Passive",
	quest_feed_bees = false,
	quest_level_bees = false,
	quest_treats = false,
	quest_rj = false,
	quest_share_beans = false,
	quest_windshrine = false,
	--Toys
	materials = false,
	windshrine = false,
	printer = false,
	stacker = false,
	condenser = false,
	dapper = false,
	--Robo Bear Challenge
	rbc_materials = false,
	rbc_goo_method = "Passive",
	rbc_stacker = false,
	rbc_buy_pass = false,
	rbc_buy_drives = {},
	--Beesmas and hive
	combo_auto = false,
	combo_bees = false,
	maker_auto = false,
	maker_mythic = false,
	maker_treats = false,
	shards_use = false,
}

return options
