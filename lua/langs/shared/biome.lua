-- SPDX-FileCopyrightText: 2026 SOV710
--
-- SPDX-License-Identifier: GPL-3.0-or-later

local trust = require 'core.trust'
local M = {}

function M.config_dir(buf)
  return vim.fs.root(buf, { { 'biome.json', 'biome.jsonc', '.biome.json', '.biome.jsonc' } })
end

-- Keep the CLI and LSP on the same version. Never search parent workspaces
-- for executables, even if they provide a shared Biome configuration.
local function local_bin(root)
  if root then
    local bin = root .. '/node_modules/.bin/biome'
    if vim.fn.executable(bin) == 1 then
      return bin
    end
  end
end

local function executable(root)
  return trust.status(root) and local_bin(root) or vim.fn.stdpath 'data' .. '/mason/bin/biome'
end

function M.formatter(buf)
  return {
    command = executable(trust.root(buf)),
    cwd = function()
      return M.config_dir(buf)
    end,
  }
end

-- The language aggregator adds filetypes to each returned config.
function M.lsp()
  return {
    root_dir = function(buf, on_dir)
      local dir = M.config_dir(buf)
      if vim.bo[buf].filetype == 'svelte' and not dir then
        return
      end
      local root = trust.root(buf)
      if local_bin(root) then
        trust.check(root)
      end
      on_dir(root or dir)
    end,
    cmd = function(dispatchers, config)
      return vim.lsp.rpc.start({ executable(config.root_dir), 'lsp-proxy' }, dispatchers, { cwd = config.root_dir })
    end,
    -- The keymap module checks code action support at LspAttach.
    capabilities = { textDocument = { codeAction = { dynamicRegistration = false } } },
    reuse_client = require('langs.shared.typescript').reuse,
  }
end

return M
