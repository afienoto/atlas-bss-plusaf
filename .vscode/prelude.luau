--!nocheck
-- Goes in front of the built script. Executors name some functions differently or do not have them, and one
-- missing function must not keep everything else from starting.

local getthreadidentity = getthreadidentity or getidentity or getthreadcontext or function()
	return 8
end
local setthreadidentity = setthreadidentity or setidentity or setthreadcontext or function() end

local setclipboard = setclipboard or toclipboard or set_clipboard or function()
	error("this executor cannot copy")
end
local identifyexecutor = identifyexecutor or getexecutorname or function()
	return "unknown executor"
end
local queue_on_teleport = queue_on_teleport or queueonteleport
local request = request or http_request or (http and http.request)
local newcclosure = newcclosure or function(fn)
	return fn
end
local clonefunction = clonefunction or clonefunc or function(fn)
	return fn
end
local WebSocket = WebSocket or {
	connect = function()
		error("this executor has no WebSocket")
	end,
}

local debug = (function()
	local native = debug
	local get_all = native.getupvalues or getupvalues
	local get = native.getupvalue or getupvalue
	return setmetatable({
		getupvalues = get_all or function()
			return {}
		end,
		getupvalue = get or get_all and function(fn, index)
			return get_all(fn)[index]
		end,
		setupvalue = native.setupvalue or setupvalue or function() end,
	}, { __index = native })
end)()

--- Some executors only let a game module be required with the identity of a game script
local require = (function()
	local native = require
	return function(module)
		local ok, result = pcall(native, module)
		if ok then
			return result
		end
		local identity = getthreadidentity()
		setthreadidentity(2)
		local ok2, result2 = pcall(native, module)
		setthreadidentity(identity)
		if ok2 then
			return result2
		end
		error(result, 2)
	end
end)()

local getconnections = (function()
	local native = getconnections or get_signal_cons
	return function(signal)
		if not native then
			return {}
		end
		local ok, list = pcall(native, signal)
		return if ok and type(list) == "table" then list else {}
	end
end)()

local firesignal = firesignal
	or function(signal, ...)
		for _, connection in getconnections(signal) do
			if connection.Function then
				task.spawn(connection.Function, ...)
			elseif connection.Fire then
				connection:Fire(...)
			end
		end
	end

--- Functions "hooked" without a real hookfunction. Only event_handler looks in here.
local replaced = setmetatable({}, { __mode = "k" })
local hookfunction, restorefunction, isfunctionhooked = (function()
	local native = hookfunction or replaceclosure
	local works = false
	if native then
		pcall(function()
			local function probe()
				return 1
			end
			native(probe, function()
				return 2
			end)
			works = probe() == 2
		end)
	end

	if not works then
		_G.atlas_replaced = replaced
		return function(fn, with)
			replaced[fn] = with
			return function() end
		end, function(fn)
			replaced[fn] = nil
		end, function(fn)
			return replaced[fn] ~= nil
		end
	end

	_G.atlas_replaced = nil
	local originals = setmetatable({}, { __mode = "k" })
	local native_restore, native_check = restorefunction, isfunctionhooked
	return function(fn, with)
		local original = native(fn, with)
		originals[fn] = original
		return original
	end, function(fn)
		local original = originals[fn]
		originals[fn] = nil
		if native_restore then
			native_restore(fn)
		elseif original then
			native(fn, original)
		end
	end, function(fn)
		if native_check then
			return native_check(fn)
		end
		return originals[fn] ~= nil
	end
end)()

--- Settings live in memory when the executor has no files, so they are only lost at the end
local isfile, isfolder, readfile, writefile, makefolder, listfiles, delfile = (function()
	if writefile and readfile and isfile then
		return isfile,
			isfolder or function()
				return true
			end,
			readfile,
			writefile,
			makefolder or function() end,
			listfiles or function()
				return {}
			end,
			delfile or function() end
	end

	local files = {}
	return function(path)
		return files[path] ~= nil
	end, function()
		return true
	end, function(path)
		return files[path] or error("no such file")
	end, function(path, text)
		files[path] = text
	end, function() end, function(folder)
		local list = {}
		for path in files do
			if path:sub(1, #folder + 1) == folder .. "/" then
				table.insert(list, path)
			end
		end
		return list
	end, function(path)
		files[path] = nil
	end
end)()

--- The function the game runs for a RemoteEvent, to watch or replace what it gets. The build puts it where Atlas
--- takes the first connection. Without getconnections or a function in it, this listens to the event itself: then the
--- script still sees everything, only hiding effects does not work.
local function event_handler(signal)
	local ours = _G.atlas_replaced
	if not ours then
		for _, connection in getconnections(signal) do
			local ok, fn = pcall(function()
				return connection.Function
			end)
			if ok and type(fn) == "function" then
				return fn
			end
		end
	end

	local own
	own = function(...)
		local handler = if ours then ours[own] else nil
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
