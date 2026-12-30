-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Show whether the current file is gitignored (and by which rule)
vim.keymap.set("n", "<leader>gk", function()
  local file = vim.fn.expand("%:p")
  local out = vim.fn.system({ "git", "-C", vim.fn.expand("%:p:h"), "check-ignore", "-v", file })
  if vim.v.shell_error == 0 then
    vim.notify("Ignored by " .. vim.trim(out), vim.log.levels.WARN)
  elseif vim.v.shell_error == 1 then
    vim.notify("Not gitignored: " .. vim.fn.expand("%:t"))
  else
    vim.notify("git check-ignore failed: " .. vim.trim(out), vim.log.levels.ERROR)
  end
end, { desc = "Git check-ignore current file" })

-- d/c delete without copying (black hole register). Use x in visual mode to cut.
-- An explicitly named register still works, e.g. "add
for _, key in ipairs({ "d", "D", "c", "C" }) do
  vim.keymap.set({ "n", "x" }, key, function()
    local is_default = vim.tbl_contains({ '"', "+", "*" }, vim.v.register)
    return (is_default and '"_' or "") .. key
  end, { expr = true, desc = key .. " without copying" })
end
