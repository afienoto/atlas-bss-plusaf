const Types = require("@s/types")
const Unfinished = require("@s/utils/constants/unfinished")

const SHOW_UNFINISHED = "show_unfinished"

--- Hides an option that does nothing yet, unless the user wants to see those
const function hide_unfinished(options: any, id: string?): any
	if not id or not Unfinished[id] then
		return options
	end

	const new = if options then table.clone(options) else {}
	const condition: Types.ShowIf? = new.ShowIf
	new.ShowIf = if condition
		then { Id = condition.Id, Value = condition.Value, Also = SHOW_UNFINISHED }
		else { Id = SHOW_UNFINISHED }
	return new
end

const function title_of(title: string, id: string?): string
	return if id and Unfinished[id] then `{title} (soon)` else title
end

--- Whether a folder has options and all of them do nothing yet
const function all_unfinished(children: { Types.SchemaItem? }): boolean
	local found = false
	for _, child: any in children do
		if child.Kind ~= "space" and child.Kind ~= "label" then
			if not child.ID or not Unfinished[child.ID] then
				return false
			end
			found = true
		end
	end
	return found
end

const function hide_folder(options: any): any
	const new = if options then table.clone(options) else {}
	if not new.ShowIf then
		new.ShowIf = { Id = SHOW_UNFINISHED }
	end
	return new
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
	return {
		Kind = "folder",
		Title = title,
		Children = children,
		Options = if children and all_unfinished(children) then hide_folder(options) else options,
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

--- `options`: `Confirm` (`string | (() -> string)`, requires a second click within 4 seconds),
--- `ShowIf` (when to show).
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
	Button = button,
	Switch = switch,
	Dropdown = dropdown,
	Slider = slider,
	TextBox = textbox,
	ColorPicker = colorpicker,
}
