-- Markdown: extends LazyVim's `lang.markdown` extra (rendering, marksman, lint, preview).
local lint_config = vim.fn.stdpath("config") .. "/.markdownlint.yaml"

local function is_markdown(buf)
  return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].filetype:find("^markdown") ~= nil
end

-- Turn the visual selection into [selection](clipboard URL), leaving registers alone.
local function link_selection()
  local url = vim.trim(vim.fn.getreg("+"))
  if not url:find("^%a[%w+.-]*://%S+$") then
    return vim.notify("Clipboard does not contain a URL", vim.log.levels.WARN)
  end
  local mode = vim.fn.mode()
  if mode ~= "v" then
    return vim.notify("Select text with v first", vim.log.levels.WARN)
  end
  local from, to = vim.fn.getpos("v"), vim.fn.getpos(".")
  local region = vim.fn.getregionpos(from, to, { type = mode })
  local first, last = region[1][1], region[#region][2]
  -- Insert the end first so the start position stays valid.
  vim.api.nvim_buf_set_text(0, last[2] - 1, last[3], last[2] - 1, last[3], { "](" .. url .. ")" })
  vim.api.nvim_buf_set_text(0, first[2] - 1, first[3] - 1, first[2] - 1, first[3] - 1, { "[" })
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
end

-- Wrap the visual selection in a marker such as ** or `.
local function wrap(marker)
  return function()
    local mode = vim.fn.mode()
    if mode ~= "v" then
      return vim.notify("Select text with v first", vim.log.levels.WARN)
    end
    local region = vim.fn.getregionpos(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
    local first, last = region[1][1], region[#region][2]
    vim.api.nvim_buf_set_text(0, last[2] - 1, last[3], last[2] - 1, last[3], { marker })
    vim.api.nvim_buf_set_text(0, first[2] - 1, first[3] - 1, first[2] - 1, first[3] - 1, { marker })
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
  end
end

local ft = { "markdown", "markdown.mdx" }

return {
  -- Lint: use relaxed defaults, for both diagnostics and fix-on-save.
  {
    "mfussenegger/nvim-lint",
    opts = { linters = { ["markdownlint-cli2"] = { args = { "--config", lint_config, "-" } } } },
  },
  {
    "stevearc/conform.nvim",
    opts = { formatters = { ["markdownlint-cli2"] = { prepend_args = { "--config", lint_config } } } },
  },
  { "mason-org/mason.nvim", opts = { ensure_installed = { "prettier" } } },

  -- No inline diagnostic text in markdown. Signs remain; <leader>cd shows the message.
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      local default = opts.diagnostics.virtual_text
      opts.diagnostics.virtual_text = function(_, buf)
        return not is_markdown(buf) and default
      end
    end,
  },

  { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "latex" } } },

  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      heading = { icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " } },
      checkbox = {
        enabled = true,
        custom = {
          todo = { raw = "[~]", rendered = "󰥔 ", highlight = "RenderMarkdownWarn" },
        },
      },
      pipe_table = { preset = "round" },
      latex = { enabled = false }, -- snacks.image renders math
    },
  },

  -- Inline images, Mermaid diagrams and LaTeX math (kitty graphics, works through tmux).
  { "folke/snacks.nvim", opts = { image = { enabled = true } } },

  -- List continuation, renumbering and checkboxes.
  {
    "bullets-vim/bullets.vim",
    ft = ft,
    init = function()
      vim.g.bullets_enabled_file_types = ft
      vim.g.bullets_checkbox_markers = " ~x"
      vim.g.bullets_set_mappings = 0 -- its default <leader>x clashes with LazyVim's
      vim.g.bullets_custom_mappings = {
        { "imap", "<cr>", "<Plug>(bullets-newline)" },
        { "nmap", "o", "<Plug>(bullets-newline)" },
        { "imap", "<C-t>", "<Plug>(bullets-demote)" },
        { "imap", "<C-d>", "<Plug>(bullets-promote)" },
        { "nmap", "<leader>mx", "<Plug>(bullets-toggle-checkbox)" },
        { "nmap", "<leader>mn", "<Plug>(bullets-renumber)" },
        { "vmap", "<leader>mn", "<Plug>(bullets-renumber)" },
      }
    end,
  },

  -- Paste clipboard images into assets/ next to the file.
  {
    "HakonHarnes/img-clip.nvim",
    cmd = "PasteImage",
    opts = { default = { relative_to_current_file = true, drag_and_drop = { enabled = false } } },
    keys = { { "<leader>mp", "<cmd>PasteImage<cr>", ft = ft, desc = "Paste Image" } },
  },

  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        -- no `cond` here: which-key evaluates it once at startup, not per buffer
        { "<leader>m", group = "markdown", mode = { "n", "x" } },
      },
    },
    keys = {
      { "<leader>mb", wrap("**"), mode = "x", ft = ft, desc = "Bold" },
      { "<leader>mi", wrap("_"), mode = "x", ft = ft, desc = "Italic" },
      { "<leader>mc", wrap("`"), mode = "x", ft = ft, desc = "Inline Code" },
      { "<leader>ml", link_selection, mode = "x", ft = ft, desc = "Link to Clipboard URL" },
    },
  },
}
