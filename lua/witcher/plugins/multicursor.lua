return {
  {
    'jake-stewart/multicursor.nvim',
    branch = 'native',
    enabled = true,
    config = function()
      local mc = require('multicursor-nvim')
      mc.setup()
      local set = vim.keymap.set

      local sets = {
        multicursor = {
          {
            '<A-k>',
            function()
              if not vim.b.mc_allowed then
                return
              end
              mc.lineAddCursor(-1)
            end,
          },
          {
            '<A-j>',
            function()
              if not vim.b.mc_allowed then
                return
              end
              mc.lineAddCursor(1)
            end,
          },
          {
            '<A-h>',
            function()
              if not vim.b.mc_allowed then
                return
              end
              mc.lineSkipCursor(-1)
            end,
          },
          {
            '<A-l>',
            function()
              if not vim.b.mc_allowed then
                return
              end
              mc.lineSkipCursor(1)
            end,
          },
        },
        -- Resize windows with alt
        resize = {
          { '<A-h>', '<cmd>vertical resize -2<CR>' },
          { '<A-j>', '<cmd>resize +2<CR>' },
          { '<A-k>', '<cmd>resize -2<CR>' },
          { '<A-l>', '<cmd>vertical resize +2<CR>' },
        },
      }

      local function apply(enabled)
        vim.g.mc_enabled = enabled and 1 or 0
        for _, m in ipairs(sets[enabled and 'multicursor' or 'resize']) do
          set({ 'n', 'x' }, m[1], m[2], { desc = enabled and 'multicursor' or 'resize', noremap = true, silent = true })
        end
      end

      apply(false)

      set('n', '<leader>mt', function()
        if mc.hasCursors() then
          mc.clearCursors()
        end
        apply(vim.g.mc_enabled ~= 1)
        vim.notify('multicursor add/skip ' .. (vim.g.mc_enabled == 1 and 'enabled' or 'disabled (resize mode)'))
      end, { desc = 'Toggle multicursor/resize keymaps' })

      -- Add or skip adding a new cursor by matching word/selection
      set({ 'n', 'x' }, '<A-n>', function()
        if not vim.b.mc_allowed then
          return
        end
        mc.matchAddCursor(1)
      end)
      -- set({ 'n', 'x' }, '<leader>s', function()
      --   mc.matchSkipCursor(1)
      -- end)
      set({ 'n', 'x' }, '<A-s>', function()
        if not vim.b.mc_allowed then
          return
        end
        mc.matchSkipCursor(1)
      end)
      -- set({ 'n', 'x' }, '<leader>S', function()
      --   mc.matchSkipCursor(-1)
      -- end)

      -- Add and remove cursors with control + left click.
      -- set('n', '<c-leftmouse>', mc.handleMouse)
      -- set('n', '<c-leftdrag>', mc.handleMouseDrag)
      -- set('n', '<c-leftrelease>', mc.handleMouseRelease)
      --
      -- Disable and enable cursors.

      set({ 'n', 'x' }, '<A-q>', function()
        if not vim.b.mc_allowed then
          return
        end
        mc.toggleCursor()
      end)

      -- Mappings defined in a keymap layer only apply when there are
      -- multiple cursors. This lets you have overlapping mappings.
      mc.addKeymapLayer(function(layerSet)
        -- Select a different cursor as the main one.
        if not vim.b.mc_allowed then
          return
        end
        layerSet({ 'n', 'x' }, '<left>', mc.prevCursor)
        layerSet({ 'n', 'x' }, '<right>', mc.nextCursor)

        -- Delete the main cursor.
        layerSet({ 'n', 'x' }, '<A-x>', mc.deleteCursor)

        -- Enable and clear cursors using escape.
        layerSet('n', '<esc>', function()
          if not mc.cursorsEnabled() then
            mc.enableCursors()
          else
            mc.clearCursors()
            vim.cmd('nohlsearch')
            vim.cmd('redraw!')
          end
        end)
      end)

      -- Customize how cursors look.
      local hl = vim.api.nvim_set_hl
      hl(0, 'MultiCursorCursor', { reverse = true })
      hl(0, 'MultiCursorVisual', { link = 'Visual' })
      hl(0, 'MultiCursorSign', { fg = '#9CDCFE' })
      hl(0, 'MultiCursorMatchPreview', { link = 'Search' })
      hl(0, 'MultiCursorDisabledCursor', { reverse = true })
      hl(0, 'MultiCursorDisabledVisual', { link = 'Visual' })
      hl(0, 'MultiCursorDisabledSign', { fg = '#9CDCFE' })
    end,
  },
}
