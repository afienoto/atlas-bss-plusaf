const Types = require("@s/types")
const Battery = require("@s/features/battery")
const Modals = require("@s/ui_modals")

const Config = require("@s/core/config")
const StateConfig = Config.State
const OnChange = Config.OnChange

return function(library: Types.UI)
	const function update_title(value: Config.ConfigValue?)
		library.SetTitle(if type(value) == "string" then value else nil)
	end

	OnChange("window_title", update_title)
	update_title(StateConfig.window_title)

	const function update_background(value: Config.ConfigValue?)
		library.SetBackground(if type(value) == "string" then value else nil)
	end

	OnChange("window_background", update_background)
	update_background(StateConfig.window_background)

	const function update_mobile_toggle(value: Config.ConfigValue?)
		library.SetMobileToggle(value == true)
	end

	OnChange("mobile_toggle", update_mobile_toggle)
	update_mobile_toggle(StateConfig.mobile_toggle)

	if StateConfig.mobile_toggle and StateConfig.start_minimized then
		library.Main.Visible = false
	end

	const function update_overlay(value: Config.ConfigValue?)
		library.SetStatusOverlay(value == true)
	end

	OnChange("status_overlay", update_overlay)
	update_overlay(StateConfig.status_overlay)

	OnChange("battery_saver", Battery.Refresh)
	OnChange("fps_limit", Battery.Refresh)
	Battery.Refresh()

	const function update_scale(value: Config.ConfigValue?)
		library.SetScale(if type(value) == "number" then math.clamp(value, 50, 200) / 100 else 1)
	end

	OnChange("window_scale", update_scale)
	update_scale(StateConfig.window_scale)

	OnChange("duped_tokens_open", function()
		Modals.DupedTokens(library)
	end)

	OnChange("smiley_open", function()
		Modals.Smiley(library)
	end)

	OnChange("blooms_open", function()
		Modals.Blooms(library)
	end)

	OnChange("petals_open", function()
		Modals.Petals(library)
	end)

	OnChange("lobs_open", function()
		Modals.Lobs(library)
	end)

	OnChange("memorymatch_bl_open", function()
		Modals.MemoryMatch(library)
	end)

	OnChange("materials_open", function()
		Modals.Materials.Farm(library)
	end)

	OnChange("rbc_materials_open", function()
		Modals.Materials.RBC(library)
	end)

	OnChange("rbc_beepriority_open", function()
		Modals.RBCBees(library)
	end)

	OnChange("rbc_upgrades_open", function()
		Modals.RBCUpgrades(library)
	end)

	OnChange("sticker_stacker_open", function()
		Modals.Stickers(library, "stacker")
	end)

	OnChange("sticker_discard_open", function()
		Modals.Stickers(library, "discard")
	end)

	OnChange("changelogs_open", function()
		Modals.Changelogs(library)
	end)
end
