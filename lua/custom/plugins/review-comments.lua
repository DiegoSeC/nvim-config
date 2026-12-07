-- Adds a "Comments" group to codediff's explorer that lists every review.nvim comment.
-- Wraps codediff/review internals (tree builder, node formatter, refresh.select):
-- if either plugin changes them, this needs updating.
return {
  dir = vim.fn.stdpath 'config',
  name = 'review-comments',
  event = 'VeryLazy',
  config = function()
    require('lazy').load { plugins = { 'codediff.nvim', 'review.nvim' } }

    local Line = require 'codediff.ui.lib.line'
    local Tree = require 'codediff.ui.lib.tree'
    local lifecycle = require 'codediff.ui.lifecycle'
    local line_stats = require 'codediff.ui.explorer.line_stats'
    local nodes = require 'codediff.ui.explorer.nodes'
    local refresh = require 'codediff.ui.refresh'
    local tree = require 'codediff.ui.explorer.tree'
    local review_config = require 'review.config'
    local store = require 'review.store'
    local utils = require 'review.utils'

    -- Each comment remembers the HEAD it was made on; once HEAD moves (a commit), its line numbers no longer apply.
    -- HEAD is cached: a git spawn on every tree rebuild stalls the UI. Invalidated when focus returns or lazygit closes.
    local cached_head, head_stale = nil, true
    local function head()
      if head_stale then
        local out = vim.fn.systemlist { 'git', '-C', utils.git_root() or '', 'rev-parse', 'HEAD' }
        cached_head = vim.v.shell_error == 0 and out[1] or nil
        head_stale = false
      end
      return cached_head
    end
    local function invalidate_head() head_stale = true end

    local orig_add = store.add
    store.add = function(...)
      local comment = orig_add(...)
      invalidate_head()
      comment.commit = head()
      require('review.storage').save(store.comments)
      return comment
    end

    -- Comments from an older HEAD are removed. Untagged comments (made before this existed, or while the repo had no commits) adopt the current HEAD, so the next commit removes them.
    local function prune()
      local current = head()
      if not current then
        return
      end
      store.load()
      local adopted = false
      for _, c in ipairs(store.get_all()) do
        if not c.commit then
          c.commit = current
          adopted = true
        elseif c.commit ~= current then
          store.delete(c.id)
        end
      end
      if adopted then
        require('review.storage').save(store.comments)
      end
    end

    local function comments_group(git_root)
      prune()
      local types = review_config.get().comment_types
      local children = {}
      for _, c in ipairs(store.get_all()) do
        local t = types[c.type] or {}
        children[#children + 1] = Tree.Node {
          text = c.text,
          data = {
            type = 'review_comment',
            review_comment = true,
            id = c.id,
            abs = (git_root or utils.git_root() or '') .. '/' .. c.file,
            file = c.file,
            line = c.line,
            text = c.text,
            icon = t.icon or '●',
            icon_hl = t.hl,
          },
        }
      end
      local group = Tree.Node({
        text = string.format('Comments (%d)', #children),
        data = { type = 'group', name = 'review_comments', label = 'Comments', file_count = #children, stats = line_stats.sum {}, files = {} },
      }, children)
      group:expand()
      return group
    end

    -- Append the Comments group to codediff's explorer tree (rebuilds go through here too)
    local orig_create = tree.create_tree_data
    tree.create_tree_data = function(status_result, git_root, base_revision, is_dir_mode, visible_groups)
      local result = orig_create(status_result, git_root, base_revision, is_dir_mode, visible_groups)
      table.insert(result, comments_group(git_root))
      return result
    end

    -- Comment rows: type icon, first line of the text, then file:line
    local orig_prepare = nodes.prepare_node
    nodes.prepare_node = function(node, max_width, selected_path, selected_group)
      local data = node.data or {}
      if not data.review_comment then
        return orig_prepare(node, max_width, selected_path, selected_group)
      end
      local first = (data.text or ''):match '[^\n]*'
      if #first > 60 then
        first = first:sub(1, 57) .. '...'
      end
      return Line()
        :append('  ' .. data.icon .. ' ', data.icon_hl)
        :append(first)
        :append('  ' .. data.file .. ':' .. data.line, 'Comment')
    end

    -- Selecting a comment opens its file in a new tab, where review marks are drawn
    local orig_select = refresh.select
    refresh.select = function(tabpage, file, opts)
      if not (file and file.review_comment) then
        return orig_select(tabpage, file, opts)
      end
      if not vim.uv.fs_stat(file.abs) then
        -- Deleted in the worktree: show codediff's diff instead of the missing file.
        -- A staged deletion (git rm) compares HEAD with the index; otherwise index with worktree.
        vim.fn.system { 'git', '-C', utils.git_root() or '', 'diff', '--cached', '--quiet', '--', file.file }
        local group = vim.v.shell_error ~= 0 and 'staged' or 'unstaged'
        return orig_select(tabpage, { path = file.file, status = 'D', group = group }, opts)
      end
      vim.cmd('tabedit ' .. vim.fn.fnameescape(file.abs))
      pcall(vim.api.nvim_win_set_cursor, 0, { file.line, 0 })
      return true
    end

    -- A commit made in another tool is noticed when focus returns to Neovim
    vim.api.nvim_create_autocmd({ 'FocusGained', 'TermClose' }, {
      pattern = { '*', '*lazygit*' },
      callback = function()
        invalidate_head()
        prune()
      end,
    })
    prune()

    -- Comments added in review are not announced to codediff, so refresh the list when the explorer is entered
    vim.api.nvim_create_autocmd('WinEnter', {
      callback = function()
        if vim.bo.filetype ~= 'codediff-explorer' then
          return
        end
        invalidate_head() -- a commit made in a terminal split does not fire FocusGained
        local explorer = lifecycle.get_panel_view(vim.api.nvim_get_current_tabpage())
        if explorer and explorer.tree then
          tree.rebuild(explorer)
        end
      end,
    })

    -- 'd' on a comment row deletes it (same Yes/No prompt as review's <leader>rd); other rows are untouched
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'codediff-explorer',
      callback = function(ev)
        vim.keymap.set('n', 'd', function()
          local explorer = lifecycle.get_panel_view(vim.api.nvim_get_current_tabpage())
          local node = explorer and explorer.tree and explorer.tree:get_node()
          local data = node and node.data
          if not (data and data.review_comment) then
            return
          end
          vim.ui.select({ 'Yes', 'No' }, { prompt = 'Delete this comment?' }, function(choice)
            if choice ~= 'Yes' then
              return
            end
            store.delete(data.id)
            tree.rebuild(explorer)
          end)
        end, { buffer = ev.buf, silent = true, nowait = true, desc = 'Delete review comment' })
      end,
    })
  end,
}
