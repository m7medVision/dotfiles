return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- use vtsls only: Mason's tsc (TypeScript 7) also ships a language server, which
        -- mason-lspconfig would enable alongside it and duplicate every result
        tsc = { enabled = false },
      },
    },
  },
}
