return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {
          cmd = { "clangd", "--background-index", "--clang-tidy=false", "--pch-storage=memory", "--log=error",
            -- ask the real compiler from compile_commands.json for its system includes, otherwise clangd 14 picks the
            -- newest installed GCC (13) whose C++20 headers it cannot parse
            "--query-driver=/usr/bin/g++*" },
        },
        ruff = {
          init_options = {
            settings = {
              lineLength = 120,
            },
          },
        },
        basedpyright = {
          settings = {
            basedpyright = {
              analysis = {
                typeCheckingMode = "standard",
              },
            },
          },
        },
      },
    },
  },
}
