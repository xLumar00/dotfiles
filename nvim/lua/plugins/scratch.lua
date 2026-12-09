-- ====================================================================================================
-- scratch.lua
-- Named scratch buffers and one-key paste from <leader>S.
-- ====================================================================================================

--- Resolve filetype from a buffer (defaulting to current buffer), falling back to markdown.
---@param bufnr? integer
---@return string
local function buf_ft(bufnr)
  local bo = vim.bo[bufnr or 0]
  if bo.buftype == "" and bo.filetype ~= "" then
    return bo.filetype
  end
  return "markdown"
end

--- Build Snacks.scratch options scoped by name and filetype rather than cwd/branch.
---@param name string
---@param ft string
---@return snacks.scratch.Config
local function named_scratch_opts(name, ft)
  return {
    name = name,
    id = name .. ":" .. ft,
    ft = ft,
    filekey = { cwd = false, branch = false, count = false },
  }
end

--- Prompt for a scratch name and invoke callback with the trimmed non-empty name.
---@param on_name fun(name: string)
local function prompt_name(on_name)
  vim.ui.input({ prompt = "Scratch name: " }, function(input)
    local name = input and vim.trim(input) or ""
    if name ~= "" then
      on_name(name)
    end
  end)
end

--- Open a new or existing named scratch buffer.
---@param ft? string
local function open_named_scratch(ft)
  local target_ft = ft or buf_ft()
  prompt_name(function(name)
    Snacks.scratch.open(named_scratch_opts(name, target_ft))
  end)
end

--- Save the current visual selection directly into a named scratch file.
local function save_visual_scratch()
  local mode = vim.fn.mode()
  local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
  if #lines == 0 or vim.trim(table.concat(lines, "")) == "" then
    return
  end

  local ft = buf_ft()
  prompt_name(function(name)
    Snacks.scratch.migrate()
    local entry = Snacks.scratch.get(named_scratch_opts(name, ft))
    vim.fn.writefile(lines, entry.file)

    local buf = vim.fn.bufnr(entry.file)
    if buf ~= -1 and vim.api.nvim_buf_is_loaded(buf) then
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      vim.api.nvim_buf_call(buf, function()
        vim.cmd("silent! write")
      end)
    end

    vim.notify(("Saved scratch '%s' (%s)"):format(name, ft), vim.log.levels.INFO, { title = "Scratch" })
  end)
end

--- Read lines from a scratch item (preferring an open buffer if loaded) and paste below cursor.
---@param picker snacks.Picker
---@param item? snacks.picker.Item
local function paste_scratch(picker, item)
  picker:close()
  if not item or not item.file then
    return
  end

  local lines
  local buf = vim.fn.bufnr(item.file)
  if buf ~= -1 and vim.api.nvim_buf_is_loaded(buf) then
    lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  elseif vim.uv.fs_stat(item.file) then
    lines = vim.fn.readfile(item.file)
  end
  if not lines or #lines == 0 then
    return
  end

  vim.schedule(function()
    if not vim.bo.modifiable then
      vim.notify("Buffer is not modifiable.", vim.log.levels.WARN, { title = "Scratch" })
      return
    end
    vim.api.nvim_put(lines, "l", true, true)
  end)
end

return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          scratch = {
            confirm = "scratch_paste",
            actions = {
              scratch_paste = paste_scratch,
              scratch_new_named = function(picker)
                local target_ft = "markdown"
                if picker.main and vim.api.nvim_win_is_valid(picker.main) then
                  target_ft = buf_ft(vim.api.nvim_win_get_buf(picker.main))
                end
                picker:close()
                vim.schedule(function()
                  open_named_scratch(target_ft)
                end)
              end,
            },
            win = {
              input = {
                keys = {
                  ["<c-o>"] = { "scratch_open", mode = { "n", "i" }, desc = "Open Scratch" },
                  ["<c-n>"] = { "scratch_new_named", mode = { "n", "i" }, desc = "New Named Scratch" },
                },
              },
            },
          },
        },
      },
    },
    keys = {
      {
        "<leader>>",
        function()
          open_named_scratch()
        end,
        desc = "New/Open Named Scratch",
        mode = "n",
      },
      { "<leader>.", save_visual_scratch, desc = "Save Selection to Scratch", mode = "x" },
      { "<leader>>", save_visual_scratch, desc = "Save Selection to Scratch", mode = "x" },
    },
  },
}
