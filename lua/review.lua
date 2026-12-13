-- Code review against the branch this branch was made from.
--
-- The review base is the branch saved with <leader>gM (git config
-- branch.<name>.base), so a branch made from a feature branch is reviewed
-- against that feature branch. Without a saved base it is origin's default
-- branch (origin/HEAD, e.g. origin/main).
--
-- Starting a review opens the changed files in a picker and points gitsigns
-- at the same merge-base, so the signs match what the picker shows.

local M = {}

-- First line of a git command's output, or nil when git fails.
local function git(args)
  local result = vim.system(args, { text = true }):wait()
  if result.code ~= 0 then
    return nil
  end
  return vim.split(result.stdout, "\n", { trimempty = true })[1]
end

local function current_branch()
  return git({ "git", "branch", "--show-current" })
end

-- Returns the review base, or nil and the reason there is none.
function M.base()
  local branch = current_branch()
  if branch then
    local saved = git({ "git", "config", "--get", "branch." .. branch .. ".base" })
    if saved then
      return saved
    end
  end
  local origin_default = git({ "git", "rev-parse", "--abbrev-ref", "origin/HEAD" })
  if origin_default then
    return origin_default
  end
  return nil, "No base: save one with <leader>gM, or run `git remote set-head origin --auto`"
end

-- Returns base and merge-base commit, or nil after telling the user why.
local function resolve()
  local base, reason = M.base()
  if not base then
    vim.notify(reason, vim.log.levels.ERROR)
    return nil
  end
  local merge_base = git({ "git", "merge-base", "HEAD", base })
  if not merge_base then
    vim.notify("No merge-base between HEAD and " .. base, vim.log.levels.ERROR)
    return nil
  end
  return base, merge_base
end

-- Point gitsigns at the review base in every buffer.
function M.apply_signs()
  local base, merge_base = resolve()
  if not base then
    return
  end
  require("gitsigns").change_base(merge_base, true)
  vim.notify("Gitsigns base: " .. base)
end

-- Picker with every file changed since the review base (committed or not),
-- and gitsigns pointed at the same base.
function M.start()
  local base, merge_base = resolve()
  if not base then
    return
  end
  require("gitsigns").change_base(merge_base, true)
  Snacks.picker.git_diff({ base = merge_base, group = true, title = "Changes since " .. base })
end

-- Gitsigns back to comparing against the index, for normal editing.
function M.stop()
  require("gitsigns").change_base(nil, true) -- nil means the index
  vim.notify("Gitsigns base: index")
end

-- Side-by-side diff of the current file against the review base.
function M.diff_file()
  local base, merge_base = resolve()
  if not base then
    return
  end
  require("gitsigns").diffthis(merge_base)
end

-- Pick a local branch as this branch's review base, save it, and apply it.
function M.pick_base()
  local branch = current_branch()
  if not branch then
    vim.notify("Not on a branch (detached HEAD or not a git repo)", vim.log.levels.ERROR)
    return
  end
  local result = vim
    .system({ "git", "for-each-ref", "--format=%(refname:short)", "refs/heads" }, { text = true })
    :wait()
  if result.code ~= 0 then
    vim.notify("Could not list branches: " .. result.stderr, vim.log.levels.ERROR)
    return
  end
  local branches = vim.split(result.stdout, "\n", { trimempty = true })
  vim.ui.select(branches, { prompt = "Base branch for " .. branch }, function(choice)
    if not choice then
      return
    end
    local saved = vim.system({ "git", "config", "branch." .. branch .. ".base", choice }, { text = true }):wait()
    if saved.code ~= 0 then
      vim.notify("Could not save base branch: " .. saved.stderr, vim.log.levels.ERROR)
      return
    end
    M.apply_signs()
  end)
end

return M
