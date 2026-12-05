return {
  "akinsho/toggleterm.nvim",
  version = "*",
  cmd = { "ToggleTerm", "TermExec", "TermFloat", "TermBottom" },
  keys = {
    { [[<C-\>]], "<cmd>ToggleTerm<cr>" },
    { "<leader>tt", "<cmd>TermFloat<cr>" },
    { "<leader>tb", "<cmd>TermBottom<cr>" },
  },
  opts = {
    open_mapping = [[<C-\>]],
    shade_terminals = false,
    direction = "float",
    size = 15,
    float_opts = { border = "rounded" },
  },
  config = function(_, opts)
    require("toggleterm").setup(opts)
    local terms = require("toggleterm.terminal")
    local function toggle(id, other_id, direction, size)
      local other = terms.get(other_id)
      if other and other:is_open() then
        other:close()
      end
      require("toggleterm").toggle(id, size, nil, direction)
    end
    vim.api.nvim_create_user_command("TermFloat", function() toggle(1, 2, "float") end, {})
    vim.api.nvim_create_user_command("TermBottom", function() toggle(2, 1, "horizontal", 15) end, {})
  end,
}
