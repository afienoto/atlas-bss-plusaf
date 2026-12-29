--- A module of the game that may be gone after the event. Returns nil instead of failing then.
return function(module: Instance?): any
	if not module or not module:IsA("ModuleScript") then
		return nil
	end
	const ok, result = pcall(require :: any, module)
	return if ok then result else nil
end
