--!strict
-- Honey made on every day, with no Roblox access.

export type Days = { [string]: number }
export type DayHoney = { Day: string, Honey: number }

const KEPT = 30

--- Adds honey to a day and forgets the oldest ones. Days are written like "2026-12-29", so they sort by age.
const function Add(days: Days, day: string, honey: number)
	if honey <= 0 or honey ~= honey or honey == math.huge then
		return
	end
	days[day] = (days[day] or 0) + honey
	const names = {}
	for name in days do
		table.insert(names, name)
	end
	table.sort(names)
	for i = 1, #names - KEPT do
		days[names[i]] = nil
	end
end

--- The newest days first
const function Latest(days: Days, count: number): { DayHoney }
	const list: { DayHoney } = {}
	for day, honey in days do
		table.insert(list, { Day = day, Honey = honey })
	end
	table.sort(list, function(a: DayHoney, b: DayHoney): boolean
		return a.Day > b.Day
	end)
	while #list > count do
		table.remove(list)
	end
	return list
end

return { Add = Add, Latest = Latest }
