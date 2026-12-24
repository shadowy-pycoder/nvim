local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd
local yank_group = augroup('HighlightYank', {})

-- Prevent LSP from overwriting treesitter color settings
-- https://github.com/NvChad/NvChad/issues/1907
-- vim.hl.priorities.semantic_tokens = 0 -- Or any number lower than 100, treesitter's priority level
vim.lsp.semantic_tokens.enable(false)

vim.filetype.add({
  pattern = {
    ['.*%.yaml%.dist'] = 'yaml',
    ['.*Dockerfile.*'] = 'dockerfile',
  },
  extension = {
    h = 'c',
  },
})

autocmd('TextYankPost', {
  group = yank_group,
  desc = 'Highlight selection on yank',
  callback = function()
    vim.hl.hl_op({
      higroup = 'IncSearch',
      timeout = 50,
    })
  end,
})

-- Enter insert mode when switching to terminal
autocmd('TermOpen', {
  command = 'setlocal listchars= nonumber norelativenumber nocursorline',
})

autocmd('TermOpen', {
  pattern = 'term://*',
  command = 'startinsert',
})

-- Close terminal buffer on process exit
autocmd('BufLeave', {
  pattern = 'term://*',
  command = 'stopinsert',
})

-- Formatting/organizing imports for Go
-- see https://github.com/golang/tools/blob/master/gopls/doc/vim.md#imports-and-formatting
autocmd('BufWritePre', {
  pattern = '*.go',
  callback = function()
    local params = vim.lsp.util.make_range_params(0, 'utf-16')
    params.context = { only = { 'source.organizeImports' } }
    -- buf_request_sync defaults to a 1000ms timeout. Depending on your
    -- machine and codebase, you may want longer. Add an additional
    -- argument after params if you find that you have to write the file
    -- twice for changes to be saved.
    -- E.g., vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 3000)
    local result = vim.lsp.buf_request_sync(0, 'textDocument/codeAction', params)
    for cid, res in pairs(result or {}) do
      for _, r in pairs(res.result or {}) do
        if r.edit then
          local enc = (vim.lsp.get_client_by_id(cid) or {}).offset_encoding or 'utf-16'
          vim.lsp.util.apply_workspace_edit(r.edit, enc)
        end
      end
    end
    vim.lsp.buf.format({ async = false })
  end,
})

-- https://www.reddit.com/r/neovim/comments/z85s1l/disable_lsp_for_very_large_files/
local aug = vim.api.nvim_create_augroup('buf_large', { clear = true })
local max_filesize = 3000 * 1024 -- 3000 KB

autocmd({ 'BufReadPre', 'BufEnter' }, {
  callback = function()
    local ok, stats = pcall(vim.loop.fs_stat, vim.api.nvim_buf_get_name(vim.api.nvim_get_current_buf()))
    if ok and stats and (stats.size > max_filesize) then
      vim.b.large_buf = true
      vim.bo.syntax = 'OFF'
    else
      vim.b.large_buf = false
    end
  end,
  group = aug,
  pattern = '*',
})

-- https://github.com/nvim-telescope/telescope.nvim/issues/3436#issuecomment-2756267300
autocmd('User', {
  pattern = 'TelescopeFindPre',
  callback = function()
    vim.opt_local.winborder = 'none'
    autocmd('WinLeave', {
      once = true,
      callback = function()
        vim.opt_local.winborder = 'rounded'
      end,
    })
  end,
})

-- activate virtual environment in new terminals
autocmd('TermOpen', {
  pattern = '*',
  callback = function()
    if vim.g._no_venv_next_term then
      vim.g._no_venv_next_term = false
      return
    end
    local root_dir = vim.fn.getcwd()
    if not root_dir or root_dir == '' then
      return
    end

    local venv_path
    if vim.fn.isdirectory(root_dir .. '/.venv') == 1 then
      venv_path = root_dir .. '/.venv'
    elseif vim.fn.isdirectory(root_dir .. '/venv') == 1 then
      venv_path = root_dir .. '/venv'
    else
      return
    end

    local activate = venv_path .. '/bin/activate'
    if vim.fn.filereadable(activate) == 1 then
      vim.fn.chansend(vim.b.terminal_job_id, 'source ' .. activate .. '\n')
    end
  end,
})

-- autocmd({ 'BufWinEnter', 'WinEnter' }, {
--   callback = function()
--     if vim.bo.filetype ~= 'compilation' then
--       return
--     end
--     vim.wo.cursorline = true
--     vim.wo.winhl = 'CursorLine:CompilationCursorLine'
--   end,
-- })

-- make cursorline more visible in compilation buffer
autocmd('User', {
  pattern = 'CompilationFinished',
  callback = function(ev)
    for _, win in ipairs(vim.fn.win_findbuf(ev.data.bufnr)) do
      vim.wo[win].cursorline = true
      vim.wo[win].winhl = 'CursorLine:CompilationCursorLine'
    end
  end,
})

autocmd('VimEnter', {
  callback = function()
    vim.cmd('highlight CompileModeMessage gui=NONE')
    vim.cmd('highlight CompilationCursorLine guibg=#353535')
  end,
})

-- disable multicursor in certain buffers
autocmd({ 'BufEnter', 'BufWinEnter' }, {
  callback = function()
    vim.b.mc_allowed = vim.bo.modifiable and not vim.bo.readonly and vim.bo.buftype == ''
  end,
})

vim.opt.messagesopt:append({ 'timeout:4000', 'maxheight:50' })
require('vim._core.ui2').enable({
  enable = true, -- Whether to enable or disable the UI.
  msg = { -- Options related to the message module.
    ---@type 'cmd'|'msg' Default message target, either in the
    ---cmdline or in a separate ephemeral message window.
    ---@type string|table<string, 'cmd'|'msg'|'pager'> Default message target
    ---or table mapping |ui-messages| kinds and triggers to a target.
    targets = 'cmd',
    dialog = { -- Options related to dialog window.
      height = 0.5, -- Maximum height.
    },
    pager = { -- Options related to message window.
      height = 1, -- Maximum height.
    },
  },
})

--vim.lsp.codelens.enable(true)
--https://github.com/stevearc/conform.nvim/blob/master/doc/recipes.md#command-to-toggle-format-on-save
vim.api.nvim_create_user_command('FormatDisable', function(args)
  if args.bang then
    -- FormatDisable! will disable formatting just for this buffer
    vim.b.disable_autoformat = true
  else
    vim.g.disable_autoformat = true
  end
end, {
  desc = 'Disable autoformat-on-save',
  bang = true,
})

vim.api.nvim_create_user_command('FormatEnable', function()
  vim.b.disable_autoformat = false
  vim.g.disable_autoformat = false
end, {
  desc = 'Re-enable autoformat-on-save',
})

vim.schedule(function()
  vim.cmd('packadd nvim.undotree')
end)

-- autocmd('ColorScheme', {
--   callback = function()
--     vim.api.nvim_set_hl(0, 'SnippetTabstop', {})
--   end,
-- })
local function close_other_buffers(force)
  local cur = vim.api.nvim_get_current_buf()
  local kept = {}
  local closed = 0
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if
      buf ~= cur
      and vim.api.nvim_buf_is_loaded(buf)
      and vim.bo[buf].buflisted
      and vim.bo[buf].buftype ~= 'terminal'
    then
      if vim.bo[buf].modified and not force then
        table.insert(kept, vim.fn.bufname(buf))
      else
        pcall(vim.api.nvim_buf_delete, buf, { force = force })
        closed = closed + 1
      end
    end
  end
  if closed > 0 then
    if closed == 1 then
      vim.notify('Closed ' .. closed .. ' buffer', vim.log.levels.INFO)
    else
      vim.notify('Closed ' .. closed .. ' buffers', vim.log.levels.INFO)
    end
  end
  if #kept > 0 then
    vim.notify('Unsaved buffers: ' .. table.concat(kept, ', '), vim.log.levels.WARN)
  end
end

vim.api.nvim_create_user_command('BufOnly', function(opts)
  close_other_buffers(opts.bang)
end, { bang = true, desc = 'Close all buffers except current' })

vim.keymap.set('n', '<leader>bo', close_other_buffers, { desc = 'Close other buffers' })

vim.api.nvim_create_user_command('W', 'write<bang> <args>', { bang = true, nargs = '?', complete = 'file' })

-- autocmd('LspAttach', {
--   callback = function(ev)
--     vim.lsp.document_color.enable(false, { bufnr = ev.buf })
--   end,
-- })
vim.api.nvim_create_user_command('Asciify', function(o)
  local subs = {
    { '[‐‑‒–—―−•·]', '-' },
    { '→', '->' },
    { '←', '<-' },
    { '↔', '<->' },
    { '⇒', '=>' },
    { '[“”«»„″]', '"' },
    { '[‘’′]', "'" },
    { '…', '...' },
    { '×', 'x' },
    { '÷', '/' },
    { '≤', '<=' },
    { '≥', '>=' },
    { '≠', '!=' },
    { '≈', '\\~=' },
    { '[\\u00a0\\u202f]', ' ' },
    { '[\\u200b-\\u200d\\ufeff]', '' },
  }
  local view = vim.fn.winsaveview()
  for _, s in ipairs(subs) do
    vim.cmd(('keeppatterns %d,%ds#%s#%s#ge'):format(o.line1, o.line2, s[1], s[2]))
  end
  vim.fn.winrestview(view)
end, { range = '%' })
