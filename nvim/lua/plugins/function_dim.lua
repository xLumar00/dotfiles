-- ====================================================================================================
-- function_dim.lua
-- Dim only function/method blocks the cursor is not inside, preserving syntax colors via SGR dim.
-- ====================================================================================================

local FUNCTION_NODES = {
  function_definition = true,
  function_declaration = true,
  function_expression = true,
  function_item = true,
  method_definition = true,
  method_declaration = true,
  constructor_declaration = true,
  arrow_function = true,
  function_def = true,
  macro_def = true,
}

local WRAPPER_NODES = {
  decorated_definition = true,
  template_declaration = true,
}

local ns = vim.api.nvim_create_namespace("function_dim")
local state = {
  enabled = true,
  win_cache = {}, ---@type table<integer, { buf: integer, tick: integer, row: integer, ranges: integer[][] }>
}

--- Define the FunctionDim highlight group using terminal SGR dim without overriding fg/bg colors.
local function set_dim_hl()
  vim.api.nvim_set_hl(0, "FunctionDim", { dim = true })
end

--- Return true when a wrapper node (e.g. Python decorator, C++ template) directly wraps a function.
---@param node TSNode
---@return boolean
local function wraps_function(node)
  for child in node:iter_children() do
    if child:named() and FUNCTION_NODES[child:type()] then
      return true
    end
  end
  return false
end

--- Return true when a Treesitter node represents a function/method block to dim or keep active.
---@param node TSNode
---@return boolean
local function is_function_node(node)
  local ntype = node:type()
  if FUNCTION_NODES[ntype] then
    return true
  end
  if WRAPPER_NODES[ntype] then
    return wraps_function(node)
  end
  return false
end

--- Convert a Treesitter node range into 0-indexed inclusive start/end buffer lines.
---@param node TSNode
---@return integer start_row, integer end_row
local function node_line_range(node)
  local r1, _, r2, c2 = node:range()
  local end_row = (c2 == 0 and r2 > r1) and (r2 - 1) or r2
  return r1, end_row
end

--- Recursively collect 0-indexed [start_row, end_row] ranges for multi-line functions not containing cursor_row.
---@param node TSNode
---@param cursor_row integer
---@param ranges integer[][]
local function collect_dimmed_ranges(node, cursor_row, ranges)
  if is_function_node(node) then
    local r1, end_row = node_line_range(node)
    if (cursor_row < r1 or cursor_row > end_row) and end_row > r1 then
      ranges[#ranges + 1] = { r1, end_row }
    end
    return
  end

  for child in node:iter_children() do
    if child:named() then
      collect_dimmed_ranges(child, cursor_row, ranges)
    end
  end
end

--- Compute dimmed function line ranges for a window/buffer at its current cursor line.
---@param win integer
---@param buf integer
---@return integer[][]
local function compute_dimmed_ranges(win, buf)
  if vim.bo[buf].buftype ~= "" then
    return {}
  end

  local ok, parser = pcall(vim.treesitter.get_parser, buf, nil, { error = false })
  if not ok or not parser then
    return {}
  end

  local trees = parser:is_valid(true) and parser:trees() or parser:parse(false)
  local tree = trees and trees[1]
  if not tree then
    return {}
  end

  local cursor_row = vim.api.nvim_win_get_cursor(win)[1] - 1
  local ranges = {}
  collect_dimmed_ranges(tree:root(), cursor_row, ranges)
  return ranges
end

--- Return cached dimmed ranges for win/buf, recomputing when buffer tick or cursor line changes.
---@param win integer
---@param buf integer
---@return integer[][]
local function get_dimmed_ranges(win, buf)
  local tick = vim.api.nvim_buf_get_changedtick(buf)
  local cursor_row = vim.api.nvim_win_get_cursor(win)[1] - 1
  local cached = state.win_cache[win]
  if cached and cached.buf == buf and cached.tick == tick and cached.row == cursor_row then
    return cached.ranges
  end

  local ranges = compute_dimmed_ranges(win, buf)
  state.win_cache[win] = {
    buf = buf,
    tick = tick,
    row = cursor_row,
    ranges = ranges,
  }
  return ranges
end

--- Trigger an efficient redraw of a single window.
---@param win integer
local function redraw_win(win)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  if vim.api.nvim__redraw then
    vim.api.nvim__redraw({ win = win, valid = false, flush = false })
  else
    vim.cmd("redraw!")
  end
end

--- Refresh cached ranges on cursor movement and redraw only if the dimmed set changed.
---@param buf integer
local function on_cursor_moved(buf)
  if not state.enabled or vim.bo[buf].buftype ~= "" then
    return
  end

  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    local prev = state.win_cache[win] and state.win_cache[win].ranges or nil
    local tick = vim.api.nvim_buf_get_changedtick(buf)
    local cursor_row = vim.api.nvim_win_get_cursor(win)[1] - 1
    local ranges = compute_dimmed_ranges(win, buf)
    state.win_cache[win] = {
      buf = buf,
      tick = tick,
      row = cursor_row,
      ranges = ranges,
    }
    if not prev or not vim.deep_equal(prev, ranges) then
      redraw_win(win)
    end
  end
end

--- Enable or disable function dimming and redraw visible windows.
---@param enable boolean
local function set_enabled(enable)
  if state.enabled == enable then
    return
  end
  state.enabled = enable
  state.win_cache = {}
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    redraw_win(win)
  end
end

local function setup()
  set_dim_hl()

  local group = vim.api.nvim_create_augroup("function_dim", { clear = true })

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = set_dim_hl,
  })

  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
    group = group,
    callback = function(ev)
      on_cursor_moved(ev.buf)
    end,
  })

  vim.api.nvim_create_autocmd({ "WinClosed", "BufDelete", "BufWipeout" }, {
    group = group,
    callback = function(ev)
      for win, entry in pairs(state.win_cache) do
        if not vim.api.nvim_win_is_valid(win) or entry.buf == ev.buf then
          state.win_cache[win] = nil
        end
      end
    end,
  })

  vim.api.nvim_set_decoration_provider(ns, {
    on_win = function(_, win, buf, top, bottom)
      if not state.enabled or vim.bo[buf].buftype ~= "" then
        return
      end
      local ranges = get_dimmed_ranges(win, buf)
      for _, range in ipairs(ranges) do
        local r1, r2 = range[1], range[2]
        if r2 >= top and r1 <= bottom then
          local start_row = math.max(r1, top)
          local end_row = math.min(r2, bottom) + 1
          vim.api.nvim_buf_set_extmark(buf, ns, start_row, 0, {
            end_row = end_row,
            end_col = 0,
            hl_group = "FunctionDim",
            priority = vim.hl.priorities.user,
            ephemeral = true,
          })
        end
      end
    end,
  })

  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "VeryLazy",
    once = true,
    callback = function()
      vim.schedule(function()
        if Snacks and Snacks.toggle then
          Snacks.toggle({
            name = "Function Dimming",
            get = function()
              return state.enabled
            end,
            set = function(val)
              set_enabled(val)
            end,
          }):map("<leader>uD")
        end
      end)
    end,
  })
end

setup()

return {}
