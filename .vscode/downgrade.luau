--!nocheck
-- Turns the built script into syntax that older Luau versions understand, and drops indentation.
-- `const` only exists since Luau 0.711. An executor with an older one refuses the whole file, and
-- loadstring then returns nil without showing anything.

--- Length of the literal or comment that starts at `i`, nil when there is none
local function skip(code: string, i: number): number?
	local char = code:sub(i, i)
	if char == "-" and code:sub(i, i + 1) == "--" then
		local level = code:match("^%-%-%[(=*)%[", i)
		if level then
			local _, last = code:find("]" .. level .. "]", i, true)
			return (last or #code) - i + 1
		end
		return (code:find("\n", i, true) or #code + 1) - i
	elseif char == "[" then
		local level = code:match("^%[(=*)%[", i)
		if level then
			local _, last = code:find("]" .. level .. "]", i, true)
			return (last or #code) - i + 1
		end
	elseif char == '"' or char == "'" then
		local j = i + 1
		while code:sub(j, j) ~= char do
			j += if code:sub(j, j) == "\\" then 2 else 1
			assert(j <= #code, "string without an end")
		end
		return j - i + 1
	end
	return nil
end

return function(code: string): string
	local out = {}
	local i = 1
	local from = 1
	--braces inside of an interpolated string, 0 is its text
	local stack: { number } = {}

	local function flush(upto: number, replacement: string?, continue_at: number)
		table.insert(out, code:sub(from, upto))
		if replacement then
			table.insert(out, replacement)
		end
		from = continue_at
		i = continue_at
	end

	while i <= #code do
		local depth = stack[#stack]
		if depth == 0 then
			local j = code:find("[`{\\]", i)
			assert(j, "interpolated string without an end")
			local char = code:sub(j, j)
			if char == "\\" then
				i = j + 2
			elseif char == "`" then
				table.remove(stack)
				i = j + 1
			else
				stack[#stack] = 1
				i = j + 1
			end
			continue
		end

		local j = code:find("[%-%[\"'`{}\nc]", i)
		if not j then
			break
		end
		i = j
		local char = code:sub(j, j)
		local length = skip(code, j)
		if length then
			i = j + length
		elseif char == "`" then
			table.insert(stack, 0)
			i = j + 1
		elseif char == "{" and depth then
			stack[#stack] = depth + 1
			i = j + 1
		elseif char == "}" and depth then
			--back in the text of the string when this was the last one
			stack[#stack] = depth - 1
			i = j + 1
		elseif char == "\n" then
			local _, last = code:find("^[ \t]+", j + 1)
			if last then
				flush(j, nil, last + 1)
			else
				i = j + 1
			end
		elseif code:find("^const%s+[%a_]", j) and not code:sub(math.max(j - 1, 1), j - 1):find("[%w_%.:]") then
			flush(j - 1, "local", j + 5)
		else
			i = j + 1
		end
	end
	table.insert(out, code:sub(from))
	return table.concat(out)
end
