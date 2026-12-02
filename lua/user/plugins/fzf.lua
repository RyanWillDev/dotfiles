local M = {}
local vim = _G.vim -- Let lua lsp know that vim is global

-- fzf bind prefix: when nothing is marked (tab/C-i), select every filtered
-- result so the action receives the whole filtered list.
M.select_all_if_none = [[transform([ "$FZF_SELECT_COUNT" -eq 0 ] && echo select-all || true)]]

function M.config(_plugin, opts)
  local fzf = require('fzf-lua')

  local ignore_patterns =
  [[-g "!.git" -g "!.worktrees/**/*" -g "!_build" -g "!deps" -g "!node_modules" -g "!.elixir_ls/**" -g "!.expert/**" -g "!**/*.beam" -g "!cover/**/*" -g "!python/venv/**/*"]]

  fzf.setup({
    -- `true` keeps fzf-lua's default binds; without it these tables replace them.
    -- builtin = neovim previewer (files, grep, lsp); fzf = shell previewer (git).
    keymap = {
      builtin = {
        true,
        ["<M-j>"] = "preview-half-page-down",
        ["<M-k>"] = "preview-half-page-up",
      },
      fzf = {
        true,
        ["alt-j"] = "preview-half-page-down",
        ["alt-k"] = "preview-half-page-up",
      },
    },
    actions = {
      -- Shared by every file-like picker (files, grep, live_grep, lsp_*).
      -- ctrl-y sends marked results to quickfix, or all filtered results
      -- when none are marked.
      files = {
        true, -- keep fzf-lua's default file actions (enter, ctrl-s/v/t, ...)
        ["ctrl-y"] = {
          fn = fzf.actions.file_sel_to_qf,
          prefix = M.select_all_if_none,
        },
      },
    },
    grep = {
      hidden    = true,
      no_ignore = true,
      rg_opts   = [[--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -P ]] ..
      ignore_patterns,

    },
    files = {
      hidden    = true,
      no_ignore = true,
      cmd       = "rg --color=never --hidden --files -P " .. ignore_patterns,
    },
  })
end

function M.keymaps()
  local fzf = require('fzf-lua')

  vim.keymap.set('n', '<leader>fp', fzf.files, { desc = "Find files", noremap = true })
  vim.keymap.set('n', '<leader>fs', fzf.live_grep, { desc = "Live grep", noremap = true })
  vim.keymap.set('n', '<leader>ft', function()
    require('fzf-lua').grep({ search = 'TODO' })
  end, { desc = "Find TODO comments", noremap = true })

  -- Vim related searches
  vim.keymap.set('n', '<leader>fb', fzf.buffers, { desc = "Buffers", noremap = true })
  vim.keymap.set('n', '<leader>fh', fzf.helptags, { desc = "Help tags", noremap = true })
  vim.keymap.set('n', '<leader>fk', fzf.keymaps, { desc = "Keymaps", noremap = true })

  -- Visual mode: grep selected text
  vim.keymap.set('v', '<leader>fs', function()
    local selection = vim.fn.getregion(vim.fn.getpos('v'), vim.fn.getpos('.'), { type = vim.fn.mode() })
    fzf.live_grep({ search = table.concat(selection, '\n') })
  end, { desc = "Live grep selection", noremap = true })

  -- Git related searches
  -- Unstaged changes (modified/deleted) plus untracked files. Passed per call,
  -- not in setup(), so git_commits' ctrl-d still diffs the chosen commit.
  -- Untracked files have no index entry, so preview them as all-new.
  vim.keymap.set('n', '<leader>fg', function()
    fzf.git_diff({
      prompt  = "Unstaged+Untracked> ",
      -- cmd ignores the ref; "" stops fzf-lua defaulting it to HEAD and
      -- showing a misleading "ref: HEAD" header.
      ref     = "",
      cmd     = "git ls-files --modified --others --exclude-standard --deduplicate",
      preview = "if git ls-files --error-unmatch -- {file} >/dev/null 2>&1; " ..
          "then git diff --color=always -- {file}; " ..
          "else git diff --color=always --no-index -- /dev/null {file}; fi",
    })
  end, { desc = "Search unstaged + untracked files", noremap = true })
  vim.keymap.set('n', '<leader>fc', fzf.git_commits, { desc = "Search git commits", noremap = true })

  -- LSP-related searches
  vim.keymap.set('n', 'gd', fzf.lsp_definitions, { desc = "Find definitions", noremap = true })
  vim.keymap.set('n', 'gr', fzf.lsp_references, { desc = "Find references", noremap = true })
  vim.keymap.set('n', 'go', fzf.lsp_outgoing_calls, { desc = "Find outgoing calls", noremap = true })
  vim.keymap.set('n', 'gi', fzf.lsp_incoming_calls, { desc = "Find incoming calls", noremap = true })
end

return M
