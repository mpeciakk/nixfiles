require("catppuccin").setup({ flavour = "mocha", transparent_background = true })
vim.cmd.colorscheme("catppuccin")

require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

require("mini.notify").setup()
vim.notify = MiniNotify.make_notify()

require("mini.statusline").setup()

require("which-key").setup({
  preset = "modern",
  spec = {
    { "<leader>a", group = "agent" },
    { "<leader>b", group = "buffer" },
    { "<leader>c", group = "code" },
    { "<leader>f", group = "find" },
    { "<leader>g", group = "git/review" },
    { "<leader>h", group = "hunk" },
    { "<leader>q", group = "quit" },
    { "<leader>s", group = "search" },
    { "<leader>t", group = "toggle" },
  },
})
