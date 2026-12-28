--!nocheck
local fs = require("@lune/fs")
local process = require("@lune/process")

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
	"src/ui_modals/schema/smiley.luau",
	"src/ui_modals/schema/stickers.luau",
	"src/ui_modals/schema/token_priority.luau",
})
run("lune", { "run", ".vscode/gen_types.luau" })
run("lune", { "run", ".vscode/gen_task_requires.luau" })

run("darklua", { "process", "-c", "darklua.dev.json", "src/main.luau", "dist/dev.luau" })
run("darklua", { "process", "-c", "darklua.json", "src/main.luau", "dist/script.luau" })

local outputs = { "dist/dev.luau", "dist/script.luau" }
if fs.isFile("priv/mesh_editor/main.luau") then
	run("darklua", { "process", "-c", "darklua.dev.json", "priv/mesh_editor/main.luau", "dist/mesh_editor.luau" })
	table.insert(outputs, "dist/mesh_editor.luau")
end

-- Keep the attribution in standalone bundles even when darklua strips comments.
local credit = assert(fs.readFile("src/movement/storm_data.luau"):match("^(.-)return {"))
for _, path in outputs do
	local code = fs.readFile(path)
	code = code:gsub(
		'const ReplicatedStorage%s*=%s*game:GetService%("ReplicatedStorage"%)',
		"const ReplicatedStorage = Services.ReplicatedStorage"
	)
	code = code:gsub("\n[ \t]*\n[ \t\n]*", "\n\n")
	code = code:gsub("[ \t]+\n", "\n")
	if path == "dist/script.luau" or path == "dist/dev.luau" then
		code = credit .. code
	end
	fs.writeFile(path, code)
end
