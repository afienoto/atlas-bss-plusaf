-- Pure formatting checks. The runner supplies only the reviewed ReportTime source.
local function same(actual, expected)
	assert(actual == expected, tostring(actual) .. " expected " .. tostring(expected))
end

same(ReportTime.Summary(450, 90, 60), "75% in the field, 15% converting, 10% travel and other activities")
same(ReportTime.Summary(1, 1, 1), "33% in the field, 34% converting, 33% travel and other activities")
same(ReportTime.Summary(1, 1, 4), "17% in the field, 16% converting, 67% travel and other activities")
same(ReportTime.Summary(0, 0, 0), "no time measured")
same(ReportTime.Detail(0, 0, 0, 0, 0), "no time measured")
same(ReportTime.Detail(1, 1, 1, 5, 1),
	"13% field, 12% converting, 13% estimated travel, 62% other | selected field 13% (overlaps)")
same(ReportTime.Detail(10, 0, 3, 7, 11),
	"50% field, 0% converting, 15% estimated travel, 35% other | selected field unavailable")
same(ReportTime.Detail(0.1, 0.2, 0, 0, 0.3),
	"33% field, 67% converting, 0% estimated travel, 0% other | selected field 100% (overlaps)")
same(ReportTime.Detail(1e308, 1e308, 0, 0, 0), "invalid time data")
local large = math.maxinteger or 1e19
same(ReportTime.Detail(large, large, 3, 0, large),
	"50% field, 50% converting, 0% estimated travel, 0% other | selected field 50% (overlaps)")
same(ReportTime.Detail(3, 0, large, large, 0),
	"0% field, 0% converting, 50% estimated travel, 50% other | selected field 0% (overlaps)")
same(ReportTime.Summary(nil, 1, 1), "invalid time data")
for _, value in ipairs({ -1, 0/0, math.huge, -math.huge, false, "3" }) do
	same(ReportTime.Summary(1, value, 2), "invalid time data")
	same(ReportTime.Detail(value, 1, 1, 1, 1), "invalid time data")
	same(ReportTime.Detail(1, 1, value, 1, 1), "invalid time data")
	same(ReportTime.Detail(1, 1, 1, value, 1), "invalid time data")
	same(ReportTime.Duration(value), "time unavailable")
end
for _, pair in ipairs({
	{ 0, "time unavailable" }, { 0.9, "under 1 second" }, { 1, "1 second" }, { 59.9, "59 seconds" },
	{ 60, "1 minute" }, { 61, "1 minute 1 second" }, { 120, "2 minutes" },
	{ 182, "3 minutes 2 seconds" }, { 600, "10 minutes" }, { 623.8, "10 minutes 23 seconds" },
}) do
	same(ReportTime.Duration(pair[1]), pair[2])
end

local function check(field, convert, travel, other)
	local info, elapsed = ReportTime.Detail(field, convert, travel, other, field)
	local f, c, t, o = info:match("^(%d+)%% field, (%d+)%% converting, (%d+)%% estimated travel, (%d+)%% other")
	f, c, t, o = tonumber(f), tonumber(c), tonumber(t), tonumber(o)
	same(elapsed, (field + convert) + (travel + other))
	same(f + c + t + o, 100)
	local summary = ReportTime.Summary(field, convert, travel + other)
	same(summary, string.format("%d%% in the field, %d%% converting, %d%% travel and other activities", f, c, t + o))
	local function accurate(value, shown)
		assert(math.abs(value / elapsed * 100 - shown) <= 1 + 1e-10)
		assert(value ~= 0 or shown == 0)
	end
	accurate(field, f)
	accurate(convert, c)
	accurate(travel, t)
	accurate(other, o)
end

local covered = 0
for field = 0, 12 do
	for convert = 0, 12 do
		for travel = 0, 12 do
			for other = 0, 12 do
				if field + convert + travel + other > 0 then
					check(field, convert, travel, other)
					covered = covered + 1
				end
			end
		end
	end
end
same(covered, 28560)
local repeated = ROUNDS * 20
for i = 1, repeated do
	check(i * 0.125, (i % 90) / 3, (i % 499) * 0.03, (i % 17) / 7)
end
print(_VERSION, "time breakdowns", covered, "additional fractional cases", repeated)
