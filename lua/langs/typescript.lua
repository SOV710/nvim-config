-- SPDX-FileCopyrightText: 2026 SOV710
--
-- SPDX-License-Identifier: GPL-3.0-or-later

local ts = require 'langs.shared.typescript'
local trust = require 'core.trust'

ts.setup()

return {
  filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
  treesitter = {
    languages = {
      javascript = {
        highlight_check = {
          source = 'const node = <div title="test" />; console.log(node);',
          captures = { const = 'javascript@keyword', div = 'javascript@tag', title = 'javascript@tag.attribute' },
        },
        filetypes = { 'javascript', 'javascriptreact', 'ecma', 'jsx' },
        parser = {
          source = {
            type = 'git',
            url = 'https://github.com/tree-sitter/tree-sitter-javascript',
          },
          build = {
            files = { 'src/parser.c', 'src/scanner.c' },
          },
        },
        queries = {
          sources = {
            { type = 'parser_source', lang = 'javascript' },
          },
        },
      },
      typescript = {
        highlight_check = {
          source = 'import { mount } from "svelte"; type Name = string; mount(App, { target: document.body });',
          captures = { import = 'typescript@keyword', from = 'typescript@keyword', ['"svelte"'] = 'typescript@string', string = 'typescript@type.builtin' },
        },
        filetypes = { 'typescript', 'ts' },
        parser = {
          source = {
            type = 'git',
            url = 'https://github.com/tree-sitter/tree-sitter-typescript',
            location = 'typescript',
          },
          build = {
            files = { 'src/parser.c', 'src/scanner.c' },
          },
        },
        queries = {
          sources = {
            {
              type = 'git',
              url = 'https://github.com/tree-sitter/tree-sitter-typescript',
              path = 'queries',
              lang = 'typescript',
            },
          },
        },
      },
      tsx = {
        highlight_check = {
          source = 'import React from "react"; type Name = string; const node = <div />;',
          captures = { import = 'tsx@keyword', string = 'tsx@type.builtin', div = 'tsx@tag' },
        },
        filetypes = { 'typescriptreact', 'typescript.tsx' },
        parser = {
          source = {
            type = 'git',
            url = 'https://github.com/tree-sitter/tree-sitter-typescript',
            location = 'tsx',
          },
          build = {
            files = { 'src/parser.c', 'src/scanner.c' },
          },
        },
        queries = {
          sources = {
            {
              type = 'git',
              url = 'https://github.com/tree-sitter/tree-sitter-typescript',
              path = 'queries',
              lang = 'tsx',
            },
          },
        },
      },
      jsdoc = {
        parser = {
          source = {
            type = 'git',
            url = 'https://github.com/tree-sitter/tree-sitter-jsdoc',
          },
          build = {
            files = { 'src/parser.c', 'src/scanner.c' },
          },
        },
        queries = {
          sources = {
            { type = 'parser_source', lang = 'jsdoc' },
          },
        },
      },
    },
  },

  lsp = {
    tsc = {
      cmd = ts.tsc_cmd,
      -- Svelte attaches only after the framework server confirms mapper mode.
      filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'svelte' },
      root_dir = ts.root_for 'tsc',
      reuse_client = ts.reuse,
      capabilities = { textDocument = { completion = { dynamicRegistration = true } }, workspace = { didChangeConfiguration = { dynamicRegistration = true } } },
      init_options = { runExternalCode = false },
      before_init = function(params, config)
        params.initializationOptions.runExternalCode = trust.check(config.root_dir)
      end,
      settings = {
        ['js/ts'] = {
          inlayHints = {
            parameterNames = { enabled = 'all' },
            parameterTypes = { enabled = true },
            variableTypes = { enabled = true },
            propertyDeclarationTypes = { enabled = true },
            functionLikeReturnTypes = { enabled = true },
            enumMemberValues = { enabled = true },
          },
          suggest = {
            autoImports = true,
            includeCompletionsForImportStatements = true,
            classMemberSnippets = { enabled = true },
            objectLiteralMethodSnippets = { enabled = true },
          },
          preferences = {
            importModuleSpecifierPreference = 'shortest',
            quoteStyle = 'auto',
          },
        },
      },
    },

    -- biome: linting diagnostics + formatting
    biome = {
      cmd = { 'biome', 'lsp-proxy' },
      root_markers = { 'biome.json', 'biome.jsonc' },
    },
  },

  formatter = 'biome',

  dap = {
    adapter = {
      ['pwa-node'] = {
        type = 'server',
        host = 'localhost',
        port = '${port}',
        executable = {
          command = vim.fn.stdpath 'data' .. '/mason/bin/js-debug-adapter',
          args = { '${port}' },
        },
      },
    },
    configurations = {
      javascript = {
        {
          name = 'Launch file (Node)',
          type = 'pwa-node',
          request = 'launch',
          program = '${file}',
          cwd = '${workspaceFolder}',
        },
        {
          name = 'Attach (Node)',
          type = 'pwa-node',
          request = 'attach',
          processId = function()
            return require('dap.utils').pick_process()
          end,
          cwd = '${workspaceFolder}',
        },
      },
      typescript = {
        {
          name = 'Launch file (Node)',
          type = 'pwa-node',
          request = 'launch',
          program = '${file}',
          cwd = '${workspaceFolder}',
          runtimeExecutable = 'tsx',
        },
      },
    },
  },

  mason = { 'tsc', 'biome', 'js-debug-adapter' },

  options = {
    tabstop = 2,
    shiftwidth = 2,
    expandtab = true,
  },
}
