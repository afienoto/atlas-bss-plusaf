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
	"src/ui_modals/schema/blooms.luau",
	"src/ui_modals/schema/duped_tokens.luau",
	"src/ui_modals/schema/lobs.luau",
	"src/ui_modals/schema/materials.luau",
	"src/ui_modals/schema/memory_match.luau",
	"src/ui_modals/schema/petals.luau",
	"src/ui_modals/schema/rbc_bees.luau",
	"src/ui_modals/schema/rbc_materials.luau",
	"src/ui_modals/schema/rbc_upgrades.luau",
	"src/ui_modals/schema/smiley.luau",
	"src/ui_modals/schema/stickers.luau",
})
run("lune", { "run", ".vscode/gen_types.luau" })
run("lune", { "run", ".vscode/gen_task_requires.luau" })

run("lune", { "run", ".vscode/pack_mesh.luau" })
run("darklua", { "process", "-c", "darklua.dev.json", "src/main.luau", "dist/dev.luau" })
run("darklua", { "process", "-c", "darklua.json", "src/main.luau", "dist/script.luau" })

local outputs = { "dist/dev.luau", "dist/script.luau" }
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

	--the prelude goes after the license, where the code starts
	local _, license_end = code:find("--%[%[.-%]%]\n")
	assert(license_end, "no license in the build")
	local prelude = fs.readFile(".vscode/prelude.luau"):gsub("%-%-[^\n]*", "")
	code = code:sub(1, license_end) .. prelude .. code:sub(license_end + 1)
	code = downgrade(code):gsub("\n\n+", "\n")
	fs.writeFile(path, code)
end

--the file the loadstring in the readme downloads
fs.writeFile("script.lua", fs.readFile("dist/script.luau"))
--what a running script compares itself with
fs.writeFile("version.txt", (fs.readFile("src/build_title.luau"):match('"(.-)"')) .. "\n")
