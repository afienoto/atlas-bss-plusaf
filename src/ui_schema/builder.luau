const Types = require("@s/types")
const Unfinished = require("@s/utils/constants/unfinished")

const Advanced = require("@s/utils/constants/advanced")

const SHOW_UNFINISHED = "show_unfinished"
const SHOW_ALL = "show_all"

--- Adds a switch that has to be on for the option to show
const function needs(options: any, switch_id: string): any
	const new = if options then table.clone(options) else {}
	const condition: Types.ShowIf? = new.ShowIf
	if not condition then
		new.ShowIf = { Id = switch_id }
		return new
	end
	const also = condition.Also
	local list: { string } = {}
	if type(also) == "string" then
		list = { also }
	elseif also then
		list = table.clone(also)
	end
	table.insert(list, switch_id)
	new.ShowIf = {
		Id = condition.Id,
		Value = condition.Value,
		Also = if #list == 1 then list[1] else list,
	}
	return new
end

--- Hides an option that does nothing yet, and rare ones in the simple view
const function hide_unfinished(options: any, id: string?): any
	if not id then
		return options
	elseif Unfinished[id] then
		return needs(options, SHOW_UNFINISHED)
	end
	return if Advanced.Is(id) then needs(options, SHOW_ALL) else options
end

const function title_of(title: string, id: string?): string
	return if id and Unfinished[id] then `{title} (soon)` else title
end

--- The switch a folder waits for, when none of its options would show without it
const function folder_switch(children: { Types.SchemaItem? }): string?
	local unfinished, advanced = false, false
	for _, child: any in children do
		if child.Kind ~= "space" and child.Kind ~= "label" and child.Kind ~= "hivemap" and child.Kind ~= "graph" then
			const id = child.ID
			if id and Unfinished[id] then
				unfinished = true
			elseif id and Advanced.Is(id) then
				advanced = true
			else
				return nil
			end
		end
	end
	return if advanced then SHOW_ALL elseif unfinished then SHOW_UNFINISHED else nil
end

const function tab(
	title: string,
	icon: string,
	children: { read (Types.SchemaFolder | Types.SchemaNavBar)? }
): Types.SchemaTab
	return {
		Kind = "tab",
		Title = title,
		Icon = icon,
		Children = children,
	}
end

const function nav_bar(title: string, children: { read Types.SchemaFolder? }): Types.SchemaNavBar
	return {
		Kind = "navbar",
		Title = title,
		Children = children,
	}
end

--- `options`: `Right` (right column when available), `Enabled` (start open),
--- `Enabled_D` (start open on desktop only), `ShowIf` (when to show).
const function folder(
	title: string,
	children: { Types.SchemaItem? }?,
	options: Types.FolderOptions?
): Types.SchemaFolder
	const switch_id = if children then folder_switch(children) else nil
	return {
		Kind = "folder",
		Title = title,
		Children = children,
		Options = if switch_id then needs(options, switch_id) else options,
	}
end

const function space(height: number?): Types.SchemaSpace
	return {
		Kind = "space",
		Height = height,
	}
end

--- `options`: `Indent`, `ShowIf` (when to show).
const function label(text: string, id: string?, options: Types.LabelOptions?): Types.SchemaLabel
	return {
		Kind = "label",
		Text = text,
		ID = id,
		Options = options,
	}
end

--- A picture of the hive, filled by the update event of `id`
const function hivemap(id: string): Types.SchemaHiveMap
	return { Kind = "hivemap", ID = id }
end

--- A row of bars, filled by the update event of `id`
const function graph(id: string): Types.SchemaGraph
	return { Kind = "graph", ID = id }
end

--- `options`: `Confirm` (`string | (() -> string)`, requires a second click within 4 seconds, longer for long texts),
--- `Big` (full width and easy to hit), `Color`, `ShowIf` (when to show).
const function button(title: string, id: string?, options: Types.ButtonOptions?): Types.SchemaButton
	return {
		Kind = "button",
		Title = title_of(title, id),
		ID = id,
		Options = hide_unfinished(options, id),
	}
end

--- `options`: `Confirm` (`string | (() -> string)`), `ConfirmOn` (`"Enable"`, `"Disable"` or `"Both"` - default),
--- `Tooltip` (`string`), `Indent` (`boolean`), `Settings` (action ID for the right-side gear),
--- `Cannon`, `Bee`, and `Group` (checks when enabling), `ShowIf` (when to show).
const function switch(title: string, id: string, default: boolean?, options: Types.SwitchOptions?): Types.SchemaSwitch
	return {
		Kind = "switch",
		Title = title_of(title, id),
		ID = id,
		Default = default,
		Options = hide_unfinished(options, id),
	}
end

--- `options`: `Clear`, `Multiple`, `Blacklist` (store disabled as true),
--- `Start` (add a choice at the front), `Width` (pixels), `Full` (full folder width),
--- `Field`, `Planter`, `Drives` (show icons), `ShowIf`, `Values` (refresh choices on open).
const function dropdown(
	title: string,
	id: string,
	values: Types.DropdownValues?,
	default: (string | { [string]: boolean? })?,
	options: Types.DropdownOptions?
): Types.SchemaDropdown
	return {
		Kind = "dropdown",
		Title = title_of(title, id),
		ID = id,
		Values = values,
		Default = default,
		Options = hide_unfinished(options, id),
	}
end

--- `options`: `Scale` (full folder width),
--- `NoTextBox`, `Step`, `ShowIf`, `Indent`.
const function slider(
	title: string,
	id: string,
	min: number,
	max: number,
	default: number?,
	options: Types.SliderOptions?
): Types.SchemaSlider
	return {
		Kind = "slider",
		Title = title_of(title, id),
		ID = id,
		Min = min,
		Max = max,
		Default = default,
		Options = hide_unfinished(options, id),
	}
end

--- `options`: `Number`, `Clear`, `Indent`, `Width` (pixels), `ShowIf` (when to show).
const function textbox(
	title: string,
	id: string,
	default: (string | number)?,
	options: Types.TextBoxOptions?
): Types.SchemaTextBox
	return {
		Kind = "textbox",
		Title = title_of(title, id),
		ID = id,
		Default = default,
		Options = hide_unfinished(options, id),
	}
end

--- `default`: Hex color string. `options`: `ShowIf` (when to show).
const function colorpicker(
	title: string,
	id: string,
	default: string?,
	options: Types.ColorPickerOptions?
): Types.SchemaColorPicker
	return {
		Kind = "colorpicker",
		Title = title_of(title, id),
		ID = id,
		Default = default,
		Options = hide_unfinished(options, id),
	}
end

return {
	Tab = tab,
	NavBar = nav_bar,
	Folder = folder,
	Space = space,
	Label = label,
	HiveMap = hivemap,
	Graph = graph,
	Button = button,
	Switch = switch,
	Dropdown = dropdown,
	Slider = slider,
	TextBox = textbox,
	ColorPicker = colorpicker,
}
