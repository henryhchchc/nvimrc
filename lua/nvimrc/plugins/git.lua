---@param bufnr integer
local function git_signs_on_attach(bufnr)
  local gs = require("gitsigns")
  ---@param key string
  ---@param func function
  ---@param desc string
  local function bufnmap(key, func, desc)
    vim.keymap.set("n", key, func, { buf = bufnr, desc = desc })
  end

  -- A buffer can be displayed in both diff and ordinary windows.
  local function hunk_map(key, action, desc)
    bufnmap(key, function ()
      if vim.wo.diff then
        local count = vim.v.count > 0 and tostring(vim.v.count) or ""
        vim.cmd.normal({ count .. key, bang = true })
      else
        action()
      end
    end, desc)
  end

  hunk_map("[c", function () gs.nav_hunk("prev", { target = "all" }) end, "Git Previous Hunk")
  hunk_map("]c", function () gs.nav_hunk("next", { target = "all" }) end, "Git Next Hunk")
  hunk_map("do", gs.preview_hunk_inline, "Git Preview Hunk Inline")
  hunk_map("dp", gs.reset_hunk, "Git Restore Hunk")
  bufnmap("dO", gs.stage_hunk, "Git Stage/Unstage Hunk")
  bufnmap("<leader>ghS", gs.stage_buffer, "Git Stage Buffer")
  bufnmap("<leader>ghR", gs.reset_buffer, "Git Reset Buffer")
  bufnmap("<leader>ghd", gs.diffthis, "Git Diffthis")
end

require("gitsigns").setup({
  signs = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
    untracked = { text = "▎" },
  },
  current_line_blame = true,
  numhl = true,
  on_attach = git_signs_on_attach,
})
