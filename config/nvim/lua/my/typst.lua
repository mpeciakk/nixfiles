require("typst-preview").setup({
  dependencies_bin = { tinymist = "tinymist", websocat = "websocat" },
})

local pane_by_pdf = {}

local function herdr(args)
  local res = vim.system(vim.list_extend({ "herdr" }, args), { text = true }):wait()
  if res.code ~= 0 then
    return nil, vim.trim(res.stderr)
  end
  return res.stdout ~= "" and vim.json.decode(res.stdout) or {}
end

local function toggle_pdf_pane()
  if vim.env.HERDR_ENV ~= "1" then
    vim.notify("PDF pane needs herdr; :TypstPreview opens the browser preview", vim.log.levels.WARN)
    return
  end
  if vim.api.nvim_buf_get_name(0) == "" then
    vim.notify("PDF pane: save the file first", vim.log.levels.WARN)
    return
  end
  local pdf = vim.fn.expand("%:p:r") .. ".pdf"
  if pane_by_pdf[pdf] and herdr({ "pane", "get", pane_by_pdf[pdf] }) then
    herdr({ "pane", "close", pane_by_pdf[pdf] })
    pane_by_pdf[pdf] = nil
    return
  end
  local tdf = vim.fn.exepath("tdf")
  if tdf == "" then
    vim.notify("PDF pane: tdf not on PATH (it comes with the nixfiles wrapper)", vim.log.levels.WARN)
    return
  end
  local name = vim.fs.basename(pdf)
  if name:find("'", 1, true) then
    vim.notify("PDF pane: file name contains a quote: " .. name, vim.log.levels.WARN)
    return
  end
  if not vim.uv.fs_stat(pdf) then
    vim.cmd.write()
    local client = vim.lsp.get_clients({ bufnr = 0, name = "tinymist" })[1]
    if client then
      client:request_sync(
        "workspace/executeCommand",
        { command = "tinymist.exportPdf", arguments = { vim.api.nvim_buf_get_name(0) } },
        5000,
        0
      )
    end
    if not vim.wait(5000, function()
      return vim.uv.fs_stat(pdf) ~= nil
    end, 100) then
      vim.notify("PDF pane: no " .. name .. " after save (compile error?)", vim.log.levels.WARN)
      return
    end
  end
  local split, err =
    herdr({ "pane", "split", "--current", "--direction", "right", "--cwd", vim.fs.dirname(pdf), "--no-focus" })
  if not split then
    vim.notify("PDF pane: " .. err, vim.log.levels.ERROR)
    return
  end
  local id = split.result.pane.pane_id
  pane_by_pdf[pdf] = id
  herdr({ "pane", "run", id, ("exec '%s' '%s'"):format(tdf, name) })
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("my.typst", {}),
  pattern = "typst",
  callback = function(args)
    vim.keymap.set("n", "<leader>cp", toggle_pdf_pane, { buffer = args.buf, desc = "PDF preview (herdr pane)" })
  end,
})
