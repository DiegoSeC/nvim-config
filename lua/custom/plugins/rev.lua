-- Review comments on codediff.nvim diffs, sent to the AI tool (https://github.com/DiegoSeC/rev.nvim).
--   <leader>rr  comment on the current line (or the visual selection)
-- Other commands: :RevDelete, :RevDone, :RevPush, :RevToggle, :RevComment!
-- No lazy triggers on purpose: the plugin must be loaded at startup so its
-- CodeDiffRender autocmd is active when a diff is opened.
return {
  'DiegoSeC/rev.nvim',
  dependencies = { 'folke/snacks.nvim', 'esmuellert/codediff.nvim' },
  opts = {},
  keys = {
    { '<leader>rr', ':RevComment<CR>', mode = { 'n', 'x' }, desc = 'Rev: comment on line(s)' },
  },
}
