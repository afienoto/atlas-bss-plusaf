-- Shots of Mechsquitos that are on the way: the game tells where and when they come down.
export type RobotShot = { X: number, Z: number, At: number }

const shots: { RobotShot } = {}
const KEEP = 0.5

--- `at` is the time by os.clock
const function Add(pos: Vector3, at: number)
	table.insert(shots, { X = pos.X, Z = pos.Z, At = at })
end

--- The ones that are not over yet
const function List(): { RobotShot }
	const now = os.clock()
	for i = #shots, 1, -1 do
		if now > shots[i].At + KEEP then
			table.remove(shots, i)
		end
	end
	return shots
end

return { Add = Add, List = List }
