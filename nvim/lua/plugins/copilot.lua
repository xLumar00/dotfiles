-- ====================================================================================================
-- copilot.lua
-- GitHub Copilot & CopilotChat settings.
-- ====================================================================================================

local EDITOR_VERSION = "Neovim/" .. vim.version().major .. "." .. vim.version().minor .. "." .. vim.version().patch
local auth_cache_path = vim.fs.normalize(vim.fn.stdpath("data") .. "/copilot_chat/auth_cache.json")
local default_base_url = "https://api.individual.githubcopilot.com"

local fallback_models = {
  {
    id = "auto",
    name = "Auto (Copilot)",
    description = "Auto selects the best model for your request.",
    base_url = default_base_url,
  },
  {
    id = "mai-code-1.1-flash",
    name = "mai-code-1.1-flash",
    tokenizer = "o200k_base",
    max_input_tokens = 128000,
    max_output_tokens = 4096,
    streaming = true,
    tools = true,
    picker = false,
    base_url = default_base_url,
  },
  {
    id = "gpt-4o",
    name = "GPT-4o",
    tokenizer = "o200k_base",
    max_input_tokens = 64000,
    max_output_tokens = 4096,
    streaming = true,
    tools = true,
    picker = false,
    base_url = default_base_url,
  },
  {
    id = "gpt-4.1",
    name = "GPT-4.1",
    tokenizer = "o200k_base",
    max_input_tokens = 128000,
    max_output_tokens = 16384,
    streaming = true,
    tools = true,
    picker = false,
    base_url = default_base_url,
  },
}

local cached_models = fallback_models
local memory_headers_cache = nil
local memory_expires_at = nil

--- Synchronously reads stored GitHub Copilot OAuth token from disk.
local function get_stored_oauth_token()
  local paths = {
    vim.fs.normalize(vim.fn.stdpath("data") .. "/copilot_chat/tokens.json"),
    vim.fs.normalize("~/.config/github-copilot/hosts.json"),
    vim.fs.normalize("~/.config/github-copilot/apps.json"),
  }
  for _, path in ipairs(paths) do
    local f = io.open(path, "r")
    if f then
      local content = f:read("*a")
      f:close()
      if content and content ~= "" then
        local ok, data = pcall(vim.json.decode, content)
        if ok and type(data) == "table" then
          if data.github_copilot then
            return data.github_copilot
          end
          for k, v in pairs(data) do
            if string.find(k, "github.com") and v and v.oauth_token then
              return v.oauth_token
            end
          end
        end
      end
    end
  end
  return nil
end

--- Resilient headers provider: avoids coroutine yield crashes and caches bearer tokens for 24h.
local function resilient_get_headers()
  local now = os.time()
  if memory_headers_cache and memory_expires_at and memory_expires_at > (now + 60) then
    return memory_headers_cache, memory_expires_at
  end

  local f = io.open(auth_cache_path, "r")
  if f then
    local content = f:read("*a")
    f:close()
    if content and content ~= "" then
      local ok, cached = pcall(vim.json.decode, content)
      if ok and cached and cached.headers and cached.expires_at and cached.expires_at > (now + 60) then
        memory_headers_cache = cached.headers
        memory_expires_at = cached.expires_at
        return memory_headers_cache, memory_expires_at
      end
    end
  end

  local oauth_token = get_stored_oauth_token()
  if not oauth_token then
    error("GitHub Copilot OAuth token not found in tokens.json")
  end

  local co, is_main = coroutine.running()
  local res, err
  if is_main or not co then
    local plenary_curl = require("plenary.curl")
    local r = plenary_curl.get("https://api.github.com/copilot_internal/v2/token", {
      headers = { ["Authorization"] = "Token " .. oauth_token },
      sync = true,
    })
    if r and r.status == 200 and r.body then
      local ok, body = pcall(vim.json.decode, r.body)
      if ok and body then
        res = { body = body, status = r.status }
      end
    else
      err = r and r.body or "Failed to fetch Copilot token synchronously"
    end
  else
    local curl = require("CopilotChat.utils.curl")
    res, err = curl.get("https://api.github.com/copilot_internal/v2/token", {
      json_response = true,
      headers = { ["Authorization"] = "Token " .. oauth_token },
    })
  end

  if err or not res or not res.body or not res.body.token then
    if memory_headers_cache then
      return memory_headers_cache, memory_expires_at
    end
    error("Failed to get copilot token: " .. tostring(err))
  end

  local base_url = default_base_url
  if res.body.endpoints and res.body.endpoints.api then
    base_url = res.body.endpoints.api:gsub("/$", "")
  end

  local headers = {
    ["Authorization"] = "Bearer " .. res.body.token,
    ["Editor-Version"] = EDITOR_VERSION,
    ["Editor-Plugin-Version"] = "CopilotChat.nvim/*",
    ["Copilot-Integration-Id"] = "vscode-chat",
    ["x-github-api-version"] = "2025-10-01",
    ["x-copilot-base-url"] = base_url,
  }
  local expires_at = res.body.expires_at or (now + 86400)

  memory_headers_cache = headers
  memory_expires_at = expires_at

  pcall(function()
    vim.fn.mkdir(vim.fn.fnamemodify(auth_cache_path, ":p:h"), "p")
    local out_f = io.open(auth_cache_path, "w")
    if out_f then
      out_f:write(vim.json.encode({ headers = headers, expires_at = expires_at }))
      out_f:close()
    end
  end)

  return headers, expires_at
end

--- Resilient models provider: avoids empty-cache poisoning, skips slow sequential /policy loops,
--- and guarantees that 'auto' is ALWAYS available.
local function resilient_get_models(headers)
  local co, is_main = coroutine.running()
  if is_main or not co then
    return cached_models
  end

  local curl = require("CopilotChat.utils.curl")
  local b_url = (headers and headers["x-copilot-base-url"]) or default_base_url
  local req_headers = vim.tbl_extend("force", headers or {}, { ["x-copilot-base-url"] = nil })

  local ok, res, err = pcall(curl.get, b_url .. "/models", {
    json_response = true,
    headers = req_headers,
  })

  if not ok or err or not res or not res.body or not res.body.data then
    return cached_models
  end

  local chat_models = vim.tbl_filter(function(m)
    return m.capabilities and m.capabilities.type == "chat"
  end, res.body.data)

  local models = vim
    .iter(chat_models)
    :map(function(m)
      local supported_endpoints = m.supported_endpoints or {}
      local use_responses = vim.tbl_contains(supported_endpoints, "/responses")
      return {
        id = m.id,
        name = m.name,
        tokenizer = m.capabilities.tokenizer or "o200k_base",
        max_input_tokens = m.capabilities.limits and m.capabilities.limits.max_prompt_tokens or 64000,
        max_output_tokens = m.capabilities.limits and m.capabilities.limits.max_output_tokens or 4096,
        streaming = m.capabilities.supports and m.capabilities.supports.streaming or false,
        tools = m.capabilities.supports and m.capabilities.supports.tool_calls or false,
        policy = not m["policy"] or m["policy"]["state"] == "enabled",
        version = m.version or "1",
        multiplier = m.billing and m.billing.multiplier or nil,
        use_responses = use_responses,
        picker = not not m.model_picker_enabled,
        base_url = b_url,
      }
    end)
    :totable()

  table.insert(models, {
    id = "auto",
    name = "Auto (Copilot)",
    description = "Auto selects the best model for your request.",
    base_url = b_url,
  })

  cached_models = models
  return models
end

return {
  {
    "zbirenbaum/copilot.lua",
    opts = {
      suggestion = {
        enabled = true,
        auto_trigger = true,
        keymap = {
          accept = "<M-l>",
          accept_word = "<M-w>",
          accept_line = "<C-l>",
          next = "<M-]>",
          prev = "<M-[>",
          dismiss = "<C-]>",
        },
      },
    },
  },
  {
    "saghen/blink.cmp",
    opts = {
      keymap = {
        -- Keep <Tab> for indentation and snippet navigation instead of accepting Copilot.
        ["<Tab>"] = { "snippet_forward", "fallback" },
      },
    },
  },
  {
    "CopilotC-Nvim/CopilotChat.nvim",
    opts = {
      model = "auto",
      diff = "block",
      providers = {
        copilot = {
          get_headers = resilient_get_headers,
          get_models = resilient_get_models,
        },
      },
      system_prompt = [[
You are a helpful and precise programming assistant.
CRITICAL FORMATTING INSTRUCTIONS:
- NEVER output raw tool syntax like `<<< to=functions...`.
- NEVER output raw JSON objects to describe file edits.
- ALWAYS output code changes inside standard markdown code blocks (```<filetype> ... ```) or unified diffs so that Neovim can parse and apply them to the buffer.
]],
      prompts = {
        Edit = {
          prompt = "Uprav vybraný kód podľa nasledujúcich inštrukcií. Zmeny vráť VÝHRADNE ako kódový blok (code block s ```), nie JSON:\n",
        },
      },
    },
  },
}
