local base = { fg = "#e6e6e6", bg = "#242424" }
local mid = { fg = "#b0b0b0", bg = "#1c1c1c" }

local function mode_theme(a)
  return { a = a, b = base, c = mid, x = mid, y = base, z = base }
end

local theme = {
  normal = mode_theme({ fg = "#121212", bg = "#89b4fa", gui = "bold" }),
  insert = mode_theme({ fg = "#121212", bg = "#a6e3a1", gui = "bold" }),
  visual = mode_theme({ fg = "#121212", bg = "#cba6f7", gui = "bold" }),
  replace = mode_theme({ fg = "#121212", bg = "#f38ba8", gui = "bold" }),
  command = mode_theme({ fg = "#121212", bg = "#f9e2af", gui = "bold" }),
  terminal = mode_theme({ fg = "#121212", bg = "#94e2d5", gui = "bold" }),
  inactive = mode_theme({ fg = "#787878", bg = "#101010" }),
}

local plugin_names = {
  ["neo-tree"] = "Neo-tree",
  toggleterm = "ToggleTerm",
  DiffviewFiles = "Diffview",
  DiffviewFileHistory = "Diffview History",
  TelescopePrompt = "Telescope",
  lazy = "Lazy",
  noice = "Noice",
  notify = "Notify",
  checkhealth = "Checkhealth",
  help = "Help",
  qf = "Quickfix",
}

local function filename()
  local ft = vim.bo.filetype
  if plugin_names[ft] then
    return plugin_names[ft]
  end
  if vim.bo.buftype ~= "" then
    return ft ~= "" and ft or vim.bo.buftype
  end
  local name = vim.fn.expand("%:~:.")
  if name == "" then
    name = "[No Name]"
  end
  local flags = (vim.bo.modified and " [+]" or "") .. ((vim.bo.readonly or not vim.bo.modifiable) and " [RO]" or "")
  return name .. flags
end

local cached_branch = ""
local function resolve_git_head(dir)
  local dotgit = vim.fs.find(".git", { path = dir, upward = true })[1]
  if not dotgit then
    return ""
  end
  local head_path = dotgit .. "/HEAD"
  if vim.fn.isdirectory(dotgit) == 0 then
    local f = io.open(dotgit, "r")
    local line = f and f:read("*l") or ""
    if f then f:close() end
    local gitdir = line:match("^gitdir:%s*(.+)$")
    if not gitdir then
      return ""
    end
    if not gitdir:match("^/") then
      gitdir = vim.fs.dirname(dotgit) .. "/" .. gitdir
    end
    head_path = gitdir .. "/HEAD"
  end
  local f = io.open(head_path, "r")
  if not f then
    return ""
  end
  local head = f:read("*l") or ""
  f:close()
  return head:match("^ref: refs/heads/(.+)$") or head:sub(1, 7)
end

local function update_branch()
  local dir = vim.bo.buftype == "" and vim.fn.expand("%:p:h") or ""
  if dir == "" then
    dir = vim.fn.getcwd()
  end
  cached_branch = resolve_git_head(dir)
end

local function branch()
  local b = vim.b.gitsigns_head
  if b and b ~= "" then
    return b
  end
  if cached_branch == "" then
    update_branch()
  end
  return cached_branch
end

return {
  "nvim-lualine/lualine.nvim",
  lazy = false,
  init = function()
    vim.api.nvim_create_autocmd({ "VimEnter", "BufEnter", "DirChanged", "FocusGained" }, {
      callback = update_branch,
    })
  end,
  opts = {
    options = {
      theme = theme,
      globalstatus = true,
      icons_enabled = false,
      section_separators = "",
      component_separators = "|",
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = {},
      lualine_c = { filename },
      lualine_x = {},
      lualine_y = {},
      lualine_z = { branch, "location", "progress" },
    },
  },
}
