-- The runner places these checks after the text helpers, outside the game's runtime.
local checks = 0
local function equal(actual, expected)
	checks = checks + 1
	assert(actual == expected, "Failed check " .. checks)
end

local removed = "[private line removed]"
local before, after = "first\r\n", "\nlast"
for _, value in ipairs({
	"https://example.invalid/path", "HTTP://example.invalid/path?query", "https:\\/\\/example.invalid/",
	"Socket WSS://example.invalid/", "ws://example.invalid", "Cookie: private",
	"Authorization: Bearer value", "api_KEY = value", '{"access_token":"value"}', "Bearer data",
	"password: word", "WEBHOOK = hidden", ".RobloSecurity", "X-API-Key: value",
	"Secret = value", "refresh-token=value", "Set-Cookie: value", "session_id = value",
	"accessKeyId=value", "Webhook_URL: value", "AUTH=value", "private-key=value", "passwd: value",
}) do
	equal(redactLines(value), removed)
	equal(redactLines(before .. value .. after), before .. removed .. after)
	equal(redactLines(redactLines(value)), removed)
	equal(shortText("before\n" .. value .. "\nafter", 260), "before < " .. removed .. " < after")
end

for _, key in ipairs({
	"API-Key:", "Authorization: Bearer", "token=", "Session-ID = ", ".ROBLOSECURITY=",
	"https://example.invalid/ api_key=", "secret=first password:", "  Bearer ",
	"Authorization: Basic", "X-Access-Key:", "x_session_key = ",
	"ACCESS_KEY_ID =", "webhook-url:", "Auth: Basic", "private_key=", "PASSWD:",
}) do
	equal(redactLines(key .. "\r\n  \nvalue\nok"), removed .. "\r\n  \n" .. removed .. "\nok")
	equal(shortText(key .. "\r\n  \nvalue\nok", 260), removed .. " < " .. removed .. " < ok")
	equal(redactLines(key), removed)
	equal(redactLines("ordinary"), "ordinary")
end
for _, value in ipairs({
	"", "12:04:32  4 tokens", "întrerupere", "ordinary message", "Token count: 15",
	"first\r\nlast\n", "date 2026-12-30", "0 different errors (warnings not included)",
	"12:34:56  00:12:34", "10 minutes: 1B", "authentication failed", "auth status: pending",
}) do
	equal(redactLines(value), value)
end
equal(redactLines("cookie=value==\nordinary"), removed .. "\nordinary")
equal(redactLines("Authorization:\nBearer\nvalue\nok"), string.rep(removed .. "\n", 3) .. "ok")
equal(shortText("Authorization:\nBearer\nvalue", 260), table.concat({removed, removed, removed}, " < "))
equal(redactLines("Authorization:\r\n  Basic \nvalue\nok"), removed .. "\r\n" .. removed .. "\n" .. removed .. "\nok")
equal(shortText("Authorization:\n BASIC\nvalue", 260), table.concat({removed, removed, removed}, " < "))
equal(redactLines("Basic\nregular line"), "Basic\nregular line")
equal(redactLines("Authorization: Basic value==\nordinary"), removed .. "\nordinary")
equal(redactLines("basic http status 204\nbEaReR value"), "basic http status 204\n" .. removed)
equal(shortText("A" .. string.rep(" ", 65536) .. "API-KEY: value", 260), removed)
equal(shortText(" \r\n x\rstack traceback:\r  y \t\nz\nignored", 260), "x < y < z")
equal(shortText("\t \n\r  ", 260), "")
equal(shortText("Debug\n\tstack traceback:\r\n  a:1\n  b:2\n  c:3", 260), "Debug < a:1 < b:2")
equal(shortText("ok" .. string.rep(" ", 8192) .. "password=value", 260), removed)
for _, n in ipairs({ 0, 1, 2, 127, 512, 1024, 2048, 4096, 8192, 65536 }) do
	local blank = string.rep(" ", n)
	local inner = "A" .. blank .. "B"
	equal(trimLine(blank), "")
	equal(trimLine("\t" .. inner .. "  \t"), inner)
	equal(shortText(blank .. "\n" .. inner, 260), string.sub(inner, 1, 260))
end

for _, limit in ipairs({ 260, 1500 }) do
	for _, symbol in ipairs({ "a", "ă", "€", "🍯" }) do
		for offset = 0, 5 do
			local p = string.rep("x", limit - offset)
			local value = safePrefix(p .. symbol, limit)
			equal(value, p .. ((offset >= #symbol) and symbol or ""))
			equal(utf8.len(value) ~= nil, true)
		end
	end
	for _, bad in ipairs({
		string.char(255), string.char(0xed, 0xa0, 0x80), string.char(0xc0, 0x80),
		string.char(0x80), string.char(0xf4, 0x90, 0x80, 0x80), string.char(0xe2, 0x82),
	}) do
		equal(safePrefix("prefix" .. bad .. "after", limit), "prefix")
	end
end

local batch = string.rep("12:34:56  3 tokens\nAPI_Key: value\n", 200)
local masked = string.rep("12:34:56  3 tokens\n" .. removed .. "\n", 200)
local long = string.rep("🍯", 375)
local started = os.clock()
for i = 1, ROUNDS do
	equal(redactLines(batch), masked)
	equal(safePrefix(long, 1500), long)
end
print(_VERSION, "checks", checks, "rounds", ROUNDS, "CPU seconds for loop", os.clock() - started)
