-- Compare the previous two-pass report with the current summary on identical local records.
local function reference(records)
	local groups, count, away, speed = {}, 0, 0, 0
	for _, row in pairs(records) do
		local group = groups[row.Group] or { Count = 0, Hit = 0 }
		groups[row.Group] = group
		group.Count = group.Count + 1
		group.Hit = group.Hit + (row.Hit and 1 or 0)
		count = count + 1
		away = away + row.Away
		speed = speed + row.Speed
	end
	local total, complete = 0, 0
	for _, group in pairs(groups) do
		total = total + 1
		complete = complete + (group.Hit >= 3 and 1 or 0)
	end
	return string.format(
		"Precise: groups with at least 3 hits %d of %d, %.0f studs away on average, walking speed %.0f",
		complete, total, away / count, speed / count
	)
end

local function allocated(fn, rows, expected)
	collectgarbage("collect")
	collectgarbage("stop")
	local before = collectgarbage("count")
	local result = fn(rows)
	local delta = collectgarbage("count") - before
	collectgarbage("restart")
	assert(result == expected)
	return delta
end

-- Leave the collector on during timing. Measure allocation separately, for one call.
local function sample(fn, rows, expected, stats, batch)
	collectgarbage("collect")
	local start = os.clock()
	local result
	for i = 1, batch do
		result = fn(rows)
	end
	local elapsed = (os.clock() - start) * 1000 / batch
	assert(result == expected)
	table.insert(stats.cpu, elapsed)
	if #stats.cpu <= 5 then
		table.insert(stats.heap, allocated(fn, rows, expected))
	end
end

print("engine,rows,groups,method,samples,batch,medianMs,p95Ms,maxMs,medianLuaKiB")
for _, case in ipairs({ {240, 60}, {2400, 600}, {24000, 6000}, {24000, 1}, {24000, 24000} }) do
	local n, size = case[1], case[2]
	local rows = {}
	for i = 1, n do
		rows[i] = { Group = ((i - 1) % size) * 7, Hit = i % 5 ~= 0, Away = i % 29, Speed = i % 38 }
	end
	local expected = reference(rows)
	assert(Journal.GroupText(rows) == expected)
	local old, new = { cpu = {}, heap = {} }, { cpu = {}, heap = {} }
	local batch = math.max(1, math.floor(12000 / n))
	for i = 1, 61 do
		if i % 2 == 1 then
			sample(reference, rows, expected, old, batch)
			sample(Journal.GroupText, rows, expected, new, batch)
		else
			sample(Journal.GroupText, rows, expected, new, batch)
			sample(reference, rows, expected, old, batch)
		end
	end
	for _, stats in ipairs({old, new}) do
		table.sort(stats.cpu)
		table.sort(stats.heap)
		print(string.format("%s,%d,%d,%s,%d,%d,%.6f,%.6f,%.6f,%.3f", _VERSION, n, size,
			stats == old and "reference" or "current", #stats.cpu, batch,
			stats.cpu[31], stats.cpu[58], stats.cpu[61], stats.heap[3]))
	end
end
