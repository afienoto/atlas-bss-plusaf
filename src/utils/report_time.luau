--!strict
-- Presentation only. Durations are observations in seconds, never positions or routes.
local function valid(value)
	return type(value) == "number" and value >= 0 and value < math.huge
end

local function percent(value, total)
	return math.floor(value / total * 100 + 0.5)
end

-- Round the cumulative boundaries once. Adjacent differences sum to exactly 100.
-- Grouping travel and other before adding them preserves the same total in both views.
local function split(field, convert, travel, other)
	if not (valid(field) and valid(convert) and valid(travel) and valid(other)) then
		return nil, "invalid time data"
	end
	-- Lua 5.3/5.4 can wrap integer sums. Use floating point as in Luau.
	local active = (0.0 + field) + convert
	local total = active + ((0.0 + travel) + other)
	if total == 0 then
		return nil, "no time measured"
	elseif not valid(total) then
		return nil, "invalid time data"
	end

	local a = percent(field, total)
	local b = percent(active, total)
	local c = percent(active + travel, total)
	return { field = a, convert = b - a, travel = c - b, other = 100 - c, active = active, seconds = total }, ""
end

local function Summary(field, convert, remaining)
	local parts, reason = split(field, convert, remaining, 0)
	if not parts then
		return reason
	end
	return string.format("%d%% in the field, %d%% converting, %d%% travel and other activities",
		parts.field, parts.convert, parts.travel)
end

local function Detail(field, convert, travel, other, selected)
	local parts, reason = split(field, convert, travel, other)
	if not parts then
		return reason, 0
	end
	-- Selected field time overlaps field/conversion time. Never include it in the denominator.
	local label = "selected field unavailable"
	if valid(selected) and selected <= parts.active + parts.seconds * 1e-12 then
		label = string.format("selected field %d%% (overlaps)", percent(selected, parts.seconds))
	end
	return string.format("%d%% field, %d%% converting, %d%% estimated travel, %d%% other | %s",
		parts.field, parts.convert, parts.travel, parts.other, label), parts.seconds
end

local function Duration(seconds)
	if not valid(seconds) or seconds == 0 then
		return "time unavailable"
	elseif seconds < 1 then
		return "under 1 second"
	end
	local whole = math.floor(seconds)
	local minutes, rest = math.floor(whole / 60), whole % 60
	local m = string.format("%.0f minute%s", minutes, minutes == 1 and "" or "s")
	local s = string.format("%d second%s", rest, rest == 1 and "" or "s")
	if minutes == 0 then
		return s
	end
	return rest == 0 and m or m .. " " .. s
end

return { Summary = Summary, Detail = Detail, Duration = Duration }
