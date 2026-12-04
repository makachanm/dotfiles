return {
  "nvim-telescope/telescope.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = "Telescope",
  keys = {
    { "<leader>ff", "<cmd>Telescope find_files<cr>" },
    { "<leader>fg", "<cmd>Telescope live_grep<cr>" },
  },
  opts = {
    defaults = {
      file_ignore_patterns = { "^%.git/" },
    },
    pickers = {
      find_files = { hidden = true },
    },
  },
}
