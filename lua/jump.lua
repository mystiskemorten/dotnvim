-- A small replacement for flash.nvim's `s`: press s, type two characters,
-- then press the letter shown on the match you want. Current window only.
-- Works in normal, visual and operator-pending mode (e.g. `ds` + target).

local M = {}

local namespace = vim.api.nvim_create_namespace("jump")
local labels = "asdfghjklqwertyuiopzxcvbnm"
local escape = vim.keycode("<Esc>")

-- Returns the typed character, or nil when the user pressed <Esc> or <C-c>.
local function read_char()
  local ok, char = pcall(vim.fn.getcharstr)
  if not ok or char == escape then
    return nil
  end
  return char
end

-- Very nomagic, so every typed character is matched literally.
-- Case follows 'ignorecase' and 'smartcase', like a normal search.
local function build_pattern(text)
  local ignore_case = vim.o.ignorecase and not (vim.o.smartcase and text:find("%u"))
  local case_flag = ignore_case and "\\c" or "\\C"
  return "\\V" .. case_flag .. vim.fn.escape(text, "\\")
end

-- All matches on the visible lines, closest to the cursor first.
-- Each match is { line, col } with a 1-based line and 0-based byte column.
local function find_matches(pattern)
  local cursor = vim.api.nvim_win_get_cursor(0)
  local first_line = vim.fn.line("w0")
  local last_line = vim.fn.line("w$")
  local lines = vim.api.nvim_buf_get_lines(0, first_line - 1, last_line, false)

  local matches = {}
  for index, text in ipairs(lines) do
    local line = first_line + index - 1
    if vim.fn.foldclosed(line) == -1 then
      local col = vim.fn.match(text, pattern)
      while col >= 0 do
        local is_cursor = line == cursor[1] and col == cursor[2]
        if not is_cursor then
          table.insert(matches, { line, col })
        end
        col = vim.fn.match(text, pattern, col + 1)
      end
    end
  end

  local function distance(match)
    return math.abs(match[1] - cursor[1]) * 1000 + math.abs(match[2] - cursor[2])
  end
  table.sort(matches, function(a, b)
    return distance(a) < distance(b)
  end)
  return matches
end

local function show_labels(matches)
  local labelled = {}
  for index = 1, math.min(#matches, #labels) do
    local label = labels:sub(index, index)
    local match = matches[index]
    labelled[label] = match
    vim.api.nvim_buf_set_extmark(0, namespace, match[1] - 1, match[2], {
      virt_text = { { label, "JumpLabel" } },
      virt_text_pos = "overlay",
      hl_mode = "replace",
    })
  end
  vim.cmd.redraw()
  return labelled
end

function M.jump()
  -- Set on every jump, since :colorscheme clears highlight groups.
  vim.api.nvim_set_hl(0, "JumpLabel", { link = "Substitute", default = true })

  local first = read_char()
  if not first then
    return
  end
  local second = read_char()
  if not second then
    return
  end

  local matches = find_matches(build_pattern(first .. second))
  if #matches == 0 then
    vim.notify("No match for " .. first .. second, vim.log.levels.INFO)
    return
  end

  local labelled = show_labels(matches)
  local label = read_char()
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)

  local target = label and labelled[label]
  if not target then
    return
  end

  vim.cmd("normal! m'") -- so <C-o> jumps back
  vim.api.nvim_win_set_cursor(0, target)
end

return M
