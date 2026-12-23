-- Custom tabline, no plugin. Shown only when there are 2+ tabs (showtabline = 1).
-- Each tab is a trapezoid: left/right edges slant outward going down.
local M = {}

local LEFT = "\u{e0ba}" -- lower-right triangle: left edge, wider at the bottom
local RIGHT = "\u{e0b8}" -- lower-left triangle: right edge, wider at the bottom
local PAD = "   "
local MAX_LEN = 20

local function set_highlights()
  local ok, colors = pcall(function()
    return require("solarized-osaka.colors").setup()
  end)
  local c = ok and colors or {}
  local active_bg = c.yellow or "#b28500"
  local active_fg = c.base4 or "#ffffff"
  local inactive_bg = c.base02 or "#073642"
  local inactive_fg = c.base0 or "#9eabac"

  local hl = vim.api.nvim_set_hl
  hl(0, "TabLineActive", { fg = active_fg, bg = active_bg, bold = true })
  hl(0, "TabLineActiveSep", { fg = active_bg, bg = "NONE" })
  hl(0, "TabLineInactive", { fg = inactive_fg, bg = inactive_bg })
  hl(0, "TabLineInactiveSep", { fg = inactive_bg, bg = "NONE" })
  hl(0, "TabLineFill", { bg = "NONE" })
end

-- Label for a tab: name of its active window's buffer, with [+] and icon
local function label(tab)
  local buf = vim.api.nvim_win_get_buf(vim.api.nvim_tabpage_get_win(tab))
  local path = vim.api.nvim_buf_get_name(buf)
  local name, icon

  if vim.bo[buf].buftype == "terminal" then
    name = "[Terminal]"
  elseif path == "" then
    name = "[No Name]"
  else
    name = vim.fs.basename(path)
    if vim.fn.strchars(name) > MAX_LEN then
      name = vim.fn.strcharpart(name, 0, MAX_LEN - 3) .. "…"
    end
    local has_icons, icons = pcall(require, "mini.icons")
    if has_icons then
      icon = icons.get("file", path)
    end
  end

  local parts = {}
  if vim.bo[buf].modified then
    table.insert(parts, "[+]")
  end
  if icon then
    table.insert(parts, icon)
  end
  table.insert(parts, name)
  -- Escape % so file names can't inject statusline items
  return (table.concat(parts, " "):gsub("%%", "%%%%"))
end

function M.render()
  local current = vim.api.nvim_get_current_tabpage()
  local out = {}

  for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local group = tab == current and "TabLineActive" or "TabLineInactive"
    table.insert(out, table.concat({
      "%" .. i .. "T", -- make the tab clickable
      "%#" .. group .. "Sep#" .. LEFT,
      "%#" .. group .. "#" .. PAD .. label(tab) .. PAD,
      "%#" .. group .. "Sep#" .. RIGHT,
    }))
  end

  return table.concat(out) .. "%#TabLineFill#%T"
end

function M.setup()
  set_highlights()
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("user_tabline", { clear = true }),
    callback = set_highlights,
  })
  vim.o.showtabline = 1
  vim.o.tabline = "%!v:lua.require'utils.tabline'.render()"
end

return M
