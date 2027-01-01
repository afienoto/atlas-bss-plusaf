-- Starts Atlas BSS Plus. Tries the download a few times, says on the screen what went wrong, and starts the
-- copy from the last time when there is no connection to GitHub.
local URL = "https://raw.githubusercontent.com/afienoto/atlas-bss-plusaf/main/script.lua"
local COPY = "atlas/_script.lua"
local TRIES = 3

local function tell(text)
	warn("Atlas BSS Plus: " .. text)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Atlas BSS Plus",
			Text = text,
			Duration = 15,
		})
	end)
end

-- A page with an error is text as well, so look for the name
local function is_script(code)
	return type(code) == "string" and #code > 1000 and string.find(code, "Atlas BSS Plus", 1, true) ~= nil
end

local function download()
	local problem
	for try = 1, TRIES do
		local ok, code = pcall(function()
			return game:HttpGet(URL)
		end)
		if ok and is_script(code) then
			return code
		end
		problem = ok and "GitHub sent something else" or tostring(code)
		if try < TRIES then
			task.wait(try * 2)
		end
	end
	return nil, problem
end

local code, problem = download()
local start
if code then
	start, problem = loadstring(code)
end

if start then
	pcall(function()
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(COPY, code)
	end)
else
	local ok, saved = pcall(function()
		return readfile(COPY)
	end)
	if ok and is_script(saved) then
		start = loadstring(saved)
	end
	if start then
		tell("Using the copy from last time. " .. tostring(problem))
	else
		tell("Could not start. " .. tostring(problem))
	end
end

if start then
	start()
end
