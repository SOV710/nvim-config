-- SPDX-FileCopyrightText: 2026 SOV710
--
-- SPDX-License-Identifier: GPL-3.0-or-later

local ts = require 'langs.shared.typescript'
local biome = require 'langs.shared.biome'
local trust = require 'core.trust'

return {
  filetypes = { 'svelte' },
  treesitter = {
    languages = {
      svelte = {
        highlight_check = {
          source = '<script lang="ts">import { tick } from "svelte"; let n = $state(0);</script><button>{n + 1}</button><style>button { color: red; }</style>',
          captures = {
            import = 'typescript@keyword',
            button = 'svelte@tag',
            ['$state'] = 'typescript@function.builtin',
            ['+'] = 'typescript@operator',
            color = 'css@property',
          },
        },
        parser = {
          source = {
            type = 'git',
            url = 'https://github.com/tree-sitter-grammars/tree-sitter-svelte',
            revision = 'ae5199db47757f785e43a14b332118a5474de1a2',
          },
          build = { files = { 'src/parser.c', 'src/scanner.c' } },
        },
        queries = { sources = { { type = 'parser_source', lang = 'svelte' } } },
      },
    },
  },

  lsp = {
    biome = biome.lsp(),
    svelte = {
      cmd = { ts.mason .. '/bin/svelteserver', '--stdio' },
      root_dir = ts.root_for 'svelte',
      reuse_client = ts.reuse,
      init_options = { isTrusted = false },
      before_init = function(params, config)
        local trusted = trust.check(config.root_dir)
        params.initializationOptions.isTrusted = trusted
        params.initializationOptions.tsGoContentMapperOptions = {
          enable = trusted and vim.lsp.is_enabled 'tsc' and vim.fn.executable(ts.compiler(config.root_dir)) == 1,
        }
      end,
      on_init = function(client, result)
        client.svelte_mapper = vim.tbl_get(result, 'customServerStatus', 'experimental', 'contentMapperModeEnabled') == true
      end,
      on_attach = ts.attach_mapper,
    },
  },

  formatter = function(buf)
    if biome.config_dir(buf) then
      return { 'biome', name = 'biome' }
    end
    return { name = 'svelte', lsp_format = 'prefer' }
  end,
  mason = { 'svelte-language-server', 'biome' },
  options = { tabstop = 2, shiftwidth = 2, expandtab = true },
}
