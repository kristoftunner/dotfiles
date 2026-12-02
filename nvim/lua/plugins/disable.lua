return {
  {
    "folke/snacks.nvim",
    opts = {
      scroll = { enabled = false },
    },
  },
  { "folke/ts-comments.nvim", enabled = false },
  { "windwp/nvim-ts-autotag", enabled = false },
  { "folke/noice.nvim", enabled = false },
  -- no markdownlint diagnostics (comes from the lang.markdown extra)
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.markdown = {}
      opts.linters_by_ft["markdown.mdx"] = {}
    end,
  },
}
