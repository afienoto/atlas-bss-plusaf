--!strict
-- Formatting for existing journal entries. No timers, game state or network access.
local KEPT = 200

local function Add(entries, kind, time, text)
	local size = #entries
	local last = entries[size]
	local repeated = last and last.Kind == kind and last.Text == text
	local keep = repeated and KEPT or KEPT - 1
	if size > keep then
		-- Leave room for the new line without shifting the history once per discarded entry.
		table.move(entries, size - keep + 1, size, 1)
		for i = size, KEPT + 1, -1 do
			entries[i] = nil
		end
		size = keep
	end
	if repeated then
		last.Count = last.Count + 1
		last.Time = time
		return last, false
	end

	-- Carry the most recent explicit boundary past the history limit.
	local afterStop = last and last.AfterStop
	if kind == "Info" then
		if text == "Stopped farming" then
			afterStop = true
		elseif text == "Started farming" then
			afterStop = nil
		end
	end
	local entry = { Kind = kind, Time = time, Text = text, Count = 1 }
	if afterStop then
		entry.AfterStop = true
	end
	entries[size + 1] = entry
	return entry, true
end

local function Line(entry)
	local text = entry.Text
	if entry.Kind == "Farm" then
		if string.sub(text, 1, 11) == "Precision x" and string.find(text, " targets hit", 1, true) then
			text = string.gsub(text, ", (%d%d?%d?%%) at the first try$", ", %1 first-try confirmations")
		end
		if entry.AfterStop then
			text = "[after stop] " .. text
		end
	end
	local suffix = entry.Count > 1 and ("  x" .. entry.Count) or ""
	return entry.Time .. "  " .. text .. suffix
end

local function HitText(hit, seen)
	if type(hit) ~= "number" or type(seen) ~= "number"
		or hit < 0 or hit > seen or seen >= 2 ^ 53 or hit % 1 ~= 0 or seen % 1 ~= 0
	then
		return "target data unavailable"
	end
	if seen == 0 then
		return "no targets recorded"
	end
	return string.format("%.0f of %.0f targets hit (%.1f%%)", hit, seen, hit / seen * 100)
end

-- A zero records a group with only misses. Only the third hit counts towards complete.
local function GroupText(seen)
	local hits = {}
	local total, complete, count, away, speed = 0, 0, 0, 0.0, 0.0
	for _, target in pairs(seen) do
		local id = target.Group
		if id == nil or id ~= id then
			return "Group data unavailable"
		end
		local n = hits[id]
		if n == nil then
			total = total + 1
			n = 0
		end
		if target.Hit then
			n = n + 1
			if n == 3 then
				complete = complete + 1
			end
		end
		hits[id] = n
		count = count + 1
		away = away + target.Away
		speed = speed + target.Speed
	end
	if count == 0 then
		return nil
	end
	if not (away >= 0 and away < math.huge and speed >= 0 and speed < math.huge) then
		return "Group data unavailable"
	end
	return string.format(
		"Precise: groups with at least 3 hits %d of %d, %.0f studs away on average, walking speed %.0f",
		complete, total, away / count, speed / count
	)
end

return { Add = Add, Line = Line, HitText = HitText, GroupText = GroupText }
