--!strict
-- Finds names in a text, with no Roblox access.

const SHOWN = "Player"
const SHORTEST = 3

--- The text with every one of the names replaced. Longer names go first, one can be a part of another.
const function HideNames(text: string, names: { string }): string
	const sorted = table.clone(names)
	table.sort(sorted, function(a: string, b: string): boolean
		return #a > #b
	end)
	local result = text
	for _, name in sorted do
		if #name < SHORTEST or name == SHOWN then
			continue
		end
		local from = 1
		while true do
			const first, last = string.find(result, name, from, true)
			if not first or not last then
				break
			end
			--not inside of a longer word
			const before, after = string.sub(result, first - 1, first - 1), string.sub(result, last + 1, last + 1)
			if (first == 1 or not string.find(before, "[%w_]")) and not string.find(after, "[%w_]") then
				result = string.sub(result, 1, first - 1) .. SHOWN .. string.sub(result, last + 1)
				from = first + #SHOWN
			else
				from = last + 1
			end
		end
	end
	return result
end

return { HideNames = HideNames }
