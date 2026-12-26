-- SPDX-FileCopyrightText: 2026 SOV710
--
-- SPDX-License-Identifier: GPL-3.0-or-later

local trust = require 'core.trust'
local M = { mason = vim.fn.stdpath 'data' .. '/mason' }

function M.manifest(path)
  local file = io.open(path, 'r')
  if not file then
    return {}
  end
  local contents = file:read '*a'
  file:close()
  local ok, result = pcall(vim.json.decode, contents)
  return ok and type(result) == 'table' and result or {}
end

-- Only the legacy framework plugins require a tsserver host.
local function needs_vtsls(root)
  local pkg = M.manifest(root .. '/package.json')
  local legacy = false
  for _, key in ipairs { 'dependencies', 'devDependencies', 'peerDependencies' } do
    local deps = pkg[key]
    if type(deps) == 'table' then
      if deps['@sveltejs/ts-content-mapper'] then
        return false
      end
      legacy = legacy or deps.vue ~= nil or deps.astro ~= nil or deps.nuxt ~= nil
    end
  end
  return legacy or vim.uv.fs_stat(root .. '/astro.config.mjs') ~= nil or vim.uv.fs_stat(root .. '/vue.config.js') ~= nil
end

function M.root_for(server)
  return function(buf, on_dir)
    local root = trust.root(buf)
    local trusted = trust.check(root)
    local ft = vim.bo[buf].filetype
    if server == 'svelte' then
      on_dir(root)
    elseif server == 'vue_ls' or server == 'astro' then
      if trusted then
        on_dir(root)
      end
    elseif server == 'vtsls' then
      if trusted and (ft == 'vue' or needs_vtsls(root)) then
        on_dir(root)
      end
    elseif server == 'tsc' and ft ~= 'svelte' and not (trusted and needs_vtsls(root)) then
      on_dir(root)
    end
  end
end

-- Resolve an executable only after trust is established. Even --version
-- would run the workspace's script. Content mappers require TS 7.1+.
function M.compiler(root)
  if trust.check(root) then
    local pkg = M.manifest(root .. '/node_modules/typescript/package.json')
    local version = type(pkg.version) == 'string' and vim.version.parse(pkg.version)
    local bin = root .. '/node_modules/.bin/tsc'
    if version and vim.version.ge(version, '7.1.0') and vim.fn.executable(bin) == 1 then
      return bin
    end
  end
  return M.mason .. '/bin/tsc'
end

function M.tsc_cmd(dispatchers, config)
  return vim.lsp.rpc.start({ M.compiler(config.root_dir), '--lsp', '--stdio' }, dispatchers, { cwd = config.root_dir })
end

-- Svelte reports whether its own TS plugin has yielded to the mapper.
function M.attach_mapper(client, buf)
  if not client.svelte_mapper or not trust.check(client.root_dir) or not vim.lsp.is_enabled 'tsc' then
    return
  end
  local config = vim.deepcopy(vim.lsp.config.tsc)
  config.root_dir = client.root_dir
  vim.lsp.start(config, { bufnr = buf, reuse_client = config.reuse_client })
end

-- Keep a client scoped to one canonical project, even when another workspace
-- folder has been added manually.
function M.reuse(client, config)
  return client.name == config.name and not client:is_stopped() and client.root_dir == config.root_dir
end

local managed = { tsc = true, svelte = true, vtsls = true, vue_ls = true, astro = true, tailwindcss = true, biome = true }

function M.setup()
  vim.api.nvim_create_autocmd('User', {
    group = vim.api.nvim_create_augroup('sov710.typescript', { clear = true }),
    pattern = 'ProjectTrustChanged',
    callback = function(ev)
      local root = ev.data.root
      for _, client in ipairs(vim.lsp.get_clients { _uninitialized = true }) do
        if managed[client.name] and client.root_dir == root then
          client:stop(true)
        end
      end
      -- Re-evaluate routing for this workspace, including buffers that had
      -- no server in restricted mode. Do not replay unrelated FileType hooks.
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) and trust.root(buf) == root then
          vim.api.nvim_exec_autocmds('FileType', { group = 'nvim.lsp.enable', buf = buf, modeline = false })
        end
      end
    end,
  })
end

return M
