local augroup = vim.api.nvim_create_augroup("rice_breadcrumbs", { clear = true })
local enabled = true

local skip_ft = {
  alpha = true,
  help = true,
  ["neo-tree"] = true,
  oil = true,
  qf = true,
  Trouble = true,
  trouble = true,
  toggleterm = true,
}

-- Node types to surface in the trail: { icon, highlight group }
local kinds = {
  -- Rust
  mod_item = { "󰆧", "@module" },
  struct_item = { "󰙅", "@type" },
  enum_item = { "󰕘", "@type" },
  trait_item = { "󰜰", "@lsp.type.interface" },
  impl_item = { "󰅩", "@type" },
  function_item = { "󰊕", "@function" },
  -- C / C++
  namespace_definition = { "󰆧", "@module" },
  struct_specifier = { "󰙅", "@type" },
  class_specifier = { "󰙅", "@type" },
  enum_specifier = { "󰕘", "@type" },
  function_definition = { "󰊕", "@function" },
  -- Lua / Python / JS / TS
  function_declaration = { "󰊕", "@function" },
  method_definition = { "󰊕", "@function.method" },
  class_definition = { "󰙅", "@type" },
  class_declaration = { "󰙅", "@type" },
  -- Nix
  binding = { "󰌗", "@property" },
}

local function esc(s)
  return (s:gsub("%%", "%%%%"))
end

local function truncate(s, max)
  if vim.fn.strdisplaywidth(s) > max then
    return vim.fn.strcharpart(s, 0, max - 1) .. "…"
  end
  return s
end

local function node_text(node, buf)
  local ok, txt = pcall(vim.treesitter.get_node_text, node, buf)
  if not ok or not txt then
    return nil
  end
  return (txt:gsub("%s+", " "))
end

local function extract_c_name(node, buf)
  local cur = node:field("declarator")[1]
  while cur do
    local t = cur:type()
    if t == "identifier" or t == "field_identifier" or t == "qualified_identifier" then
      return node_text(cur, buf)
    end
    cur = cur:field("declarator")[1]
  end
end

local function extract_name(node, buf)
  local t = node:type()
  if t == "impl_item" then
    local tr = node:field("trait")[1]
    local ty = node:field("type")[1]
    if tr and ty then
      return node_text(tr, buf) .. " for " .. node_text(ty, buf)
    elseif ty then
      return node_text(ty, buf)
    end
  elseif t == "binding" then
    local attr = node:field("attrpath")[1]
    return attr and node_text(attr, buf)
  end

  local name_node = node:field("name")[1]
  if name_node then
    return node_text(name_node, buf)
  end
  if t == "function_definition" then
    return extract_c_name(node, buf)
  end
end

local function collect_crumbs(buf)
  local ok, node = pcall(vim.treesitter.get_node, { bufnr = buf })
  if not ok or not node then
    return {}
  end

  local crumbs = {}
  while node do
    local spec = kinds[node:type()]
    if spec then
      local name = extract_name(node, buf)
      if name and name ~= "" then
        table.insert(crumbs, 1, "%#" .. spec[2] .. "#" .. spec[1] .. " " .. esc(truncate(name, 32)))
      end
    end
    node = node:parent()
  end
  return crumbs
end

local function update(win)
  win = win or vim.api.nvim_get_current_win()
  if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_config(win).relative ~= "" then
    return
  end

  local buf = vim.api.nvim_win_get_buf(win)
  if not enabled or vim.bo[buf].buftype ~= "" or skip_ft[vim.bo[buf].filetype] then
    if vim.wo[win].winbar ~= "" then
      vim.wo[win].winbar = ""
    end
    return
  end

  local crumbs = collect_crumbs(buf)
  local bar = #crumbs > 0 and (" " .. table.concat(crumbs, " %#WinBarSep#› ")) or ""
  if vim.wo[win].winbar ~= bar then
    vim.wo[win].winbar = bar
  end
end

local function toggle()
  enabled = not enabled
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    vim.api.nvim_win_call(win, function()
      update(win)
    end)
  end
end

vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter", "CursorMoved", "CursorMovedI" }, {
  group = augroup,
  callback = function()
    if enabled then
      update(vim.api.nvim_get_current_win())
    end
  end,
})

vim.keymap.set("n", "<leader>cb", toggle, { silent = true, desc = "Toggle Breadcrumbs" })
