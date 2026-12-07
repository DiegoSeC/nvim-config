return {
  'folke/snacks.nvim',
  priority = 1000,
  lazy = false,
  ---@type snacks.Config
  opts = {
    -- Animations and smooth scrolling disabled while chasing lag.
    animate = {
      enabled = false,
    },
    scroll = {
      enabled = false,
    },
    bigfile = {
      -- your bigfile configuration comes here
      -- or leave it empty to use the default settings
      -- refer to the configuration section below
      notify = true,
      size = 1.2 * 1024 * 1024,
      enabled = true,
    },
    lazygit = {
      enabled = true,
    },
    dashboard = {
      enabled = true,
    },
    picker = {
      enabled = true,
    },
  },
  -- LSP pickers, bound per buffer when a server attaches
  init = function()
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('snacks-lsp-attach', { clear = true }),
      callback = function(event)
        local function map(lhs, fn, desc)
          vim.keymap.set('n', lhs, fn, { buffer = event.buf, desc = desc })
        end
        map('grr', function() Snacks.picker.lsp_references() end, '[G]oto [R]eferences')
        map('gri', function() Snacks.picker.lsp_implementations() end, '[G]oto [I]mplementation')
        map('grd', function() Snacks.picker.lsp_definitions() end, '[G]oto [D]efinition')
        map('grt', function() Snacks.picker.lsp_type_definitions() end, '[G]oto [T]ype Definition')
        map('gO', function() Snacks.picker.lsp_symbols() end, 'Open Document Symbols')
        map('gW', function() Snacks.picker.lsp_workspace_symbols() end, 'Open Workspace Symbols')
      end,
    })
  end,
  keys = {
    {
      '<leader>gb',
      function()
        Snacks.git.blame_line()
      end,
      desc = 'Git Blame Line',
    },
    {
      '<leader>gg',
      function()
        Snacks.lazygit()
      end,
      desc = 'Lazygit',
    },
    {
      '<leader>gl',
      function()
        Snacks.lazygit.log()
      end,
      desc = 'Lazygit Log (cwd)',
    },
    {
      '<leader>un',
      '<cmd>Noice dismiss<cr>',
      desc = 'Dismiss All Notifications',
    },
    {
      '<leader>tt',
      function()
        Snacks.terminal()
      end,
      desc = 'Toggle Terminal',
    },
    -- Search
    { '<leader>sh', function() Snacks.picker.help() end, desc = '[S]earch [H]elp' },
    { '<leader>sk', function() Snacks.picker.keymaps() end, desc = '[S]earch [K]eymaps' },
    { '<leader>sf', function() Snacks.picker.files() end, desc = '[S]earch [F]iles' },
    { '<leader>ss', function() Snacks.picker.pickers() end, desc = '[S]earch [S]elect Picker' },
    { '<leader>sg', function() Snacks.picker.grep() end, desc = '[S]earch by [G]rep' },
    { '<leader>sw', function() Snacks.picker.grep_word() end, mode = { 'n', 'v' }, desc = '[S]earch current [W]ord' },
    { '<leader>sd', function() Snacks.picker.diagnostics() end, desc = '[S]earch [D]iagnostics' },
    { '<leader>sr', function() Snacks.picker.resume() end, desc = '[S]earch [R]esume' },
    { '<leader>s.', function() Snacks.picker.recent() end, desc = '[S]earch Recent Files ("." for repeat)' },
    { '<leader>sc', function() Snacks.picker.commands() end, desc = '[S]earch [C]ommands' },
    { '<leader><leader>', function() Snacks.picker.buffers() end, desc = '[ ] Find existing buffers' },
    { '<leader>su', function() Snacks.picker.git_status() end, desc = '[S]earch [U]ncommitted files' },
    { '<leader>sb', function() Snacks.picker.lines() end, desc = '[S]earch in current [B]uffer' },
    { '<leader>s/', function() Snacks.picker.grep_buffers() end, desc = '[S]earch [/] in Open Files' },
    { '<leader>sn', function() Snacks.picker.files { cwd = vim.fn.stdpath 'config' } end, desc = '[S]earch [N]eovim files' },
  },
}
