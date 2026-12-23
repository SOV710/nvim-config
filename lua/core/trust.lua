-- SPDX-FileCopyrightText: 2026 SOV710
--
-- SPDX-License-Identifier: GPL-3.0-or-later

local api = vim.api
local M = {}
local decisions = {}

-- Resolve the nearest workspace first. Never search ancestors for a grant.
function M.root(buf)
  local path = api.nvim_buf_get_name(buf)
  if vim.bo[buf].buftype ~= '' or path == '' or path:match '^%a[%w+.-]*://' then
    return
  end
  local parent = vim.fs.dirname(vim.uv.fs_realpath(path) or path)
  local dir = vim.fs.root(vim.uv.fs_realpath(parent) or parent, { { 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' } })
  return dir and vim.uv.fs_realpath(dir) or nil
end

-- vim.secure writes the database directly, even on a fresh profile.
local function secure_call(fn, arg)
  local ok, result, msg = pcall(function()
    vim.fn.mkdir(vim.fn.stdpath 'state', 'p', 448) -- 0700
    return fn(arg)
  end)
  if not ok or result == false then
    vim.notify(tostring(msg or result), vim.log.levels.ERROR)
    return false
  end
  return result, msg
end

function M.status(root)
  return decisions[root]
end

-- The native prompt returns nil for Ignore, View and Deny. Remember the
-- effective decision for this session only. Only vim.secure persists it.
function M.check(root)
  local dir = root and vim.uv.fs_realpath(root)
  if not dir or vim.fn.isdirectory(dir) ~= 1 then
    return false
  end
  if decisions[dir] == nil then
    decisions[dir] = false
    if #api.nvim_list_uis() > 0 then
      decisions[dir] = secure_call(vim.secure.read, dir) == true
    end
  end
  return decisions[dir]
end

function M.set(root, action)
  local ok, dir = secure_call(vim.secure.trust, { action = action, path = root })
  if not ok then
    return
  end
  -- Removing a grant should not immediately prompt again on restart.
  decisions[dir] = action == 'allow'
  api.nvim_exec_autocmds('User', { pattern = 'ProjectTrustChanged', modeline = false, data = { root = dir, trusted = decisions[dir] } })
  vim.notify(('Project trust: %s (%s)'):format(action, dir))
end

function M.setup()
  for name, action in pairs { ProjectTrust = 'allow', ProjectDeny = 'deny', ProjectUntrust = 'remove', ProjectTrustStatus = 'status' } do
    api.nvim_create_user_command(name, function()
      local root = M.root(0)
      if not root then
        return vim.notify('No project root for this buffer', vim.log.levels.WARN)
      end
      if action == 'status' then
        local state = decisions[root]
        local label = state == nil and 'not checked' or (state and 'trusted' or 'restricted')
        return vim.notify(('Project trust this session: %s (%s)'):format(label, root))
      end
      M.set(root, action)
    end, { desc = 'Project trust: ' .. action })
  end
end

return M
