---@class nvimrc.Folding
local M = {}

---@param bufnr integer
function M.refresh(bufnr)
  if not vim.api.nvim_buf_is_loaded(bufnr) then return end
  ---@type string|function
  local expression = "0"
  ---@type string|function
  local foldtext = vim.go.foldtext
  if #vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/foldingRange" }) > 0 then
    expression = vim.lsp.foldexpr
    foldtext = vim.lsp.foldtext
  else
    local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
    if ok and parser then expression = vim.treesitter.foldexpr end
  end
  for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
    vim.wo[win][0].foldexpr = expression
    vim.wo[win][0].foldtext = foldtext
  end
end

return M
