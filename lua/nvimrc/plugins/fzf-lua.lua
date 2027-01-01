local fzf = require("fzf-lua")

local function diff_height(edit)
  if not edit then return 14 end -- The server may resolve the edit after selection.

  local lines = 0
  for _, change in pairs(edit.documentChanges or edit.changes or {}) do
    if change.kind then
      lines = lines + 4 -- File creation, deletion or rename.
    else
      lines = lines + 5 -- File headers and spacing.
      for _, text_edit in ipairs(change.edits or change) do
        local range = text_edit.range
        local removed = range["end"].line - range.start.line + 1
        local added = vim.fn.count(text_edit.newText, "\n") + 1
        -- Estimate one hunk per edit with three context lines on each side.
        lines = lines + 7 + removed + added
      end
    end
  end
  return lines
end

local function select_window(opts, items)
  if opts.kind ~= "codeaction" then
    return { width = 0.6, height = math.min(#items + 4, math.floor(vim.o.lines * 0.5)) }
  end

  local preview = 4
  for _, item in ipairs(items) do
    preview = math.max(preview, diff_height(item.action.edit))
  end
  local height = math.ceil(math.max((preview + 2) / 0.65, (#items + 4) / 0.35))
  return {
    width = 0.6,
    height = math.min(height, math.floor(vim.o.lines * 0.8)),
    preview = { layout = "vertical", vertical = "down:65%" },
  }
end

fzf.setup({
  ui_select = function (opts, items)
    return { no_hide = true, winopts = select_window(opts, items) }
  end,
  defaults = {
    file_ignore_patterns = { "%.git/" },
  },
  files = {
    hidden = false,
    previewer = false,
    winopts = { width = 0.75, height = 0.8, title = " Search Project Files " },
  },
  helptags = {
    actions = { ["enter"] = fzf.actions.help_vert },
  },
})

local function picker(name)
  return function () fzf[name]() end
end

local keys = {
  { "<leader>ff", "files", "Find Files" },
  { "<leader>fg", "live_grep", "Live Grep" },
  { "<leader>fb", "buffers", "Find Buffer" },
  { "<leader>fh", "helptags", "Find Help" },
  { "<leader>fd", "diagnostics_workspace", "List Diagnostics" },
  { "<leader>fm", "manpages", "Find Man Pages" },
  { "gs", "lsp_document_symbols", "Document Symbols" },
  { "gS", "lsp_workspace_symbols", "Workspace Symbols" },
}

for _, key in ipairs(keys) do
  vim.keymap.set("n", key[1], picker(key[2]), { desc = key[3] })
end
