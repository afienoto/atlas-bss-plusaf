-- Counts something per day on this device, like bosses or challenges.
const UserId = require("@s/services").LocalPlayer.UserId

export type DailyCount = { Count: () -> number, Record: () -> () }

const function today(): number
	return math.floor(workspace:GetServerTimeNow() / 86400)
end

return function(name: string): DailyCount
	const path = `atlas/_{name}_{UserId}.txt`
	local day, count = 0, 0
	if isfile(path) then
		const ok, text = pcall(readfile, path)
		if ok then
			const saved_day, saved_count = string.match(text, "^(%d+) (%d+)$")
			day, count = tonumber(saved_day) or 0, tonumber(saved_count) or 0
		end
	end

	const function Count(): number
		return if day == today() then count else 0
	end

	return {
		Count = Count,
		Record = function()
			count = Count() + 1
			day = today()
			pcall(writefile, path, `{day} {count}`)
		end,
	}
end
