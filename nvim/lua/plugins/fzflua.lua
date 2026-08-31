return {
  'ibhagwan/fzf-lua',
  lazy = false,
  config = function()
    require('fzf-lua').setup {
      fzf_colors = true,
      fzf_opts = {
        ['--cycle'] = true,
        ['--ansi'] = true,
        ['--height'] = '100%',
        ['--highlight-line'] = true,
      },
      winopts = {
        height = 0.90,
        width = 0.80,
        preview = {
          layout = 'vertical',
        },
      },
      defaults = {
        -- show greyed-out directory before filename
        formatter = 'path.dirname_first',
      },
      keymap = {
        fzf = {
          ['ctrl-k'] = 'up',
          ['ctrl-j'] = 'down',
          ['ctrl-b'] = 'preview-page-up',
          ['ctrl-f'] = 'preview-page-down',
          ['ctrl-u'] = 'half-page-up',
          ['ctrl-d'] = 'half-page-down',
          ['alt-a'] = 'toggle-all',
          ['alt-g'] = 'first',
          ['alt-G'] = 'last',
          ['ctrl-c'] = 'abort',
        },
      },
    }
    require('fzf-lua').register_ui_select()
  end,
  keys = {
    { '<leader>ff', ':FzfLua files<CR>', desc = 'Search Files' },
    { '<leader>fb', ':FzfLua buffers<CR>', desc = 'Search Buffers' },
    { '<leader>/', ':FzfLua blines<CR>', desc = 'Fuzzy Search Current Buffer' },
    { '<leader>f/', ':FzfLua live_grep_native<CR>', desc = 'Search Live Grep' },
    { '<leader>fr', ':FzfLua resume<CR>', desc = 'Search Resume' },
    { '<leader>fd', ':FzfLua diagnostics_workspace<CR>', desc = 'Search Diagnostics' },
    { '<leader>fs', ':FzfLua lsp_document_symbols<CR>', desc = 'Search Document Symbols' },
    { '<leader>fw', ':FzfLua grep_cword<CR>', desc = 'Search Current Word' },
    { '<leader>fk', ':FzfLua keymaps<CR>', desc = 'Search Keymaps' },
    { '<leader>fu', ':FzfLua undotree<CR>', desc = 'Search undotree' },
    {
      '<leader>js',
      function()
        local fzf = require 'fzf-lua'
        local root = vim.trim(vim.fn.system 'jj root 2>/dev/null')
        if root == '' then
          vim.notify('Not in a jj repo', vim.log.levels.WARN)
          return
        end
        local lines = vim.fn.systemlist [[jj diff --no-pager -T 'self.status_char() ++ "\t" ++ self.path() ++ "\n"' 2>/dev/null]]
        if vim.v.shell_error ~= 0 then
          vim.notify('Could not read jj changes', vim.log.levels.ERROR)
          return
        end
        local entries, paths = {}, {}
        local status_hl = { M = 'DiagnosticWarn', A = 'DiagnosticOk', D = 'DiagnosticError', R = 'DiagnosticInfo', C = 'DiagnosticInfo' }
        for _, line in ipairs(lines) do
          local st, path = line:match '^([MADRC])\t(.+)$'
          if st and path then
            local icon, icon_hl = MiniIcons.get('file', path)
            local entry = fzf.utils.ansi_from_hl(status_hl[st] or 'Normal', st)
              .. ' ' .. fzf.utils.ansi_from_hl(icon_hl, icon)
              .. ' ' .. path
            table.insert(entries, entry)
            paths[fzf.utils.strip_ansi_coloring(entry)] = root .. '/' .. path
          end
        end
        if #entries == 0 then
          vim.notify('No jj changes', vim.log.levels.INFO)
          return
        end
        fzf.fzf_exec(entries, {
          prompt = 'JJ Status> ',
          actions = {
            ['default'] = function(selected)
              if not selected or #selected == 0 then return end
              local path = paths[fzf.utils.strip_ansi_coloring(selected[1])]
              if path and vim.fn.filereadable(path) == 1 then
                vim.cmd('edit ' .. vim.fn.fnameescape(path))
              elseif path then
                vim.notify('File no longer exists: ' .. path, vim.log.levels.WARN)
              end
            end,
          },
        })
      end,
      desc = 'JJ Status',
    },
  },
}
