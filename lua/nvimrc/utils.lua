---@class nvimrc.Utils
local M = {}

---@param message string
local function notify(message)
  vim.notify(message, vim.log.levels.INFO, { title = "Option" })
end

--- @param option string
--- @param values? {[1]:any, [2]:any}
--- @param read fun(option: string): any
--- @param write fun(option: string, value: any)
local function toggle(option, values, read, write)
  if values then
    if read(option) == values[1] then
      write(option, values[2])
    else
      write(option, values[1])
    end
    notify("Set " .. option .. " to " .. tostring(read(option)))
    return
  end

  write(option, not read(option))
  notify((read(option) and "Enabled " or "Disabled ") .. option)
end

--- Toggle a buffer/window-local option. With `values`, flip between
--- `values[1]` and `values[2]`; without, flip between true and false.
--- @param option string
--- @param values? {[1]:any, [2]:any}
function M.toggle(option, values)
  toggle(option, values, function (name)
    return vim.opt_local[name]:get()
  end, function (name, value)
    vim.opt_local[name] = value
  end)
end

--- Same as `M.toggle`, for a buffer variable in `vim.b`.
--- @param option string
--- @param values? {[1]:any, [2]:any}
function M.toggle_buf_var(option, values)
  toggle(option, values, function (name)
    return vim.b[name]
  end, function (name, value)
    vim.b[name] = value
  end)
end

return M
