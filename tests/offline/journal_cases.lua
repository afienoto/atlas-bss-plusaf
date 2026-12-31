-- The actual journal module, loaded by check_report.py, only sees explicit observations.
local checks = 0
local function equal(actual, expected)
	checks = checks + 1
	assert(actual == expected, "journal check " .. checks .. ": " .. tostring(actual) .. " expected " .. tostring(expected))
end

local history, separate = {}, {}
local function append(kind, message)
	return Journal.Add(history, kind, "10:00", message)
end
local event = "Scorching Star started"
local first = append("Farm", event)
equal(Journal.Line(first), "10:00  " .. event)
append("Info", "Stopped farming")
append("Info", "Waiting")
local passive = append("Farm", event)
local again, fresh = Journal.Add(history, "Farm", "10:01", event)
equal(fresh, false)
equal(again, passive)
equal(again.Text, event)
equal(Journal.Line(again), "10:01  [after stop] " .. event .. "  x2")
equal(Journal.Line(first), "10:00  " .. event)
equal(Journal.Line(Journal.Add(separate, "Farm", "10:01", event)), "10:01  " .. event)
append("Warn", "Started farming")
append("Info", "Started farming later")
for i = 1, 450 do
	append("Info", "entry " .. i)
end
equal(#history, 200)
equal(history[1].Text, "entry 251")
equal(Journal.Line(append("Farm", event)), "10:00  [after stop] " .. event)
equal(Journal.Line(append("Warn", event)), "10:00  " .. event)
append("Info", "Started farming")
equal(Journal.Line(append("Farm", event)), "10:00  " .. event)
equal(Journal.Line(passive), "10:01  [after stop] " .. event .. "  x2")
for _, size in ipairs({ 199, 200, 201, 4000 }) do
	for _, duplicate in ipairs({false, true}) do
		local oversized = {}
		for i = 1, size do
			oversized[i] = { Kind = "Info", Text = tostring(i), Time = "9:00", Count = 1 }
		end
		local prior = oversized[size]
		local newest = duplicate and size or size + 1
		local current, added = Journal.Add(oversized, "Info", "9:01", tostring(newest))
		equal(added, not duplicate)
		equal(#oversized, math.min(200, newest))
		equal(current, oversized[#oversized])
		equal(prior, oversized[#oversized - (duplicate and 0 or 1)])
		equal(current.Count, duplicate and 2 or 1)
		for i, row in ipairs(oversized) do
			equal(row.Text, tostring(newest - #oversized + i))
		end
	end
end
append("Info", "Stopped farming")
for i = #history, 1, -1 do
	history[i] = nil
end
equal(Journal.Line(append("Farm", event)), "10:00  " .. event)

equal(Journal.HitText(0, 0), "no targets recorded")
equal(Journal.HitText(0, 3), "0 of 3 targets hit (0.0%)")
equal(Journal.HitText(2, 3), "2 of 3 targets hit (66.7%)")
equal(Journal.HitText(3, 3), "3 of 3 targets hit (100.0%)")
for _, v in ipairs({ -1, 0/0, math.huge, -math.huge, 1.5, "0", false, 2^53 }) do
	equal(Journal.HitText(v, 4), "target data unavailable")
	equal(Journal.HitText(0, v), "target data unavailable")
end
equal(Journal.HitText(4, 3), "target data unavailable")
equal(Journal.HitText(nil, 3), "target data unavailable")
local prefix = "Precision x2.0 on average, " .. Journal.HitText(2, 3)
for _, rate in ipairs({0, 8, 92, 100}) do
	local raw = prefix .. ", " .. rate .. "% at the first try"
	local entry = append("Farm", raw)
	equal(Journal.Line(entry), "10:00  " .. prefix .. ", " .. rate .. "% first-try confirmations")
	equal(entry.Text, raw)
	equal(Journal.Line(append("Info", raw)), "10:00  " .. raw)
end
equal(Journal.Line(append("Farm", "unrelated, 25% at the first try")), "10:00  unrelated, 25% at the first try")

local function observation(id, hit)
	return { Group = id, Hit = hit, Away = 24, Speed = 30 }
end
local function expected(complete, total)
	return string.format("Precise: groups with at least 3 hits %d of %d, 24 studs away on average, walking speed 30",
		complete, total)
end

equal(Journal.GroupText({}), nil)
equal(Journal.GroupText({ observation(0/0, true) }), "Group data unavailable")
equal(Journal.GroupText({ observation(nil, true) }), "Group data unavailable")
equal(Journal.GroupText({ { Group = 1, Away = 0/0, Speed = 10, Hit = false } }), "Group data unavailable")
equal(Journal.GroupText({ { Group = 1, Away = 30, Speed = math.huge, Hit = true } }), "Group data unavailable")
local unavailable = "Group data unavailable"
equal(Journal.GroupText(nil), unavailable)
equal(Journal.GroupText(false), unavailable)
equal(Journal.GroupText({ "missing" }), unavailable)
equal(Journal.GroupText({ false }), unavailable)
local function invalidRow(key, value)
	local row = observation(1, true)
	row[key] = value
	equal(Journal.GroupText({ observation(1, true), observation(1, true), row }), unavailable)
end
for _, key in ipairs({ "Group", "Away", "Speed", "Hit" }) do
	invalidRow(key, nil)
	for _, bad in ipairs({ "1", {}, 0/0, math.huge, -math.huge }) do
		invalidRow(key, bad)
	end
end
invalidRow("Hit", "false")
invalidRow("Hit", 0)
invalidRow("Hit", 1)
for _, key in ipairs({ "Away", "Speed" }) do
	invalidRow(key, -1)
	invalidRow(key, false)
	local row = observation(1, false)
	row[key] = 1e308
	equal(Journal.GroupText({ row, row }), unavailable)
end
equal(Journal.GroupText({ observation(1, false) }), expected(0, 1))
-- Every hit/miss arrangement for two interleaved groups of four observations.
for mask = 0, 255 do
	local records = {}
	local counts = {0, 0}
	for i = 0, 7 do
		local group = 1 + i % 2
		local hit = math.floor(mask / 2 ^ i) % 2 == 1
		if hit then
			counts[group] = counts[group] + 1
		end
		records[13 * i] = observation(group * 37, hit)
	end
	local complete = (counts[1] >= 3 and 1 or 0) + (counts[2] >= 3 and 1 or 0)
	equal(Journal.GroupText(records), expected(complete, 2))
end

-- Exercise every run length, group switch and hit combination for eight ordered rows.
-- Include group zero, missing groups, and a group that resumes after several rows.
for layout = 0, 255 do
	local records = {}
	for i = 0, 7 do
		records[i + 1] = observation(math.floor(layout / 2 ^ i) % 2, false)
	end
	local total = (layout == 0 or layout == 255) and 1 or 2
	for mask = 0, 255 do
		local counts = { [0] = 0, [1] = 0 }
		for i, record in ipairs(records) do
			record.Hit = math.floor(mask / 2 ^ (i - 1)) % 2 == 1
			if record.Hit then
				counts[record.Group] = counts[record.Group] + 1
			end
		end
		local complete = (counts[0] >= 3 and 1 or 0) + (counts[1] >= 3 and 1 or 0)
		equal(Journal.GroupText(records), expected(complete, total))
	end
end

local startCount = #history
local rows = {}
for i = 1, 240 do
	rows[i] = observation((i - 1) % 60, i % 3 ~= 0)
end
for i = 1, ROUNDS do
	equal(Journal.GroupText(rows), expected(40, 60))
	local stop = i % 2 == 1
	append("Info", stop and "Stopped farming" or "Started farming")
	equal(Journal.Line(append("Farm", event)), "10:00  " .. (stop and "[after stop] " or "") .. event)
end
equal(#history, math.min(200, startCount + ROUNDS * 2))
print(_VERSION, "journal checks", checks, "observations in repeat loop", #rows * ROUNDS)
