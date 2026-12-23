-- SPDX-FileCopyrightText: 2026 SOV710
--
-- SPDX-License-Identifier: GPL-3.0-or-later

return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPost', 'BufNewFile', 'BufWritePost' },
  config = function()
    local lint = require 'lint'
    local trust = require 'core.trust'

    lint.linters_by_ft = require('core.language').linters

    vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
      group = vim.api.nvim_create_augroup('nvim-lint', { clear = true }),
      callback = function()
        local names = lint.linters_by_ft[vim.bo.filetype]
        if vim.bo.buftype ~= '' or not names then
          return
        end

        local opts = { ignore_errors = true }
        if vim.list_contains(names, 'stylelint') then
          local root = trust.root(0)
          if trust.check(root) then
            -- Resolve node_modules/.bin relative to this project, not Neovim's cwd.
            opts.cwd = root
          else
            -- Even a global Stylelint can load project JS configs and plugins.
            opts.filter = function(linter)
              return linter.name ~= 'stylelint'
            end
          end
        end
        lint.try_lint(names, opts)
      end,
    })
  end,
}
