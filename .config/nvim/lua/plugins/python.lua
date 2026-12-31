return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- use ruff only, without pyright from the python extra
        pyright = { enabled = false },
      },
    },
  },
}
