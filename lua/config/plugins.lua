-- Loads every file in lua/plugins/. Each file installs its plugin(s) with
-- vim.pack.add() and configures them, so one plugin (or group) = one file.
local dir = vim.fn.stdpath("config") .. "/lua/plugins"

-- Sorted, so files load in the same (alphabetical) order every time
local files = {}
for name, type in vim.fs.dir(dir) do
  if type == "file" and name:sub(-4) == ".lua" then
    table.insert(files, name)
  end
end
table.sort(files)

for _, name in ipairs(files) do
  local ok, err = pcall(require, "plugins." .. name:sub(1, -5))
  if not ok then
    vim.notify("Error loading plugins/" .. name .. ":\n" .. err, vim.log.levels.ERROR)
  end
end
