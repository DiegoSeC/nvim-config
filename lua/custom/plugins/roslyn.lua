return {
  'seblyng/roslyn.nvim',
  ft = { 'cs', 'razor' }, -- load only when a C#/Razor buffer is opened
  ---@module 'roslyn.config'
  ---@type RoslynNvimConfig
  opts = {
    -- your configuration comes here; leave empty for default settings
    filewatching = 'roslyn',
  },
}
