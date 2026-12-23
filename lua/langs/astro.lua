-- SPDX-FileCopyrightText: 2026 SOV710
--
-- SPDX-License-Identifier: GPL-3.0-or-later

local ts = require 'langs.shared.typescript'

return {
  filetypes = { 'astro' },
  treesitter = {
    languages = {
      astro = {
        parser = {
          source = {
            type = 'git',
            url = 'https://github.com/virchau13/tree-sitter-astro',
          },
          build = {
            files = { 'src/parser.c', 'src/scanner.c' },
          },
        },
        queries = {
          sources = {
            { type = 'parser_source', lang = 'astro' },
          },
        },
      },
    },
  },

  lsp = {
    astro = {
      cmd = { ts.mason .. '/bin/astro-ls', '--stdio' },
      root_dir = ts.root_for 'astro',
      reuse_client = ts.reuse,
      init_options = { typescript = { tsdk = ts.mason .. '/packages/astro-language-server/node_modules/typescript/lib' } },
    },

    vtsls = {
      cmd = { ts.mason .. '/bin/vtsls', '--stdio' },
      root_dir = ts.root_for 'vtsls',
      reuse_client = ts.reuse,
      filetypes = {
        'typescript',
        'javascript',
        'javascriptreact',
        'typescriptreact',
      },
      settings = {
        vtsls = {
          tsserver = {
            globalPlugins = {
              {
                name = '@astrojs/ts-plugin',
                location = ts.mason .. '/packages/astro-language-server/node_modules/@astrojs/language-server',
                languages = { 'astro' },
              },
            },
          },
        },
      },
    },

    biome = {
      cmd = { 'biome', 'lsp-proxy' },
      root_markers = { 'biome.json', 'biome.jsonc' },
      settings = {
        biome = {
          html = {
            experimentalFullSupportEnabled = true,
          },
        },
      },
    },
  },

  formatter = 'biome',

  mason = { 'astro-language-server', 'vtsls', 'biome' },

  options = {
    tabstop = 2,
    shiftwidth = 2,
    expandtab = true,
  },
}
