return {
  "lewis6991/gitsigns.nvim",
  opts = {
    on_attach = function(buf)
      local gs = require("gitsigns")
      local map = function(lhs, rhs) vim.keymap.set("n", lhs, rhs, { buffer = buf }) end
      map("]c", function() gs.nav_hunk("next") end)
      map("[c", function() gs.nav_hunk("prev") end)
      map("<leader>hp", gs.preview_hunk)
      map("<leader>hs", gs.stage_hunk)
      map("<leader>hr", gs.reset_hunk)
      map("<leader>hb", gs.blame_line)
    end,
  },
}
