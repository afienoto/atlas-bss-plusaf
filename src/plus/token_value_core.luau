--!strict
-- What a token is worth now, in seconds of farming, with no Roblox access. The numbers come from what the game says
-- about each ability: how much it gives, for how long, and how often it stacks.

export type TokenBuff = {
	--- Seconds that are left of it, and how many stacks there are
	Left: number,
	Stacks: number,
}
export type TokenMoment = {
	--- What is active now, by the name of the token
	Buff: (name: string) -> TokenBuff?,
	--- Boost tokens count for the next star now
	StarWaits: boolean,
	--- A star is there. It grows near flames
	Star: boolean,
}

type Effect = {
	--- Seconds it stays and how often it stacks
	Seconds: number,
	Most: number,
	--- How much more pollen one stack gives
	Gain: number,
}

--- Red pollen for a red hive. Critical hits are a third of all at this level
const EFFECTS: { [string]: Effect? } = {
	["Red Boost"] = { Seconds = 15, Most = 10, Gain = 0.2 },
	Focus = { Seconds = 20, Most = 10, Gain = 0.03 },
	--faster walking brings more of everything
	Haste = { Seconds = 20, Most = 10, Gain = 0.03 },
	Melody = { Seconds = 30, Most = 1, Gain = 0.3 },
	["Baby Love"] = { Seconds = 30, Most = 1, Gain = 1 },
	Inspire = { Seconds = 5, Most = 50, Gain = 1 },
	["Beesmas Cheer"] = { Seconds = 10, Most = 1, Gain = 0.5 },
	["Festive Blessing"] = { Seconds = 10, Most = 1, Gain = 0.4 },
}
--- The ones without a buff
const PLAIN: { [string]: number? } = {
	Scratch = 1,
	["Festive Mark"] = 4,
	["Pollen Mark"] = 2,
	["Honey Mark"] = 1,
	["Mark Surge"] = 1.5,
	["Flame Fuel"] = 1.5,
	Inferno = 1.5,
	Triangulate = 1.5,
	["Festive Gift"] = 2,
	["Fuzz Bombs"] = 1,
	["Pollen Haze"] = 1,
	Tornado = 1.5,
	["Surprise Party"] = 1,
	Rage = 0.4,
	--x2 pollen, speed and jump power
	["Bear Morph"] = 8,
}
const OTHER = 0.7
--- Tokens with the "Boost" tag. 30 of them are a star of 45 seconds with x2 to x5 red pollen
const BOOSTS: { [string]: boolean? } = { ["Red Boost"] = true, ["Blue Boost"] = true, ["White Boost"] = true }
const STAR_SHARE = 2.5
--- Flames make a star grow
const IN_STAR: { [string]: number? } = { ["Flame Fuel"] = 2, Inferno = 3 }
--- Not every second of a buff is gained: another token of the same kind may come in time
const KEPT = 0.5

--- An ability token
const function Ability(name: string?, moment: TokenMoment): number
	if not name then
		return OTHER
	end
	local value = PLAIN[name] or OTHER
	const effect = EFFECTS[name]
	if effect then
		const buff = moment.Buff(name)
		const left = if buff then math.clamp(buff.Left, 0, effect.Seconds) else 0
		const stacks = if buff and left > 0 then math.min(buff.Stacks, effect.Most) else 0
		const after = math.min(stacks + 1, effect.Most)
		const now = 1 + stacks * effect.Gain
		--one more stack for as long as they would have stayed, and all of them for the time after that
		value = (after - stacks) * effect.Gain / now * left
			+ after * effect.Gain / (1 + after * effect.Gain) * (effect.Seconds - left) * KEPT
	end
	if BOOSTS[name] then
		value = (if name == "Red Boost" then value else 0.3) + (if moment.StarWaits then STAR_SHARE else 0)
	elseif moment.Star then
		value += IN_STAR[name] or 0
	end
	return value
end

return { Ability = Ability, Other = OTHER }
