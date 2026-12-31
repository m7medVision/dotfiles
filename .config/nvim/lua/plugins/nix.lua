return {
  -- the nix extra uses these but doesn't install them
  { "mason-org/mason.nvim", opts = { ensure_installed = { "nixfmt", "statix" } } },
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters = {
        -- Mason builds statix with cargo, so skip linting until it is available
        statix = {
          condition = function()
            return vim.fn.executable("statix") == 1
          end,
        },
      },
    },
  },
}
