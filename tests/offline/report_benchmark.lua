-- Only compare the two trim operations directly. The summary includes privacy checks and clipping.
local function referenceTrim(line)
	return string.match(line, "^%s*(.-)%s*$") or line
end

local function summary(line)
	return shortText(line, 260)
end

local function measure(label, spaces, fn, line, expected)
	local samples = {}
	assert(fn(line) == expected)
	for i = 1, 21 do
		local start = os.clock()
		local result = fn(line)
		samples[i] = 1000 * (os.clock() - start)
		assert(result == expected)
	end
	table.sort(samples)
	print(string.format("%s,%s,%d,%d,%.6f,%.6f,%.6f",
		_VERSION, label, spaces, #samples, samples[11], samples[20], samples[21]))
end

print("engine,scope,spaces,samples,medianMs,p95Ms,maxMs")
for _, n in ipairs({ 512, 1024, 2048, 4096, 8192, 16384, 65536, 262144 }) do
	local text = "A" .. string.rep(" ", n) .. "B"
	local line = "\t" .. text .. "  \t"
	-- Keep the quadratic reference bounded. Large samples only use the updated functions.
	if n <= 8192 then
		measure("referenceTrim", n, referenceTrim, line, text)
	end
	measure("updatedTrim", n, trimLine, line, text)
	measure("updatedShort", n, summary, line, string.sub(text, 1, 260))
end
