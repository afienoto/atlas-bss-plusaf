--!strict
-- Puts a ready-made config together, with no Roblox access.

export type Value = boolean | number | string | { [string]: boolean? }
export type Values = { [string]: Value? }

const function copy(value: Value?): Value?
	return if type(value) == "table" then table.clone(value) else value
end

--- The options of the player with the ones of the preset over them. What the player set up for windows, webhook,
--- quests and so on stays. `off` are options that never come from a config: they are always written as off.
const function Merge(current: Values, defaults: Values, preset: Values, off: { [string]: boolean? }): Values
	const result: Values = {}
	for id, default in defaults do
		local value = current[id]
		if preset[id] ~= nil and type(preset[id]) == type(default) then
			value = preset[id]
		end
		if off[id] then
			value = false
		end
		if value ~= nil then
			result[id] = copy(value)
		end
	end
	return result
end

--- The nectars in the order of a preset, as options
const function Nectars(order: { { read Name: string, read Minimum: number } }): Values
	const options: Values = {}
	for priority, nectar in order do
		const key = `planters_nectar_{string.lower(nectar.Name)}`
		options[key] = true
		options[key .. "_p"] = priority
		options[key .. "_min"] = nectar.Minimum
	end
	return options
end

return { Merge = Merge, Nectars = Nectars }
