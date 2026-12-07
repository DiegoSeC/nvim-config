-- Review annotations on codediff.nvim diffs, exported as markdown for AI tools (https://github.com/georgeguimaraes/review.nvim).
--   <leader>rr  open the working-tree review (:Review)
--   <leader>rc  review commits        <leader>rb  review branch
--   <leader>rn  note here (n/v)       <leader>re  edit comment
--   <leader>rd  delete comment        <leader>rx  export
--   <leader>rp  push comments into the Claude terminal (pasted, not submitted)

-- Paste the review into the snacks 'claude' terminal instead of the clipboard
local function push_to_claude()
  if require('review.store').count() == 0 then
    return vim.notify('No review comments to send', vim.log.levels.WARN)
  end
  local term, created = Snacks.terminal.get 'claude'
  term:show():focus()
  local markdown = require('review.export').generate_markdown()
  -- shortcut: fixed 1.5s wait for a fresh Claude to boot, a slow start loses the paste, upgrade to waiting on its first output
  local send = function()
    vim.api.nvim_chan_send(vim.b[term.buf].terminal_job_id, '\27[200~' .. markdown .. '\27[201~')
  end
  if created then
    vim.defer_fn(send, 1500)
  else
    send()
  end
end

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
    { '<leader>rp', push_to_claude, desc = 'Review: push to Claude' },
  },
  opts = {},
}
