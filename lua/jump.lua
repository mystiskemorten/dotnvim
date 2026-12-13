-- A small replacement for flash.nvim's `s`: press s, type two characters,
-- then press the letter shown on the match you want. Current window only.
-- Works in normal, visual and operator-pending mode (e.g. `ds` + target).
-- Known limit: `.` after `ds…` asks for a new target instead of repeating.

local M = {}

local namespace = vim.api.nvim_create_namespace("jump")
local labels = "asdfghjklqwertyuiopzxcvbnm"
local escape = vim.keycode("<Esc>")
local special_key_prefix = "\128" -- getcharstr() starts <BS>, arrows, mouse etc. with this byte

-- Returns the typed character, or nil when the user cancelled with <Esc>,
-- <C-c> or any special key.
local function read_char()
  local ok, char = pcall(vim.fn.getcharstr)
  if not ok or char == escape or char:sub(1, 1) == special_key_prefix then
    return nil
  end
  return char
end

-- After an operator (d, c, y…), returning without moving would still run it
-- on an empty motion; `c` would enter insert mode. Abort the operator instead.
local function cancel()
  if vim.fn.mode(1):sub(1, 2) == "no" then
    vim.api.nvim_feedkeys(vim.keycode("<C-\\><C-n><Esc>"), "nx", false)
  end
end

-- Very nomagic, so every typed character is matched literally.
-- Case follows 'ignorecase' and 'smartcase', like a normal search.
local function build_pattern(text)
  local ignore_case = vim.o.ignorecase and not (vim.o.smartcase and text:find("%u"))
  local case_flag = ignore_case and "\\c" or "\\C"
  return "\\V" .. case_flag .. vim.fn.escape(text, "\\")
end

-- The screen columns the window shows. Without 'wrap' that is a slice of
-- each line starting at the horizontal scroll position.
local function visible_columns()
  if vim.wo.wrap then
    return 0, math.huge
  end
  local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
  local text_width = info.width - info.textoff
  local first = vim.fn.winsaveview().leftcol
  return first, first + text_width - 1
end

-- All matches the user can see, closest to the cursor on screen first.
-- Each match is { line, col, distance } with a 1-based line and 0-based byte column.
local function find_matches(pattern)
  local cursor = vim.api.nvim_win_get_cursor(0)
  local cursor_screen_col = vim.fn.virtcol(".") - 1
  local first_col, last_col = visible_columns()
  local first_line = vim.fn.line("w0")
  local last_line = vim.fn.line("w$")
  local lines = vim.api.nvim_buf_get_lines(0, first_line - 1, last_line, false)

  local matches = {}
  for index, text in ipairs(lines) do
    local line = first_line + index - 1
    if vim.fn.foldclosed(line) == -1 then
      local col = vim.fn.match(text, pattern)
      while col >= 0 do
        local screen_col = vim.fn.strdisplaywidth(text:sub(1, col))
        local is_cursor = line == cursor[1] and col == cursor[2]
        local is_visible = screen_col >= first_col and screen_col <= last_col
        if is_visible and not is_cursor then
          local distance = math.abs(line - cursor[1]) * 1000 + math.abs(screen_col - cursor_screen_col)
          table.insert(matches, { line, col, distance = distance })
        end
        col = vim.fn.match(text, pattern, col + 1)
      end
    end
  end

  table.sort(matches, function(a, b)
    return a.distance < b.distance
  end)
  return matches
end

local function show_labels(matches)
  local labelled = {}
  for index = 1, math.min(#matches, #labels) do
    local label = labels:sub(index, index)
    local match = matches[index]
    labelled[label] = { match[1], match[2] }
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
    return cancel()
  end
  local second = read_char()
  if not second then
    return cancel()
  end

  local matches = find_matches(build_pattern(first .. second))
  if #matches == 0 then
    vim.notify("No match for " .. first .. second, vim.log.levels.INFO)
    return cancel()
  end
  if #matches > #labels then
    local message = ("Only the %d closest of %d matches have labels"):format(#labels, #matches)
    vim.notify(message, vim.log.levels.INFO)
  end

  local labelled = show_labels(matches)
  local label = read_char()
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)

  local target = label and labelled[label]
  if not target then
    return cancel()
  end

  vim.cmd("normal! m'") -- so <C-o> jumps back
  vim.api.nvim_win_set_cursor(0, target)
end

return M
