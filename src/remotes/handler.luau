--- The function the game runs for a RemoteEvent, to watch or replace what it gets.
--- Without getconnections or a function in it, this listens to the event itself: then the script still sees
--- everything, only hiding effects does not work.
return function(signal: RBXScriptSignal<...any>): (...any) -> ...any
	const replaced = (_G :: any).atlas_replaced
	if not replaced then
		for _, connection: any in getconnections(signal) do
			const ok, fn = pcall(function()
				return connection.Function
			end)
			if ok and type(fn) == "function" then
				return fn
			end
		end
	end

	local own: (...any) -> ...any
	own = function(...: any): ...any
		const handler = if replaced then replaced[own] else nil
		if handler then
			return handler(...)
		end
		return nil
	end
	signal:Connect(function(...)
		own(...)
	end)
	return own
end
