const Services = require("@s/services")
const path = `atlas/_vicious_{Services.LocalPlayer.UserId}.txt`

const Cache = require("@s/remotes").Cache
const DAY = 86400

--- When the daily Stingers were given the last time, by the game. Nil when it does not tell.
const function last_reward(): number?
	const ok, time = pcall(function()
		return (Cache() :: any).SystemTimes.DailyVStingers
	end)
	return if ok then tonumber(time) else nil
end

-- Kills observed on this device are for when the game does not tell about the reward.
const function today(): number
	return math.floor(workspace:GetServerTimeNow() / DAY)
end

local lastDay: number? = nil
if isfile(path) then
	const ok, value = pcall(readfile, path)
	if ok then lastDay = tonumber(value) end
end

const function record()
	lastDay = today()
	const ok, err = pcall(writefile, path, tostring(lastDay))
	if not ok then warn(`Atlas could not save the Vicious Bee kill: {err}`) end
end

return {
	Record = record,
	Claimed = function(): boolean
		const last = last_reward()
		if last then return workspace:GetServerTimeNow() - last < DAY end
		return lastDay == today()
	end,
}
