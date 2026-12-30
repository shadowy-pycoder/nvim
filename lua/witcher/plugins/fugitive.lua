return {
  'tpope/vim-fugitive',
  enabled = true,
  config = function()
    local augroup = vim.api.nvim_create_augroup('Fugitive', {})

    local autocmd = vim.api.nvim_create_autocmd
    autocmd('BufWinEnter', {
      group = augroup,
      pattern = '*',
      callback = function()
        if vim.bo.ft ~= 'fugitive' then
          return
        end

        local bufnr = vim.api.nvim_get_current_buf()
        local opts = { buffer = bufnr, remap = false }
        -- vim.keymap.set("n", "<leader>p", function()
        --     vim.cmd.Git('push')
        -- end, opts)

        -- -- rebase always
        -- vim.keymap.set("n", "<leader>P", function()
        --     vim.cmd.Git({'pull',  '--rebase'})
        -- end, opts)
        -- vim.keymap.set("n", "<leader>t", ":Git push -u origin ", opts);
      end,
    })
    vim.keymap.set('n', '<leader>gs', '<cmd>tab Git<CR>', { desc = 'git status' })
    -- vim.keymap.set('n', '<leader>gm', '<cmd>Gvdiffsplit!<CR>', { desc = 'split window for merge' })
    -- vim.keymap.set('n', 'gu', '<cmd>diffget //2<CR>', { desc = 'get changes from the left' })
    -- vim.keymap.set('n', 'gh', '<cmd>diffget //3<CR>', { desc = 'get changes from the right' })

    local HEAD_REF, BASE_REF = 'refs/review/head', 'refs/review/base'

    local function git(...)
      local r = vim.fn.FugitiveExecute({ ... })
      if r.exit_status == 0 then
        return vim.trim(table.concat(r.stdout, '\n'))
      end
    end

    local function warn(msg)
      vim.notify(msg, vim.log.levels.WARN)
    end

    local function fork_point()
      for _, ref in ipairs({ 'upstream/main', 'upstream/master', 'origin/HEAD' }) do
        local mb = git('merge-base', ref, 'HEAD')
        if mb then
          return mb
        end
      end
    end

    local function clear_refs()
      git('update-ref', '-d', HEAD_REF)
      git('update-ref', '-d', BASE_REF)
    end

    local function resolve_base(arg)
      if arg == '' then
        return fork_point()
      end
      if arg:match('^%d+$') then
        return git('rev-parse', '--verify', 'HEAD~' .. arg)
      end
      return git('merge-base', arg, 'HEAD')
    end

    vim.api.nvim_create_user_command('SoftReview', function(o)
      if git('rev-parse', '-q', '--verify', HEAD_REF) then
        return warn('Review active, run :SoftRestore')
      end

      local base = resolve_base(o.args)
      if not base or base == git('rev-parse', 'HEAD') then
        return warn('No commits to review')
      end

      if
        not (git('update-ref', HEAD_REF, 'HEAD') and git('update-ref', BASE_REF, base) and git('reset', '--soft', base))
      then
        clear_refs()
        return warn('Review setup failed')
      end

      vim.fn.FugitiveDidChange()
      vim.cmd('tab Git')
      -- review_tab = vim.api.nvim_get_current_tabpage()
    end, { nargs = '?' })

    vim.api.nvim_create_user_command('SoftRestore', function()
      local head = git('rev-parse', '-q', '--verify', HEAD_REF)
      if not head then
        return warn('Nothing to restore')
      end

      if git('rev-parse', 'HEAD') ~= git('rev-parse', BASE_REF) then
        return warn('HEAD moved, not restoring')
      end
      if not git('reset', '--soft', head) then
        return warn('Restore failed')
      end
      clear_refs()
      vim.fn.FugitiveDidChange()

      -- if review_tab and vim.api.nvim_tabpage_is_valid(review_tab) and #vim.api.nvim_list_tabpages() > 1 then
      --   vim.cmd('tabclose ' .. vim.api.nvim_tabpage_get_number(review_tab))
      -- end
      -- review_tab = nil
    end, {})
  end,
}
