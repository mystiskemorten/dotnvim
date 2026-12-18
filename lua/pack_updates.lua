-- Counts plugins that vim.pack.update() would move to a newer revision, for
-- the statusline (like lazy.nvim's update checker).
--
-- Asks each plugin's remote with `git ls-remote`, so nothing on disk changes.
-- The target revision is picked the way vim.pack picks it:
--   version = nil           -> the remote's default branch (HEAD)
--   version = "branch"      -> that branch
--   version = "tag"/"hash"  -> pinned, never counted
--   version = range         -> newest semver tag inside the range

local M = {}

-- Names of plugins with an update. nil until the first check has finished.
local outdated = nil

-- Parses `git ls-remote` output into { [ref] = commit }. For an annotated tag
-- the peeled `ref^{}` line holds the commit, so it wins over the tag object.
local function parse_refs(output)
  local refs = {}
  for line in output:gmatch("[^\n]+") do
    local sha, ref = line:match("^(%x+)\t(.+)$")
    if ref then
      local name, peeled = ref:gsub("%^{}$", "")
      if peeled == 1 or refs[name] == nil then
        refs[name] = sha
      end
    end
  end
  return refs
end

local function newest_tag_commit(refs, range)
  local best_version, best_commit
  for ref, sha in pairs(refs) do
    local tag = ref:match("^refs/tags/(.+)$")
    local version = tag and vim.version.parse(tag, { strict = true })
    if version and range:has(version) and (not best_version or version > best_version) then
      best_version, best_commit = version, sha
    end
  end
  return best_commit
end

-- Calls on_done(target_commit_or_nil, error_or_nil). nil target means pinned.
local function remote_target(spec, on_done)
  local version = spec.version
  local ref_args
  if version == nil then
    ref_args = { "HEAD" }
  elseif type(version) == "string" then
    ref_args = { "refs/heads/" .. version }
  else
    ref_args = { "--tags" }
  end

  local cmd = vim.list_extend({ "git", "ls-remote", spec.src }, ref_args)
  vim.system(cmd, { text = true }, function(result)
    if result.code ~= 0 then
      on_done(nil, vim.trim(result.stderr))
      return
    end
    local refs = parse_refs(result.stdout)
    if version == nil then
      on_done(refs.HEAD, nil)
    elseif type(version) == "string" then
      -- No such branch means a tag or commit hash: pinned.
      on_done(refs["refs/heads/" .. version], nil)
    else
      on_done(newest_tag_commit(refs, version), nil)
    end
  end)
end

-- Checks every active plugin and refreshes the statusline when done. Plugins
-- that could not be checked (e.g. offline) are reported, not counted.
function M.check()
  local plugins = vim.tbl_filter(function(plugin)
    return plugin.active
  end, vim.pack.get(nil, { info = false }))

  local found = {}
  local failed = {}
  local pending = #plugins

  local function finish()
    table.sort(found)
    outdated = found
    if #failed > 0 then
      vim.notify(
        "Could not check for updates:\n" .. table.concat(failed, "\n"),
        vim.log.levels.WARN
      )
    end
    require("lualine").refresh()
  end

  for _, plugin in ipairs(plugins) do
    remote_target(plugin.spec, function(target, err)
      vim.schedule(function()
        if err then
          table.insert(failed, plugin.spec.name .. ": " .. err)
        elseif target and target ~= plugin.rev then
          table.insert(found, plugin.spec.name)
        end
        pending = pending - 1
        if pending == 0 then
          finish()
        end
      end)
    end)
  end
end

-- Number of plugins with an update; 0 until the first check has finished.
function M.count()
  return outdated and #outdated or 0
end

-- Drops a plugin from the count once vim.pack has updated it.
function M.mark_updated(name)
  if outdated == nil then
    return
  end
  outdated = vim.tbl_filter(function(other)
    return other ~= name
  end, outdated)
  require("lualine").refresh()
end

-- Opens vim.pack's review buffer for the plugins that have updates.
function M.update()
  if outdated == nil or #outdated == 0 then
    vim.pack.update()
    return
  end
  vim.pack.update(outdated)
end

return M
