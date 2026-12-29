--!strict
-- The honey of the last hour, minute by minute, with no Roblox access.

export type GraphMinute = { Honey: number, Boost: boolean }
export type HoneyGraph = { Minutes: { GraphMinute }, Honey: number, Boost: boolean, Since: number? }
export type GraphBar = { Height: number, Boost: boolean }

const KEPT = 60
--- Honey comes in bursts, when a bag is converted, so a bar also looks at the minutes around it
const AROUND = 2
const LEVELS: { string } = { "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█" }

const function New(): HoneyGraph
	return { Minutes = {}, Honey = 0, Boost = false, Since = nil }
end

--- Honey made since the last call. Returns whether a minute is complete.
const function Add(graph: HoneyGraph, now: number, honey: number, boost: boolean): boolean
	const since = graph.Since or now
	graph.Since = since
	graph.Honey += math.max(honey, 0)
	graph.Boost = graph.Boost or boost
	if now - since < 60 then
		return false
	end

	--a frozen phone can leave out minutes, their honey is spread over them
	const passed = math.min(math.floor((now - since) / 60), KEPT)
	for _ = 1, passed do
		table.insert(graph.Minutes, { Honey = graph.Honey / passed, Boost = graph.Boost })
		if #graph.Minutes > KEPT then
			table.remove(graph.Minutes, 1)
		end
	end
	graph.Honey, graph.Boost = 0, false
	graph.Since = now - (now - since) % 60
	return true
end

const function smooth(minutes: { GraphMinute }, index: number): number
	local sum, count = 0, 0
	for i = math.max(index - AROUND, 1), math.min(index + AROUND, #minutes) do
		sum += minutes[i].Honey
		count += 1
	end
	return sum / count
end

--- The newest minute is the last bar. `count` bars show the last hour, or less when it is not over yet.
const function Bars(graph: HoneyGraph, count: number): { GraphBar }
	const minutes = graph.Minutes
	const each = KEPT / count
	const bars: { GraphBar } = {}
	local most = 0
	for i = 1, count do
		const last = #minutes - math.floor((count - i) * each)
		const first = #minutes - math.floor((count - i + 1) * each) + 1
		if last < 1 then
			continue
		end
		local sum, parts, boost = 0, 0, false
		for index = math.max(first, 1), last do
			sum += smooth(minutes, index)
			parts += 1
			boost = boost or minutes[index].Boost
		end
		const height = sum / math.max(parts, 1)
		most = math.max(most, height)
		table.insert(bars, { Height = height, Boost = boost })
	end
	for _, bar in bars do
		bar.Height = if most > 0 then bar.Height / most else 0
	end
	return bars
end

--- The bars as lines of text, for places that cannot show a picture
const function Text(bars: { GraphBar }, rows: number): string
	const lines: { string } = {}
	for row = rows, 1, -1 do
		local line = ""
		for _, bar in bars do
			--every bar with honey is at least a thin line
			const eighths = if bar.Height > 0 then math.max(math.round(bar.Height * rows * #LEVELS), 1) else 0
			const here = eighths - (row - 1) * #LEVELS
			line ..= if here <= 0 then " " else LEVELS[math.min(here, #LEVELS)]
		end
		table.insert(lines, line)
	end
	return table.concat(lines, "\n")
end

--- Honey of the best minute, and per hour on average
const function Summary(graph: HoneyGraph): (number, number)
	const minutes = graph.Minutes
	local best, sum = 0, 0
	for i, minute in minutes do
		best = math.max(best, smooth(minutes, i))
		sum += minute.Honey
	end
	return best, if #minutes > 0 then sum / #minutes * 60 else 0
end

return { New = New, Add = Add, Bars = Bars, Text = Text, Summary = Summary }
