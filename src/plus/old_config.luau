-- Configs from before version 2.0. They load as they are, but saving one leaves out the options that are gone. So
-- every config is copied once, and the older version can still be used with them.
const MARK = "atlas/_plus_v2.txt"
const PREFIX = "_plus30_"

--- Options that have another name now
const RENAMED: { [string]: string } = {
	fuzzbombs = "fuzz_bombs",
}

--- Copies every config that is there when version 2 starts for the first time. Returns how many, nil when it is not the
--- first time.
const function Backup(): number?
	local copied: number? = nil
	pcall(function()
		if isfile(MARK) then
			return
		end
		local count = 0
		for _, path in if isfolder("atlas") then listfiles("atlas") else {} do
			const name = string.match(path, "([^/\\]+)%.json$")
			if name and string.sub(name, 1, 1) ~= "_" then
				const text = readfile(path)
				if text ~= "{}" then
					writefile(`atlas/{PREFIX}{name}.json`, text)
					count += 1
				end
			end
		end
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(MARK, "2")
		copied = count
	end)
	return copied
end

--- Gives options their new names
const function Rename(content: { [string]: unknown })
	for old, new in RENAMED do
		if content[new] == nil then
			content[new] = content[old]
		end
	end
end

return { Backup = Backup, Rename = Rename }
