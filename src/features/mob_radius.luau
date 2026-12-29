--!strict
-- How far to stay from the mobs that live in the fields, with no Roblox access. A mob hits within the radius
-- of its attack (from the monster data of the game), the rest is for the time it takes to react.

const REACT = 3
const ATTACK: { [string]: number } = {
	Ladybug = 10,
	["Rhino Beetle"] = 10,
	Spider = 14,
	Mantis = 14,
	Scorpion = 13,
	Werewolf = 13,
}

--- Studs to keep, nil for everything that is not one of these mobs
return function(name: string): number?
	for mob, radius in ATTACK do
		if string.find(name, mob, 1, true) == 1 then
			return radius + REACT
		end
	end
	return nil
end
