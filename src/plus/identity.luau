-- Executors give every thread a level of rights. Functions of the game run with the ones of a game script, and on
-- some executors (Delta) those stay afterwards: then the script can't write into its own window any more.

--- What the script was started with
const OWN = getthreadidentity()
const GAME = 2

const function run<A..., R...>(level: number, fn: (A...) -> R..., ...: A...): R...
	const before = getthreadidentity()
	setthreadidentity(level)
	const result = table.pack(pcall(fn :: any, ...))
	setthreadidentity(before)
	if not result[1] then
		error(result[2], 0)
	end
	return (table.unpack :: any)(result, 2, result.n)
end

--- A function that writes into the window, whatever ran before it
const function Own<A..., R...>(fn: (A...) -> R...): (A...) -> R...
	return function(...: A...): R...
		if getthreadidentity() == OWN then
			return fn(...)
		end
		return run(OWN, fn, ...)
	end
end

--- A function of the game. The rights of the thread are the same before and after it.
const function Game<A..., R...>(fn: (A...) -> R...): (A...) -> R...
	return function(...: A...): R...
		return run(GAME, fn, ...)
	end
end

return {
	Own = Own,
	Game = Game,
}
