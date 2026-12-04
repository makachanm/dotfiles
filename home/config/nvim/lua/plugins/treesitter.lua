return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").install({
      "bash", "c", "cpp", "css", "go", "html", "javascript", "json", "lua",
      "markdown", "markdown_inline", "nix", "python", "regex", "rust", "toml",
      "typescript", "typst", "vim", "vimdoc", "yaml",
    })
  end,
}
