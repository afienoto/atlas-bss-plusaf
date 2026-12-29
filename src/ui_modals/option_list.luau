-- A window with a long list of options and a search box, made from the folders of a schema.
const Types = require("@s/types")
const Config = require("@s/core/config")

const CreateModal = require("@s/library/elements/modal")
const CreateSlider = require("@s/library/elements/slider")
const CreateSwitch = require("@s/library/elements/switch")
const CreateLabel = require("@s/library/elements/label")

const Utils = require("@s/library/utils")
const AddListLayout = Utils.AddListLayout

export type OptionListSettings = {
	--- Lines above the list
	Notes: { string }?,
	--- Shows the name of each folder, and searches for options instead of folders
	Headers: boolean?,
	--- The picture next to the first option of a folder
	Icon: ((folder: string) -> string?)?,
}
type OptionRow = { Name: string, Instance: GuiObject }
type OptionGroup = { Name: string, Divider: Frame, Frame: Frame, Rows: { OptionRow } }

const GAP = 4
const HEIGHT = 20
--- Phones freeze for a moment when a long list is made at once
const PER_FRAME = 12

const function set_value(id: string, value: Types.ConfigValue, silent: boolean?)
	Config.Set(id, value, silent)
end

const function add_icon(switch: GuiObject, texture: string)
	const icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Image = texture
	icon.Position = UDim2.fromOffset(25, 0)
	icon.Size = UDim2.fromOffset(HEIGHT, HEIGHT)
	icon.Parent = switch

	const button = switch:FindFirstChild("TextButton")
	const label = if button then button:FindFirstChild("TextLabel") else nil
	if label and label:IsA("TextLabel") then
		label.Position = UDim2.fromOffset(50, 0)
	end
end

return function(
	title: string,
	folders: { read (Types.SchemaFolder | Types.SchemaNavBar)? },
	settings: OptionListSettings?
): (Types.UI) -> ()
	const notes = if settings then settings.Notes else nil
	const headers = settings ~= nil and settings.Headers == true
	const icon_of = (if settings then settings.Icon else nil) or function(_folder: string): string?
		return nil
	end
	local modal_instance: Frame?

	return function(library)
		if modal_instance then
			modal_instance:Destroy()
			modal_instance = nil
			return
		end

		const modal = CreateModal(library.Screen, library.Main, title)
		const main = modal.Instance
		modal_instance = main
		main.Destroying:Once(function()
			if modal_instance == main then
				modal_instance = nil
			end
		end)

		const box = modal.Box
		const search = box.TextBox
		const groups: { OptionGroup } = {}

		const function filter()
			const text = string.lower(search.Text)
			local first = true
			for _, group in groups do
				const whole = string.find(group.Name, text, 1, true) ~= nil
				local visible = whole
				if headers then
					for _, row in group.Rows do
						const fits = whole or string.find(row.Name, text, 1, true) ~= nil
						row.Instance.Visible = fits
						visible = visible or fits
					end
				end
				group.Frame.Visible = visible
				group.Divider.Visible = visible and not first
				first = first and not visible
			end
		end
		search:GetPropertyChangedSignal("Text"):Connect(filter)

		for _, note in notes or {} do
			const label = CreateLabel(box, note)
			label.Size = UDim2.new(1, -20, 0, 17)
		end

		local made = 0
		for _, folder in folders do
			if not folder or folder.Kind ~= "folder" then
				continue
			end
			const children = folder.Children
			if not children or #children == 0 then
				continue
			end

			const divider = Instance.new("Frame")
			divider.BackgroundColor3 = Utils.ObjectColor
			divider.BorderSizePixel = 0
			divider.Size = UDim2.new(1, -20, 0, 2)
			divider.Parent = box

			const group = Instance.new("Frame")
			group.AutomaticSize = Enum.AutomaticSize.Y
			group.BackgroundTransparency = 1
			group.Size = UDim2.new(1, -20, 0, 0)
			AddListLayout(group, GAP)
			group.Parent = box

			const rows: { OptionRow } = {}
			table.insert(groups, { Name = string.lower(folder.Title), Divider = divider, Frame = group, Rows = rows })
			if headers then
				CreateLabel(group, folder.Title)
			end

			for i, item in children do
				local instance: GuiObject?
				if item.Kind == "switch" then
					const id = item.ID
					instance = CreateSwitch(group, item.Title, id, Config.Values[id] == true, set_value, item.Options)
				elseif item.Kind == "slider" then
					const id = item.ID
					const saved = Config.Values[id]
					const initial = if type(saved) == "number" then saved else item.Default or item.Min
					instance = CreateSlider(group, item.Title, id, item.Min, item.Max, initial, set_value, item.Options)
				end
				if not instance then
					continue
				end

				instance.Size = UDim2.new(1, 0, 0, HEIGHT)
				table.insert(rows, { Name = string.lower((item :: any).Title), Instance = instance })
				if i == 1 and item.Kind == "switch" then
					const icon = icon_of(folder.Title)
					if icon then
						add_icon(instance, icon)
					end
				end

				made += 1
				if made % PER_FRAME == 0 then
					filter()
					task.wait()
					--closed in the meantime
					if modal_instance ~= main then
						return
					end
				end
			end
		end
		filter()
	end
end
