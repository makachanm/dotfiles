return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
  opts = {
    use_icons = false,
    icons = { folder_closed = "+", folder_open = "-" },
    signs = { fold_closed = ">", fold_open = "v", done = "x" },
    hooks = {
      diff_buf_win_enter = function(_, winid)
        vim.wo[winid].wrap = false
        vim.wo[winid].scrollbind = true
        vim.wo[winid].cursorbind = true
      end,
    },
  },
  config = function(_, opts)
    require("diffview").setup(opts)
    vim.uv.new_timer():start(10000, 10000, vim.schedule_wrap(function()
      if require("diffview.lib").get_current_view() then
        vim.cmd("DiffviewRefresh")
      end
    end))
  end,
}
