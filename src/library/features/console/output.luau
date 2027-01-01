const State = require("@s/state")
const RunService = require("@s/services").RunService
const Own = require("@s/plus/identity").Own
const Core = require("@s/plus/journal_core")

const Serializer = require("@s/utils/leopard-syn")
const Prefabs = require("@s/library/features/console/prefabs")
const StateConfig = require("@s/core/config").State
const Webhook = require("@s/integrations/webhook")

--- Labels at once, a phone feels more than that
const MOST_ROWS = 80
const KEPT_LINES = 60
const TABLE_LINES = 30

const COLORS: { [string]: Color3 } = {
	Info = Color3.fromRGB(225, 225, 225),
	Farm = Color3.fromRGB(140, 215, 140),
	Boost = Color3.fromRGB(255, 200, 90),
	Fight = Color3.fromRGB(255, 150, 130),
	Warn = Color3.fromRGB(255, 230, 30),
	Error = Color3.fromRGB(255, 80, 80),
}

const function format_values(...: unknown): string
	const count = select("#", ...)
	const values = table.create(count)
	for index = 1, count do
		values[index] = tostring((select(index, ...)))
	end
	return table.concat(values, " ")
end

const WEBHOOK_ROWS = 20
const MAX_WEBHOOK_TEXT = 4000
const webhook_queue: { string } = {}

const function queue_webhook(line: string)
	if not StateConfig.webhook_console or not Webhook.CanSend() then
		return
	end
	table.insert(webhook_queue, line)
	if #webhook_queue >= WEBHOOK_ROWS then
		const text = string.sub(table.concat(webhook_queue, "\n"), 1, MAX_WEBHOOK_TEXT)
		table.clear(webhook_queue)
		task.spawn(Webhook.SendEmbed, `Atlas Console - {identifyexecutor()}`, `\`\`\`{text}\`\`\``)
	end
end

type Row = { Entry: Core.Entry, Label: TextLabel }

return function(main: Frame, box: ScrollingFrame, layout: UIListLayout, status_label: TextLabel)
	const entries: { Core.Entry } = {}
	const rows: { Row } = {}
	const pool: { TextLabel } = {}
	local filter: Core.Filter = "All"
	local status_text: string?
	local order = 0

	local pinned = true
	local scroll_pending = false

	box:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		pinned = box.CanvasPosition.Y >= box.AbsoluteCanvasSize.Y - box.AbsoluteWindowSize.Y - 4
	end)

	const function scroll_to_bottom()
		if scroll_pending then
			return
		end
		scroll_pending = true
		RunService.Heartbeat:Once(function()
			scroll_pending = false
			const bottom = math.max(0, layout.AbsoluteContentSize.Y - box.AbsoluteWindowSize.Y)
			box.CanvasPosition = Vector2.new(0, bottom)
			pinned = true
		end)
	end

	const function drop(row: Row)
		row.Label.Parent = nil
		table.insert(pool, row.Label)
	end

	const function show(entry: Core.Entry)
		const label = table.remove(pool) or Prefabs.CloneLogLabel()
		order += 1
		label.LayoutOrder = order
		label.TextColor3 = COLORS[entry.Kind]
		label.Text = Core.Line(entry)
		label.Parent = box
		table.insert(rows, { Entry = entry, Label = label })
		if #rows > MOST_ROWS then
			drop(table.remove(rows, 1) :: Row)
		end
	end

	--- Writes everything again. Nothing is drawn while the console is closed, so opening it needs this.
	const function Refresh()
		for _, row in rows do
			drop(row)
		end
		table.clear(rows)

		const shown = {}
		for i = #entries, 1, -1 do
			if Core.Shown(entries[i], filter) then
				table.insert(shown, entries[i])
				if #shown == MOST_ROWS then
					break
				end
			end
		end
		for i = #shown, 1, -1 do
			show(shown[i])
		end
		status_label.Text = `Now: {status_text or "nothing"}`
		scroll_to_bottom()
	end

	const function write(kind: Core.Kind, text: string)
		const entry, new = Core.Add(entries, kind, os.date("%X") :: string, text)
		const log = State.Log
		if new then
			table.insert(log, Core.Line(entry))
			queue_webhook(Core.Line(entry))
			while #log > KEPT_LINES do
				table.remove(log, 1)
			end
		else
			log[math.max(#log, 1)] = Core.Line(entry)
		end

		if not main.Visible or not Core.Shown(entry, filter) then
			return
		end
		const last = rows[#rows]
		if not new and last and last.Entry == entry then
			last.Label.Text = Core.Line(entry)
			return
		end
		const follow = pinned
		show(entry)
		if follow then
			scroll_to_bottom()
		end
	end

	const function task_kind(): Core.Kind
		const task = State.Task1
		return Core.KindOf(if task then task.Name else nil)
	end

	const function Clear()
		table.clear(entries)
		Refresh()
	end

	const function Copy()
		const notify = assert(State.Notify)
		const lines = {}
		for _, entry in entries do
			if Core.Shown(entry, filter) then
				table.insert(lines, Core.Line(entry))
			end
		end
		if #lines == 0 then
			notify("Console", "There is nothing to copy", { Type = "warning" })
			return
		end
		const ok, err = pcall(setclipboard, table.concat(lines, "\n"))
		if ok then
			notify("Console", "Console output copied", { Type = "success" })
		else
			notify("Console", `Copy failed: {err}`, { Type = "error" })
		end
	end

	const function SetFilter(value: Core.Filter)
		filter = value
		Refresh()
	end

	const function Table(...: unknown)
		for index = 1, select("#", ...) do
			const value = select(index, ...)
			const text = tostring(if type(value) == "table" then Serializer.Serialize(value) else value)
			const lines = string.gsub(text, "</?font[^>]*>", ""):split("\n")
			write("Info", table.concat(lines, "\n", math.max(#lines - TABLE_LINES + 1, 1)))
		end
	end

	--- What is being done now. `ignore = true` keeps it out of the history.
	const function Status(ignore: boolean?, ...: unknown)
		const text = format_values(...)
		if status_text == text then
			return
		end
		status_text = text
		State.StatusText = text
		if main.Visible then
			status_label.Text = `Now: {text}`
		end
		if not ignore then
			write(task_kind(), text)
		end
	end

	--they come from every task, also after functions of the game
	const write_line, show_status = Own(write), Own(Status)
	return {
		Clear = Clear,
		Copy = Copy,
		Refresh = Own(Refresh),
		SetFilter = SetFilter,
		Log = function(...: unknown)
			write_line(task_kind(), format_values(...))
		end,
		Warn = function(...: unknown)
			write_line("Warn", format_values(...))
		end,
		Error = function(...: unknown)
			write_line("Error", format_values(...))
		end,
		Event = write_line,
		Table = Own(Table),
		Status = show_status,
	}
end
