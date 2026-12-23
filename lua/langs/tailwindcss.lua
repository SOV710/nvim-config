-- SPDX-FileCopyrightText: 2026 SOV710
--
-- SPDX-License-Identifier: GPL-3.0-or-later

local trust = require 'core.trust'
local ts = require 'langs.shared.typescript'

local function uses_tailwind(root)
  -- v4 discovers CSS entrypoints itself. Avoid scanning source files on every FileType.
  local pkg = ts.manifest(root .. '/package.json')
  for _, key in ipairs { 'dependencies', 'devDependencies', 'peerDependencies', 'optionalDependencies' } do
    local deps = pkg[key]
    if type(deps) == 'table' and (deps.tailwindcss or deps['@tailwindcss/vite'] or deps['@tailwindcss/postcss'] or deps['@tailwindcss/cli']) then
      return true
    end
  end

  for _, ext in ipairs { 'js', 'cjs', 'mjs', 'ts', 'cts', 'mts' } do
    if vim.uv.fs_stat(root .. '/tailwind.config.' .. ext) then
      return true
    end
  end
  return false
end

return {
  filetypes = { 'css', 'html', 'svelte', 'vue', 'astro', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
  mason = { 'tailwindcss-language-server' },
  lsp = {
    tailwindcss = {
      cmd = function(dispatchers, config)
        -- Neovim schedules startup after root_dir returns. Trust may have changed.
        if trust.status(config.root_dir) then
          return vim.lsp.rpc.start({ ts.mason .. '/bin/tailwindcss-language-server', '--stdio' }, dispatchers, { cwd = config.root_dir })
        end
      end,
      root_dir = function(buf, on_dir)
        local root = trust.root(buf)
        if root and uses_tailwind(root) and trust.check(root) then
          on_dir(root)
        end
      end,
      reuse_client = ts.reuse,
      workspace_required = true,
      capabilities = { workspace = { didChangeWatchedFiles = { dynamicRegistration = true } } },
      settings = {
        tailwindCSS = {
          validate = true,
          classFunctions = { 'cn', 'clsx' },
        },
      },
    },
  },
}
