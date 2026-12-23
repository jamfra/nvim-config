vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" })

local icons = require("utils.icons").diagnostics

local root_markers = { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" }

-- Project root for the current buffer, or nil if none is found
local function project_root()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].buftype ~= "" then
    return nil
  end
  return vim.fs.root(buf, root_markers)
end

-- Root folder name, shown only when it differs from the cwd
local function root_name()
  local root = project_root()
  if not root or vim.fs.normalize(root) == vim.fs.normalize(vim.fn.getcwd()) then
    return ""
  end
  return "󱉭 " .. vim.fs.basename(root)
end

-- Path relative to the project root (or cwd), shortened to the last 3 parts
local function pretty_path()
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    return "[No Name]"
  end
  local base = project_root() or vim.fn.getcwd()
  local path = vim.fs.relpath(base, name) or vim.fn.fnamemodify(name, ":~")

  local parts = vim.split(path, "/", { plain = true })
  if #parts > 3 then
    path = parts[1] .. "/…/" .. table.concat(parts, "/", #parts - 1)
  end
  if vim.bo.modified then
    path = path .. " [+]"
  elseif vim.bo.readonly or not vim.bo.modifiable then
    path = path .. " 󰌾"
  end
  return path
end

-- Macro recording indicator (the command line is hidden with cmdheight = 0)
local function recording()
  local reg = vim.fn.reg_recording()
  return reg == "" and "" or "󰑋 @" .. reg
end

local defaults = require("lualine.config").get_config().options.refresh.events

require("lualine").setup({
  options = {
    theme = "auto",
    globalstatus = true,
    refresh = {
      events = vim.list_extend(vim.deepcopy(defaults), { "RecordingEnter", "RecordingLeave" }),
    },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },
    lualine_c = {
      { root_name, padding = { left = 1, right = 0 } },
      { "filetype", icon_only = true, padding = { left = 1, right = 0 } },
      { pretty_path },
    },
    lualine_x = {
      { recording, color = { gui = "bold" } },
      {
        "diagnostics",
        symbols = {
          error = icons.Error,
          warn = icons.Warn,
          info = icons.Info,
          hint = icons.Hint,
        },
      },
      "diff",
    },
    lualine_y = { "progress" },
    lualine_z = { { "location", fmt = function() return "%l:%c" end } },
  },
})
