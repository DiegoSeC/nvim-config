return {
  {
    'rachartier/tiny-inline-diagnostic.nvim',
    event = 'VeryLazy',
    priority = 1000,
    -- Disabled while chasing lag: it re-renders diagnostics on every cursor move.
    enabled = false,
    opts = {},
  },
}
