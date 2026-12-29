--!strict
-- Compares versions like "Atlas BSS Plus v1.3.0-plus.8", with no Roblox access.

const function parse(title: string): { number }?
	const major, minor, patch, plus = string.match(title, "v(%d+)%.(%d+)%.(%d+)%-plus%.(%d+)")
	if not major then
		return nil
	end
	const parts = {}
	for i, text in { major, minor, patch, plus } do
		parts[i] = tonumber(text) or 0
	end
	return parts
end

--- False when one of them is not a release, like a build of a branch
const function Newer(theirs: string, mine: string): boolean
	const a, b = parse(theirs), parse(mine)
	if not a or not b then
		return false
	end
	for i = 1, 4 do
		if a[i] ~= b[i] then
			return a[i] > b[i]
		end
	end
	return false
end

const function Name(title: string): string
	return string.match(title, "v[%d%.]+%-plus%.%d+") or "unknown version"
end

return { Newer = Newer, Name = Name }
