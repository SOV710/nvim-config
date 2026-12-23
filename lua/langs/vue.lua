-- SPDX-FileCopyrightText: 2026 SOV710
--
-- SPDX-License-Identifier: GPL-3.0-or-later

local ts = require 'langs.shared.typescript'

return {
  filetypes = { 'vue' },
  treesitter = {
    languages = {
      vue = {
        parser = {
          source = {
            type = 'git',
            url = 'https://github.com/tree-sitter-grammars/tree-sitter-vue',
            branch = 'main',
          },
          build = {
            files = { 'src/parser.c', 'src/scanner.c' },
          },
        },
        queries = {
          sources = {
            { type = 'parser_source', lang = 'vue' },
          },
        },
      },
    },
  },

  lsp = {
    vue_ls = {
      cmd = { ts.mason .. '/bin/vue-language-server', '--stdio' },
      root_dir = ts.root_for 'vue_ls',
      reuse_client = ts.reuse,
      on_init = function(client)
        -- Vue 3 hybrid mode delegates TypeScript requests to the same workspace.
        client.handlers['tsserver/request'] = function(_, request)
          local id, command, payload = unpack(request[1])
          local function forward(retries)
            if client:is_stopped() then
              return
            end
            for _, host in ipairs(vim.lsp.get_clients { name = 'vtsls' }) do
              if host.root_dir == client.root_dir then
                host:exec_cmd(
                  { command = 'typescript.tsserverRequest', arguments = { command, payload }, title = 'Vue TypeScript request' },
                  {},
                  function(_, response)
                    local body = vim.NIL
                    if type(response) == 'table' and response.body ~= nil then
                      body = response.body
                    end
                    client:notify('tsserver/response', { { id, body } })
                  end
                )
                return
              end
            end
            if retries > 0 then
              vim.defer_fn(function()
                forward(retries - 1)
              end, 100)
            else
              client:notify('tsserver/response', { { id, vim.NIL } })
            end
          end
          forward(30)
        end
      end,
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
        'vue',
      },
      settings = {
        vtsls = {
          tsserver = {
            globalPlugins = {
              {
                name = '@vue/typescript-plugin',
                location = ts.mason .. '/packages/vue-language-server/node_modules/@vue/language-server',
                languages = { 'vue' },
                configNamespace = 'typescript',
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

  mason = { 'vue-language-server', 'vtsls', 'biome' },

  options = {
    tabstop = 2,
    shiftwidth = 2,
    expandtab = true,
  },
}
