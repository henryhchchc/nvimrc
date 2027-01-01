local statusline = require("mini.statusline")

local can_format = require("nvimrc.config.lsp").can_format

local function lsp_status(clients)
  local count, first, second = 0, "", ""
  for _, client in ipairs(clients) do
    if client.name ~= "typos_lsp" then
      count = count + 1
      if count == 1 then first = client.name end
      if count == 2 then second = client.name end
    end
  end
  if count == 0 then return "" end
  local names = first
  if count == 2 then names = first .. " & " .. second end
  if count > 2 then names = string.format("%d LSP Servers", count) end
  return "%@v:lua.NvimrcStatuslineLspClick@ " .. names:gsub("%%", "%%%%") .. "%X"
end

function _G.NvimrcStatuslineLspClick()
  vim.cmd.checkhealth("vim.lsp")
end

local function word_count()
  if not vim.list_contains({ "markdown", "text" }, vim.bo.filetype) then
    return ""
  end
  local mode = vim.fn.mode()
  if mode == "v" or mode == "V" or mode == "\22" then
    return string.format(" %d (sel)", vim.fn.wordcount().visual_words)
  end

  local tick = vim.api.nvim_buf_get_changedtick(0)
  local cached = vim.b.statusline_word_count
  if not cached or cached.tick ~= tick then
    cached = { tick = tick, words = vim.fn.wordcount().words }
    vim.b.statusline_word_count = cached
  end
  return string.format(" %d", cached.words)
end

statusline.setup({
  content = {
    active = function ()
      local bufnr = vim.api.nvim_get_current_buf()
      local clients = vim.lsp.get_clients({ bufnr = bufnr })
      local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })
      return statusline.combine_groups({
        { hl = mode_hl, strings = { mode } },
        {
          hl = "MiniStatuslineDevinfo",
          strings = {
            statusline.section_git({ trunc_width = 40 }),
            statusline.section_diff({ trunc_width = 75 }),
            statusline.section_diagnostics({ trunc_width = 75 }),
          },
        },
        "%<",
        { hl = "MiniStatuslineFilename", strings = { statusline.section_filename({ trunc_width = 140 }) } },
        "%=",
        {
          hl = "MiniStatuslineFileinfo",
          strings = {
            can_format(bufnr, clients) and "󰁨" or "",
            word_count(),
            statusline.section_fileinfo({ trunc_width = 120 }),
            "%l:%c",
          },
        },
        { hl = mode_hl, strings = { lsp_status(clients) } },
      })
    end,
  },
})
