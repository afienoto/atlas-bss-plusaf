const State = require("@s/state")

--- Whether the user can see a tab now. Text nobody sees does not have to be updated.
return function(title: string): boolean
	const window = State.Window
	const selected = State.SelectedTab
	return window ~= nil and window.Visible and selected ~= nil and selected.Name == title
end
