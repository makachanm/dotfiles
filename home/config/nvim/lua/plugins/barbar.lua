local function apply_highlights()
  local hl = vim.api.nvim_set_hl
  local states = {
    Current = { fg = "#e6e6e6", bg = "#242424", dim = "#b0b0b0", sign = "#555555", mod = "#e6e6e6", bold = true },
    Visible = { fg = "#b0b0b0", bg = "#1c1c1c", dim = "#787878", sign = "#3c3c3c", mod = "#e6e6e6", bold = false },
    Inactive = { fg = "#787878", bg = "#101010", dim = "#555555", sign = "#3c3c3c", mod = "#b0b0b0", bold = false },
  }
  for name, c in pairs(states) do
    local prefix = "Buffer" .. name
    hl(0, prefix, { fg = c.fg, bg = c.bg, bold = c.bold })
    hl(0, prefix .. "Btn", { fg = c.dim, bg = c.bg })
    hl(0, prefix .. "Mod", { fg = c.mod, bg = c.bg, bold = c.bold })
    hl(0, prefix .. "ModBtn", { fg = c.mod, bg = c.bg, bold = c.bold })
    hl(0, prefix .. "Pin", { fg = c.fg, bg = c.bg, bold = c.bold })
    hl(0, prefix .. "PinBtn", { fg = c.fg, bg = c.bg, bold = c.bold })
    hl(0, prefix .. "Sign", { fg = c.sign, bg = c.bg })
    hl(0, prefix .. "SignRight", { fg = c.sign, bg = c.bg })
    hl(0, prefix .. "Target", { fg = "#f38ba8", bg = c.bg, bold = true })
  end

  hl(0, "BufferTabpageFill", { fg = "#787878", bg = "#101010" })
  hl(0, "BufferTabpages", { fg = "#b0b0b0", bg = "#101010" })
  hl(0, "BufferTabpagesSep", { fg = "#3c3c3c", bg = "#101010" })
  hl(0, "BufferScrollArrow", { fg = "#e6e6e6", bg = "#101010", bold = true })
  hl(0, "BufferOffset", { fg = "#b0b0b0", bg = "#101010", bold = true })
end

-- Safe offset sync for neo-tree (avoids barbar's upstream sidebar_filetypes BufWinLeave nil-side bug)
local function setup_sidebar_offset(group)
  local prev_left, prev_right = 0, 0
  local scheduled = false

  local function sync()
    scheduled = false
    local ok, api = pcall(require, "barbar.api")
    if not ok then
      return
    end
    local left, right = 0, 0
    local mid = math.floor(vim.o.columns / 2)
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.api.nvim_win_is_valid(win) then
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].filetype == "neo-tree" then
          local w = vim.api.nvim_win_get_width(win)
          if vim.api.nvim_win_get_position(win)[2] < mid then
            left = left + w
          else
            right = right + w
          end
        end
      end
    end
    if left ~= prev_left then
      prev_left = left
      api.set_offset(left, "", nil, "left")
    end
    if right ~= prev_right then
      prev_right = right
      api.set_offset(right, "", nil, "right")
    end
  end

  local function schedule_sync()
    if not scheduled then
      scheduled = true
      vim.schedule(sync)
    end
  end

  vim.api.nvim_create_autocmd({ "BufWinEnter", "WinClosed", "WinResized", "VimResized", "TabEnter", "BufWipeout" }, {
    group = group,
    callback = schedule_sync,
  })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "neo-tree",
    callback = schedule_sync,
  })
  schedule_sync()
end

return {
  "romgrk/barbar.nvim",
  version = "^1.0.0",
  lazy = false,
  dependencies = { "lewis6991/gitsigns.nvim" },
  init = function()
    vim.g.barbar_auto_setup = false
  end,
  opts = {
    animation = false,
    tabpages = false,
    maximum_padding = 1,
    minimum_padding = 1,
    exclude_ft = { "neo-tree", "qf", "snacks_dashboard" },
    icons = {
      buffer_index = false,
      buffer_number = false,
      button = "x",
      separator = { left = "|", right = "" },
      separator_at_end = false,
      modified = { button = "*" },
      pinned = { button = "!", filename = true },
      filetype = { enabled = false },
      scroll = { left = "<", right = ">" },
      inactive = {
        separator = { left = "|", right = "" },
      },
    },
  },
  config = function(_, opts)
    require("barbar").setup(opts)
    local group = vim.api.nvim_create_augroup("BarbarUser", { clear = true })
    apply_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = group,
      callback = apply_highlights,
    })
    setup_sidebar_offset(group)
  end,
}
