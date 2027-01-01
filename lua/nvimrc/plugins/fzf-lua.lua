local fzf

local function picker(name)
  return function ()
    if not fzf then
      fzf = require("fzf-lua")

      fzf.setup({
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
    end
    fzf[name]()
  end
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
