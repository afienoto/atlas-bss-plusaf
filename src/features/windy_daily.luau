-- How many Windy Bees were killed today on this device.
const UserId = require("@s/services").LocalPlayer.UserId
const PATH = `atlas/_windy_{UserId}.txt`

const function today(): number
	return math.floor(workspace:GetServerTimeNow() / 86400)
end

local day, kills = 0, 0
if isfile(PATH) then
	const ok, text = pcall(readfile, PATH)
	if ok then
		const saved_day, saved_kills = string.match(text, "^(%d+) (%d+)$")
		day, kills = tonumber(saved_day) or 0, tonumber(saved_kills) or 0
	end
end

const function Count(): number
	return if day == today() then kills else 0
end

const function Record()
	kills = Count() + 1
	day = today()
	pcall(writefile, PATH, `{day} {kills}`)
end

return { Count = Count, Record = Record }
