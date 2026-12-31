-- oil.nvim is the default file explorer: directories open as editable buffers.
-- The Snacks tree stays available on <leader>fe / <leader>fE.
return {
  {
    "folke/snacks.nvim",
    opts = { explorer = { enabled = false } }, -- don't hijack directory buffers
    keys = { { "<leader>e", false }, { "<leader>E", false } },
  },
  {
    "stevearc/oil.nvim",
    lazy = false, -- must be loaded to take over `nvim <dir>`
    dependencies = { "nvim-mini/mini.icons" },
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Oil (parent dir)" },
      { "<leader>e", "<cmd>Oil<cr>", desc = "Oil (current file's dir)" },
      {
        "<leader>E",
        function()
          require("oil").open(LazyVim.root())
        end,
        desc = "Oil (root dir)",
      },
    },
    opts = {
      delete_to_trash = true,
      watch_for_changes = true,
      view_options = { show_hidden = true },
      keymaps = {
        -- Keep tmux navigation (<C-h>/<C-l>) and save (<C-s>, which applies edits).
        ["<C-h>"] = false,
        ["<C-l>"] = false,
        ["<C-s>"] = false,
        ["gv"] = { "actions.select", opts = { vertical = true }, desc = "Open in vertical split" },
        ["gh"] = { "actions.select", opts = { horizontal = true }, desc = "Open in horizontal split" },
        ["gR"] = "actions.refresh",
        ["q"] = { "actions.close", mode = "n" },
      },
    },
  },
}
