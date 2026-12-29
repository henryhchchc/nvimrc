local parsers = require("nvimrc.parsers")

vim.treesitter.language.register("latex", "plaintex")
vim.treesitter.language.register("robots_txt", "robots")

-- Neovim bundles diff. The comment parser is only used for injections.
local enabled = { diff = true }
for _, parser in ipairs(parsers) do
  if parser ~= "comment" and parser ~= "markdown_inline" then
    enabled[parser] = true
  end
end

vim.api.nvim_create_autocmd("User", {
  pattern = "TSUpdate",
  callback = function ()
    require("nvim-treesitter.parsers").lean = {
      install_info = {
        url = "https://github.com/Julian/tree-sitter-lean",
        queries = "queries",
      },
    }
  end,
})

---@param bufnr integer
local function start(bufnr)
  if not vim.api.nvim_buf_is_loaded(bufnr) then return end
  local lang = vim.treesitter.language.get_lang(vim.bo[bufnr].filetype)
  if not lang or not enabled[lang] then return end

  local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
  if not ok or not parser then
    return
  end

  vim.treesitter.start(bufnr)
  vim.bo[bufnr].indentexpr = require("nvim-treesitter").indentexpr
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("nvimrc_treesitter", { clear = true }),
  callback = function (event) start(event.buf) end,
})

local syncing = false
vim.api.nvim_create_user_command("TSParsersSync", function ()
  if syncing then
    vim.notify("Tree-sitter parser sync is already running", vim.log.levels.INFO)
    return
  end
  local async = require("nvim-treesitter.async")
  local treesitter = require("nvim-treesitter")
  syncing = true

  local cflags = vim.env.CFLAGS
  local cc = vim.env.CC
  local cxx = vim.env.CXX
  local libdir = vim.env.TREE_SITTER_LIBDIR
  local task = async.arun(function ()
    vim.env.CFLAGS = (cflags and cflags .. " " or "") .. "-O3 -flto=full"
    if vim.fn.executable("mold") == 1 then
      vim.env.CFLAGS = vim.env.CFLAGS .. " -fuse-ld=mold"
    end
    if vim.fn.executable("clang") == 1 then
      vim.env.CC = "clang"
    end
    if vim.fn.executable("clang++") == 1 then
      vim.env.CXX = "clang++"
    end

    -- Bypass CLI cache cleanup, which races when ~/.cache points to ~/Library/Caches.
    vim.env.TREE_SITTER_LIBDIR = vim.fn.tempname()

    if async.await(treesitter.update(parsers)) == false then return false end
    if async.await(treesitter.install(parsers)) == false then return false end

    local configured = require("nvim-treesitter.config").norm_languages(parsers)
    -- Only inspect managed parsers; Neovim's bundled parsers live in $VIMRUNTIME.
    local unlisted = vim.tbl_filter(function (parser)
      return not vim.list_contains(configured, parser)
    end, treesitter.get_installed())
    if #unlisted > 0 then
      return async.await(treesitter.uninstall(unlisted))
    end
    return true
  end)

  ---@param err any
  ---@param success boolean?
  local function finished(err, success)
    vim.env.CFLAGS = cflags
    vim.env.CC = cc
    vim.env.CXX = cxx
    vim.env.TREE_SITTER_LIBDIR = libdir
    syncing = false
    if err or success == false then
      vim.notify("Tree-sitter parser sync failed: " .. tostring(err or "see :messages"),
        vim.log.levels.ERROR)
      return
    end
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
      start(bufnr)
      require("nvimrc.config.folding").refresh(bufnr)
    end
    vim.notify("Tree-sitter parsers are up to date", vim.log.levels.INFO)
  end

  task:await(vim.schedule_wrap(finished))
end, { desc = "Update configured Tree-sitter parsers and uninstall unlisted ones" })
