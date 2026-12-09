return {
  "akinsho/toggleterm.nvim",
  version = "*",
  cmd = { "ToggleTerm", "TermExec", "TermBottom" },
  opts = {
    shade_terminals = false,
    direction = "horizontal",
    size = 15,
  },
  config = function(_, opts)
    require("toggleterm").setup(opts)
    vim.api.nvim_create_user_command("TermBottom", function()
      require("toggleterm").toggle(2, 15, nil, "horizontal")
    end, {})
  end,
}
