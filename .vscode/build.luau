--!nocheck
local fs = require("@lune/fs")
local process = require("@lune/process")
local downgrade = require("./downgrade")

local function run(cmd: string, args: { string })
	-- stylua: ignore start
	local res = process.exec(cmd, args, { stdio = "inherit" })
	if not res.ok then process.exit(res.code) end
end

run("lune", {
	"run",
	".vscode/gen_config_types.luau",
	"src/ui_schema",
	"src/core/config.types.luau",
	"src/ui_modals/schema/duped_tokens.luau",
	"src/ui_modals/schema/farm_priorities.luau",
	"src/ui_modals/schema/lobs.luau",
	"src/ui_modals/schema/materials.luau",
	"src/ui_modals/schema/memory_match.luau",
	"src/ui_modals/schema/petal_priorities.luau",
	"src/ui_modals/schema/priority_tokens.luau",
	"src/ui_modals/schema/smiley.luau",
	"src/ui_modals/schema/stickers.luau",
	"src/plus/ui/modals/rbc_bees.luau",
	"src/plus/ui/modals/rbc_materials.luau",
	"src/plus/ui/modals/rbc_upgrades.luau",
	"src/plus/ui/pages/home.luau",
	"src/plus/ui/pages/farming.luau",
	"src/plus/ui/pages/hive.luau",
	"src/plus/ui/pages/beesmas.luau",
	"src/plus/ui/pages/combat.luau",
	"src/plus/ui/pages/quests.luau",
	"src/plus/ui/pages/toys.luau",
	"src/plus/ui/pages/rbc.luau",
	"src/plus/ui/pages/settings.luau",
	"src/plus/ui/pages/config.luau",
})

run("lune", { "run", ".vscode/pack_mesh.luau" })
run("lune", { "run", ".vscode/gen_task_requires.luau" })
run("lune", { "run", ".vscode/gen_types.luau" })

run("darklua", { "process", "-c", "darklua.dev.json", "src/main.luau", "dist/dev.luau" })
run("darklua", { "process", "-c", "darklua.json", "src/main.luau", "dist/script.luau" })

local outputs = { "dist/dev.luau", "dist/script.luau" }
local watcher = string.format("%q", downgrade(fs.readFile("src/listeners/events/watcher.luau")))

if fs.isFile("priv/mesh_editor/main.luau") then
	run("darklua", { "process", "-c", "darklua.dev.json", "priv/mesh_editor/main.luau", "dist/mesh_editor.luau" })
	table.insert(outputs, "dist/mesh_editor.luau")
end

for _, path in outputs do
	local code = fs.readFile(path)
	code = code:gsub(
		'const ReplicatedStorage%s*=%s*game:GetService%("ReplicatedStorage"%)',
		"const ReplicatedStorage = Services.ReplicatedStorage"
	)
	code = code:gsub("\n[ \t]*\n[ \t\n]*", "\n\n")
	code = code:gsub("[ \t]+\n", "\n")

	code = code:gsub("[\"']__WATCHER_SOURCE__[\"']", function()
		return watcher
	end)

	--executors differ in what they give for a connection, see event_handler in the prelude
	local found
	code, found = code:gsub("getconnections%(([%w_%.]+%.OnClientEvent)%)%[1%]%.Function", "event_handler(%1)")
	assert(found >= 15, `only {found} game events found, did Atlas change how it gets them?`)

	--the prelude goes after the license, where the code starts
	local _, license_end = code:find("--%[%[.-%]%]\n")
	assert(license_end, "no license in the build")
	local prelude = fs.readFile(".vscode/prelude.luau"):gsub("%-%-[^\n]*", "")
	code = code:sub(1, license_end) .. prelude .. code:sub(license_end + 1)
	code = downgrade(code):gsub("\n\n+", "\n")
	fs.writeFile(path, code)
end

fs.writeFile("version.txt", (fs.readFile("src/build_title.luau"):match('"(.-)"')) .. "\n")
--the file the loadstring in the readme downloads
fs.writeFile("script.lua", fs.readFile("dist/script.luau"))
