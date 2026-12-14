vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Disable the spacebar key"s default behavior in Normal and Visual modes
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })

local opts = { noremap = true, silent = true }

-- https://www.reddit.com/r/neovim/comments/1708ppd/comment/k3jo5oi/
local function lazy(keys)
  return function()
    local count = vim.v.count > 0 and tostring(vim.v.count) or ''
    local full = count .. keys .. 'zz'

    full = vim.api.nvim_replace_termcodes(full, true, false, true)

    vim.o.lazyredraw = true
    vim.api.nvim_feedkeys(full, 'nx', false)
    vim.o.lazyredraw = false
  end
end

local function scroll_and_center(key)
  return function()
    local count = vim.v.count > 0 and tostring(vim.v.count) or ''
    local keys = count .. key .. 'zz'
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), 'nx', false)
  end
end

--Normal mode
-- Vertical scroll and center
if vim.g.lazy_keys then
  vim.keymap.set('n', '<C-d>', lazy('<C-d>'), opts)
  vim.keymap.set('n', '<C-u>', lazy('<C-u>'), opts)
else
  vim.keymap.set('n', '<C-d>', scroll_and_center('<C-d>'), opts)
  vim.keymap.set('n', '<C-u>', scroll_and_center('<C-u>'), opts)
  -- vim.keymap.set('n', '<C-d>', '<C-d>zz', opts)
  -- vim.keymap.set('n', '<C-u>', '<C-u>zz', opts)
end
--vim.keymap.set('n', 'G', 'Gzz', opts)
vim.keymap.set('n', 'Z', '<Nop>', opts)
vim.keymap.set('n', 'ZZ', '<Nop>', opts)
vim.keymap.set('n', 'ZQ', '<Nop>', opts)
vim.keymap.set('n', 'q', '<Nop>', opts)
vim.keymap.set('n', 'n', 'nzzzv', opts)
vim.keymap.set('n', 'J', 'mzJ`z', opts)
vim.keymap.set('n', 'N', 'Nzzzv', opts)

--macro
vim.keymap.set('n', '<leader>rm', 'q', opts)

--Switch windows
vim.keymap.set('n', '<C-h>', '<C-w>h', opts)
-- vim.keymap.set('n', '<BS>', '<C-w>h', opts)
vim.keymap.set('n', '<C-j>', '<C-w>j', opts)
vim.keymap.set('n', '<C-k>', '<C-w>k', opts)
vim.keymap.set('n', '<C-l>', '<C-w>l', opts)

-- Window management
vim.keymap.set('n', '<leader>sv', '<C-w>v', opts) -- split window vertically
vim.keymap.set('n', '<leader>sh', '<C-w>s', opts) -- split window horizontally
vim.keymap.set('n', '<leader>se', '<C-w>=', opts) -- make split windows equal width & height
vim.keymap.set('n', '<leader>sx', '<cmd>close<CR>', opts) -- close current split window

-- Buffers
vim.keymap.set('n', '<Tab>', function()
  local cur_ft = vim.bo.filetype
  if cur_ft == 'NvimTree' then
    vim.cmd('wincmd p')
  end
  vim.cmd('bnext')
end, { desc = 'Go to next buffer', noremap = true, silent = true })

vim.keymap.set('n', '<S-Tab>', function()
  local cur_ft = vim.bo.filetype
  if cur_ft == 'NvimTree' then
    vim.cmd('wincmd p')
  end
  vim.cmd('bprev')
end, { desc = 'Go to previous buffer', noremap = true, silent = true })
vim.keymap.set('n', '<leader>bd', '<cmd>bdelete!<CR>', opts) -- close buffer
-- vim.keymap.set('n', '<leader>b', '<cmd> enew <CR>', opts) -- new buffer

-- New tab
vim.keymap.set('n', '<leader>to', '<cmd>tabnew<CR>', opts)
-- Next tab
vim.keymap.set('n', '<leader>tn', '<cmd>tabnext<CR>', opts)
-- Previous tab
vim.keymap.set('n', '<leader>tp', '<cmd>tabprevious<CR>', opts)
-- Close tab
vim.keymap.set('n', '<leader>tc', '<cmd>tabclose<CR>', opts)

--Open terminal at the bottom in the current directory
vim.keymap.set('n', '<leader>ts', '<cmd>split<CR><cmd>resize 10<CR><cmd>term<CR>', opts)

--Run Python shell with one command
vim.keymap.set('n', '<leader>ti', function()
  vim.g._no_venv_next_term = true
  vim.cmd('split | resize 10 | term python3.14')
end, opts)

--Open existing terminal or new one
vim.keymap.set('n', '<leader>tt', function()
  local cur_ft = vim.bo.filetype
  if cur_ft == 'NvimTree' then
    vim.cmd('wincmd p')
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then
      local name = vim.api.nvim_buf_get_name(buf)
      if name:match('term') then
        vim.api.nvim_set_current_buf(buf)
        vim.cmd('startinsert')
        return
      end
    end
  end
  vim.cmd('term')
  vim.cmd('startinsert')
end, { desc = 'Jump to existing terminal or open new one', noremap = true, silent = true })

--Save current file
vim.keymap.set('n', '<leader>ww', '<cmd>w<CR>', opts)

-- Save file without auto-formatting
vim.keymap.set('n', '<leader>wd', '<cmd>noautocmd w <CR>', opts)

--Close current file
vim.keymap.set('n', '<leader>wc', '<cmd>q<CR>', opts)

-- delete single character without copying into register
vim.keymap.set('n', 'x', '"_x', opts)

-- clear highlighting and cursors
local mc_ns = vim.api.nvim_create_namespace('nvim.multicursor')

vim.keymap.set('n', '<A-m>', function()
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  vim.cmd.nohlsearch()
end, opts)

-- nvim tree toggle
vim.keymap.set('n', '<leader>E', '<cmd>NvimTreeToggle<CR>', opts)

-- substitute a word with last yanked
vim.keymap.set('n', 'S', 'diw"0P', opts)
-- vim.keymap.set('n', 'S', function()
--   vim.cmd('normal diq"0P')
-- end, opts)

-- Insert mode
-- Move cursor
vim.keymap.set('i', '<A-h>', '<Left>', opts)
vim.keymap.set('i', '<A-j>', '<Down>', opts)
vim.keymap.set('i', '<A-k>', '<Up>', opts)
vim.keymap.set('i', '<A-l>', '<Right>', opts)

-- Paste
vim.keymap.set('i', '<A-p>', '<Esc>"+pa', opts)

-- Disable insert mode keybinds
vim.keymap.set('i', '<C-i>', '<Nop>', opts)
vim.keymap.set('i', '<C-t>', '<Nop>', opts)
vim.keymap.set('i', '<C-l>', '<Nop>', opts)

--Visual mode
--Move selected lines
-- vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv", opts)
-- vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv", opts)
vim.keymap.set('v', 'J', '<Nop>', opts)

-- Stay in indent mode
vim.keymap.set('v', '<', '<gv', opts)
vim.keymap.set('v', '>', '>gv', opts)

-- Keep last yanked when pasting
vim.keymap.set('v', 'p', '"_dP', opts)

-- Terminal mode
--vim.keymap.set("t", "<C-h>", "<cmd>wincmd h<CR>") -- rather keep terminal shortcuts for deletion
vim.keymap.set('t', '<C-j>', '<cmd>wincmd j<CR>', opts)
vim.keymap.set('t', '<C-k>', '<cmd>wincmd k<CR>', opts)
--vim.keymap.set("t", "<C-l>", "<cmd>wincmd l<CR>") -- rather keep terminal shortcuts for clearing

--close terminal
vim.keymap.set('t', '<A-Esc>', '<C-\\><C-n>')

-- Diagnostics toggle
-- https://www.reddit.com/r/neovim/comments/1ae6iwm/disable_lsp_diagnostics/
vim.g.diagnostics_text = true

function Toggle_diagnostics()
  vim.g.diagnostics_text = not vim.g.diagnostics_text
  vim.diagnostic.config({ virtual_text = vim.g.diagnostics_text, underline = vim.g.diagnostics_text })
end

vim.keymap.set('n', '<leader>dd', Toggle_diagnostics, opts)

-- open diagnostics in a float window
vim.keymap.set('n', '<leader>df', '<cmd>lua vim.diagnostic.open_float()<CR>', opts)

-- Diff current file with staged version in Meld (async)
vim.keymap.set('n', '<leader>gm', function()
  if vim.bo.buftype ~= '' then
    return
  end
  vim.cmd('noautocmd write')
  vim.fn.jobstart({ 'git', 'difftool', vim.fn.expand('%') }, {
    on_exit = function()
      vim.schedule(function()
        vim.cmd('checktime')
      end)
    end,
  })
end, opts)

-- Launch Meld as mergetool (async)
vim.keymap.set('n', '<leader>gM', function()
  if vim.bo.buftype ~= '' then
    return
  end
  vim.cmd('noautocmd write')
  vim.fn.jobstart({ 'git', 'mergetool', vim.fn.expand('%') }, {
    on_exit = function()
      vim.schedule(function()
        vim.cmd('checktime')
      end)
    end,
  })
end, opts)

-- Swap two words
-- vim.keymap.set('n', 'gE', function()
--   vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('dawea <Esc>pxBB', true, false, true), 'n', false)
-- end, opts)

-- Swap two chars
-- vim.keymap.set('n', 'ge', function()
--   vim.cmd('normal! xph')
-- end)
