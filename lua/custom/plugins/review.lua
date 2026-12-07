-- Review annotations on codediff.nvim diffs, exported as markdown for AI tools (https://github.com/georgeguimaraes/review.nvim).
--   <leader>rr  open the working-tree review (:Review)
--   <leader>rc  review commits        <leader>rb  review branch
--   <leader>rn  note here (n/v)       <leader>re  edit comment
--   <leader>rd  delete comment        <leader>rx  export
return {
  'georgeguimaraes/review.nvim',
  version = '*',
  dependencies = { 'esmuellert/codediff.nvim', 'MunifTanjim/nui.nvim' },
  event = 'VeryLazy',
  keys = {
    { '<leader>rr', '<cmd>Review<cr>', desc = 'Review working tree' },
    { '<leader>rc', '<cmd>Review commits<cr>', desc = 'Review commits' },
    { '<leader>rb', '<cmd>Review branch<cr>', desc = 'Review branch' },
    { '<leader>rn', ':Review note<cr>', mode = { 'n', 'v' }, desc = 'Review: note here' },
    { '<leader>re', '<cmd>Review edit<cr>', desc = 'Review: edit comment' },
    { '<leader>rd', '<cmd>Review delete<cr>', desc = 'Review: delete comment' },
    { '<leader>rx', '<cmd>Review export<cr>', desc = 'Review: export' },
  },
  opts = {},
}
