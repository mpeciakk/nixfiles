if #vim.api.nvim_get_runtime_file("parser/nix.so", false) == 0 then
  vim.notify("nvim without the nixfiles wrapper: config skipped", vim.log.levels.WARN)
  return
end

vim.g.mapleader = " "

require("my.options")
require("my.pack")
require("my.ui")
require("my.autocmds")
require("my.lsp")
require("my.completion")
require("my.format")
require("my.editing")
require("my.navigation")
require("my.git")
require("my.agent")
require("my.typst")
