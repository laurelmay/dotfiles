return {
  -- LSP keymaps
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        awk_ls = {},
        html = {},
        ['*'] = {
          keys = {
            { "<space>e", vim.diagnostic.open_float, desc = "Show diagnostic details" },
            { "<F2>", vim.lsp.buf.rename, desc = "Rename" },
            { "<leader>rn", vim.lsp.buf.rename, desc = "Rename" },

          },
        },
      },
    },
  },
}
