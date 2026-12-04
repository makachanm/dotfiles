return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim" },
  lazy = false,
  keys = { { "<C-b>", "<cmd>Neotree toggle<cr>" } },
  opts = {
    filesystem = {
      follow_current_file = { enabled = true },
      use_libuv_file_watcher = true,
      filtered_items = { visible = true },
    },
    default_component_configs = {
      icon = { folder_closed = "+", folder_open = "-", folder_empty = " ", default = " " },
      git_status = {
        symbols = {
          added = "A", modified = "M", deleted = "D", renamed = "R",
          untracked = "?", ignored = "!", unstaged = "", staged = "S", conflict = "C",
        },
      },
    },
  },
  init = function()
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function() vim.cmd("Neotree show") end,
    })
  end,
}
