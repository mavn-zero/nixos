-- <leader>r: run the project (or the current Python file) in a bottom split
local function find_up(names)
  local path = vim.api.nvim_buf_get_name(0)
  local start = path ~= "" and vim.fs.dirname(path) or vim.fn.getcwd()
  local found = vim.fs.find(names, { upward = true, path = start })[1]
  return found and vim.fs.dirname(found)
end

local function run()
  if vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= "" then
    vim.cmd("update")
  end

  local cmd, cwd
  cwd = find_up({ "Cargo.toml" })
  if cwd then
    cmd = { "cargo", "run" }
  else
    cwd = find_up({ "Makefile", "makefile" })
    if cwd then
      cmd = { "make" }
    elseif vim.bo.filetype == "python" then
      local file = vim.api.nvim_buf_get_name(0)
      if file ~= "" then
        cmd, cwd = { "python3", file }, vim.fs.dirname(file)
      end
    end
  end

  if not cmd then
    vim.notify("Nothing to run here", vim.log.levels.WARN)
    return
  end
  if vim.fn.executable(cmd[1]) == 0 then
    vim.notify(cmd[1] .. " is not on PATH", vim.log.levels.ERROR)
    return
  end

  vim.cmd("botright 15new")
  vim.bo.bufhidden = "wipe"
  vim.fn.jobstart(cmd, { term = true, cwd = cwd })
  vim.keymap.set("n", "q", "<cmd>bwipeout!<CR>", { buffer = true, desc = "Close Run Output" })
end

vim.keymap.set("n", "<leader>r", run, { desc = "Run Project" })
