local group = vim.api.nvim_create_augroup("my", {})

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.hl.on_yank()
  end,
})

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "TermLeave" }, {
  group = group,
  callback = function()
    vim.schedule(function()
      if vim.fn.getcmdwintype() == "" then
        vim.cmd.checktime()
      end
    end)
  end,
})

local treesitter_indents_better = {
  javascript = true,
  javascriptreact = true,
  nix = true,
  python = true,
  typescript = true,
  typescriptreact = true,
}

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(args)
    if not pcall(vim.treesitter.start, args.buf) then
      return
    end
    if treesitter_indents_better[vim.bo[args.buf].filetype] then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
