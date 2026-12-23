-- SPDX-FileCopyrightText: 2026 SOV710
--
-- SPDX-License-Identifier: GPL-3.0-or-later

return {
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  opts = function()
    local trust = require 'core.trust'
    local web = { javascript = true, javascriptreact = true, typescript = true, typescriptreact = true, vue = true, astro = true }
    return {
      notify_on_error = true,
      formatters_by_ft = require('core.language').formatters,
      formatters = {
        biome = function(buf)
          -- Conform normally searches node_modules before PATH, including on save.
          if web[vim.bo[buf].filetype] and not trust.status(trust.root(buf)) then
            return { command = vim.fn.stdpath 'data' .. '/mason/bin/biome' }
          end
        end,
      },
      format_on_save = {
        timeout_ms = 3000,
        lsp_format = 'fallback',
      },
    }
  end,
  keys = {
    {
      '<leader>cf',
      function()
        require('conform').format { async = true }
      end,
      mode = { 'n', 'v' },
      desc = 'Format buffer',
    },
  },
}
