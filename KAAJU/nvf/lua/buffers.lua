-- Buffer delete that keeps the window layout and asks before losing changes
local function smart_bufdelete()
  local buf = vim.api.nvim_get_current_buf()

  -- Terminal, help, quickfix etc: plain delete (asks if a job is still running)
  if vim.bo[buf].buftype ~= "" then
    pcall(vim.cmd, "confirm bdelete")
    return
  end

  if vim.bo[buf].modified then
    local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
    local choice =
      vim.fn.confirm(("Save changes to %s?"):format(name ~= "" and name or "[No Name]"), "&Yes\n&No\n&Cancel")
    if choice == 1 then
      local ok, err = pcall(vim.cmd.write)
      if not ok then
        vim.notify(err, vim.log.levels.ERROR)
        return
      end
    elseif choice ~= 2 then
      return
    end
  end

  -- Prefer the alternate buffer, otherwise any other listed one
  local target
  local alt = vim.fn.bufnr("#")
  if alt > 0 and alt ~= buf and vim.fn.buflisted(alt) == 1 then
    target = alt
  else
    for _, b in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
      if b.bufnr ~= buf then
        target = b.bufnr
        break
      end
    end
  end
  target = target or vim.api.nvim_create_buf(true, false)

  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.api.nvim_win_set_buf(win, target)
  end

  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_delete(buf, { force = true })
  end
end

vim.keymap.set("n", "<leader>bd", smart_bufdelete, { silent = true, desc = "Close Current Buffer" })
