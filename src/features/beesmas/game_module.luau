const Guard = require("@s/core/identity").Game

--- A module of the game that may be gone after the event. Returns nil instead of failing then. Its functions can be
--- called like always, but do not change the rights of the thread. The second result is the module itself, for
--- looking into it or changing it.
return function(module: Instance?): (any, any)
	if not module or not module:IsA("ModuleScript") then
		return nil, nil
	end
	const ok, raw = pcall(require :: any, module)
	if not ok then
		return nil, nil
	elseif type(raw) ~= "table" then
		return raw, raw
	end

	const guarded: { [any]: any } = setmetatable({}, { __mode = "k" }) :: any
	const proxy: any = {}
	return setmetatable(
		proxy,
		{
			__index = function(_, key)
				const value = (raw :: any)[key]
				if type(value) ~= "function" then
					return value
				end
				if not guarded[value] then
					const call = Guard(value)
					guarded[value] = function(first: any, ...: any)
						--module:Function() hands over the module, not this one
						if rawequal(first, proxy) then
							return call(raw, ...)
						end
						return call(first, ...)
					end
				end
				return guarded[value]
			end,
			__iter = function()
				return next, raw
			end,
			__len = function()
				return #(raw :: any)
			end,
		} :: any
	),
		raw
end
