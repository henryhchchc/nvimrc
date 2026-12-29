local settings = {
  texlab = {
    build = {
      executable = "latexmk",
      -- Set `$pdf_mode` in latexmkrc to enable PDF output.
      args = { "-interaction=nonstopmode", "-synctex=1", "%f" },
      onSave = true,
    },
    chktex = {
      onEdit = false,
      onOpenAndSave = true,
    },
    diagnosticsDelay = 100,
    formatterLineLength = 0,
  },
}
if vim.fn.executable("displayline") == 1 then
  settings.texlab.build.forwardSearchAfter = true
  -- Use [Darkline](https://github.com/anomalyco/darkline) on macOS for forward search.
  settings.texlab.forwardSearch = {
    executable = "darkline",
    args = { "synctex", "forward", "--open", "--source", "%f", "--line", "%l", "%p" },
  }
end

---@type vim.lsp.Config
return {
  cmd = { "texlab" },
  filetypes = { "tex" },
  root_markers = { ".git/", ".latexmkrc" },
  settings = settings,
}
