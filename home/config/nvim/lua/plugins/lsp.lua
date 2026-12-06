return {
  "neovim/nvim-lspconfig",
  lazy = false,
  config = function()
    vim.lsp.config("lua_ls", {
      settings = {
        Lua = {
          runtime = { version = "LuaJIT" },
          workspace = { library = { vim.env.VIMRUNTIME } },
        },
      },
    })
    vim.lsp.enable({
      "clangd", "tinymist", "nil_ls", "lua_ls", "basedpyright", "gopls",
      "rust_analyzer", "bashls", "ts_ls", "jsonls", "html", "cssls",
      "yamlls", "taplo",
    })
    vim.diagnostic.config({ virtual_text = true })
    vim.o.completeopt = "menuone,noselect,popup,fuzzy"
    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client:supports_method("textDocument/completion") then
          vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
        end
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = args.buf })
      end,
    })
  end,
}
