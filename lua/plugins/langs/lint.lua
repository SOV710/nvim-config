-- SPDX-FileCopyrightText: 2026 SOV710
--
-- SPDX-License-Identifier: GPL-3.0-or-later

return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPost', 'BufNewFile', 'BufWritePost' },
  config = function()
    local lint = require 'lint'

    lint.linters_by_ft = require('core.language').linters

    vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
      group = vim.api.nvim_create_augroup('nvim-lint', { clear = true }),
      callback = function()
        local names = lint.linters_by_ft[vim.bo.filetype]
        if vim.bo.buftype ~= '' or not names then
          return
        end

        lint.try_lint(names, { ignore_errors = true })
      end,
    })
  end,
}
