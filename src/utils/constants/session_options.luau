-- Options that change how the game looks. They are off after every start, whatever the config says, until the
-- player turns them on again or asks to keep them with "antilag_keep".
return {
	battery_saver = true,
	hide_tokens = true,
	hide_honey_tokens = true,
	hide_particles = true,
	hide_duped_tokens = true,
	hide_blooms = true,
	hide_marks = true,
	hide_bees = true,
	hide_flowers = true,
	hide_balloons = true,
	hide_textures = true,
	hide_decorations = true,
	hide_other_players = true,
	hide_bss_ui = true,
	hide_main = true,
} :: { [string]: boolean? }
