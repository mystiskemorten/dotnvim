-- Jump to any visible spot with `s` and a label, current window only.
--
-- Inspired by flash.nvim (https://github.com/folke/flash.nvim, Apache-2.0).
-- Written from scratch; no flash.nvim code is copied.
--
-- Press s and start typing. After the first character every visible match is
-- highlighted and gets a label right after it. Keep typing to narrow the
-- matches, or press a label to jump there. Letters that could continue a match
-- are never used as labels, so typing more never jumps by accident.
-- <CR> jumps to the next match after the cursor, <BS> deletes a character,
-- <Esc> cancels.
--
-- Works in normal, visual and operator-pending mode (e.g. `ds` + target).
-- Known limit: `.` after `ds…` asks for a new target instead of repeating.

local M = {}

local namespace = vim.api.nvim_create_namespace("jump")
local lowercase_labels = "asdfghjklqwertyuiopzxcvbnm"
local labels = vim.split(lowercase_labels .. lowercase_labels:upper(), "")

local ESCAPE = vim.keycode("<Esc>")
local BACKSPACE = vim.keycode("<BS>")
local CTRL_H = vim.keycode("<C-h>")
local ENTER = vim.keycode("<CR>")
local SPECIAL_KEY_PREFIX = "\128" -- getcharstr() starts arrows, mouse etc. with this byte

-- Returns the typed key: a character, "backspace", "enter", or nil when the
-- user cancelled with <Esc>, <C-c> or another special key.
local function read_key()
  local ok, key = pcall(vim.fn.getcharstr)
  if not ok or key == ESCAPE then
    return nil
  end
  if key == BACKSPACE or key == CTRL_H then
    return "backspace"
  end
  if key == ENTER then
    return "enter"
  end
  if key:sub(1, 1) == SPECIAL_KEY_PREFIX then
    return nil
  end
  return key
end

-- After an operator (d, c, y…), returning without moving would still run it
-- on an empty motion; `c` would enter insert mode. Abort the operator instead.
local function cancel()
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)
  if vim.fn.mode(1):sub(1, 2) == "no" then
    vim.api.nvim_feedkeys(vim.keycode("<C-\\><C-n><Esc>"), "nx", false)
  end
end

local function go_to(match)
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)
  vim.cmd("normal! m'") -- so <C-o> jumps back
  vim.api.nvim_win_set_cursor(0, { match.line, match.col })
end

-- Very nomagic, so every typed character is matched literally.
-- Case follows 'ignorecase' and 'smartcase', like a normal search.
local function build_pattern(text)
  local ignore_case = vim.o.ignorecase and not (vim.o.smartcase and text:find("%u"))
  local case_flag = ignore_case and "\\c" or "\\C"
  return "\\V" .. case_flag .. vim.fn.escape(text, "\\"), ignore_case
end

-- The screen columns the window shows. Without 'wrap' that is a slice of
-- each line starting at the horizontal scroll position.
local function visible_columns()
  if vim.wo.wrap then
    return 0, math.huge
  end
  local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
  local first = vim.fn.winsaveview().leftcol
  return first, first + info.width - info.textoff - 1
end

-- All matches the user can see, closest to the cursor on screen first.
-- line is 1-based, col and end_col are 0-based byte columns, next_char is
-- the character right after the match ("" at the end of the line).
local function find_matches(pattern)
  local cursor = vim.api.nvim_win_get_cursor(0)
  local cursor_screen_col = vim.fn.virtcol(".") - 1
  local first_col, last_col = visible_columns()
  local first_line = vim.fn.line("w0")
  local lines = vim.api.nvim_buf_get_lines(0, first_line - 1, vim.fn.line("w$"), false)

  local matches = {}
  for index, text in ipairs(lines) do
    local line = first_line + index - 1
    if vim.fn.foldclosed(line) == -1 then
      local found = vim.fn.matchstrpos(text, pattern)
      while found[2] >= 0 do
        local col, end_col = found[2], found[3]
        local screen_col = vim.fn.strdisplaywidth(text:sub(1, col))
        local is_cursor = line == cursor[1] and col == cursor[2]
        local is_visible = screen_col >= first_col and screen_col <= last_col
        if is_visible and not is_cursor then
          table.insert(matches, {
            line = line,
            col = col,
            end_col = end_col,
            next_char = vim.fn.strcharpart(text:sub(end_col + 1), 0, 1),
            distance = math.abs(line - cursor[1]) * 1000 + math.abs(screen_col - cursor_screen_col),
          })
        end
        found = vim.fn.matchstrpos(text, pattern, col + 1)
      end
    end
  end

  table.sort(matches, function(a, b)
    return a.distance < b.distance
  end)
  return matches
end

-- Labels that can't be confused with typing one more character.
local function free_labels(matches, ignore_case)
  local next_chars = {}
  for _, match in ipairs(matches) do
    local char = ignore_case and match.next_char:lower() or match.next_char
    next_chars[char] = true
  end
  return vim.tbl_filter(function(label)
    local char = ignore_case and label:lower() or label
    return not next_chars[char]
  end, labels)
end

local function position_key(match)
  return match.line .. ":" .. match.col
end

-- Gives the closest matches a label. A match keeps the label it had before
-- the last keystroke when that label is still free, so labels don't move
-- around while you type. Returns label -> match.
local function assign_labels(matches, available, previous)
  local is_available = {}
  for _, label in ipairs(available) do
    is_available[label] = true
  end

  local labelled = {}
  for _, match in ipairs(matches) do
    local label = previous[position_key(match)]
    if label and is_available[label] then
      match.label = label
      labelled[label] = match
      is_available[label] = nil
    end
  end

  local remaining = vim.tbl_filter(function(label)
    return is_available[label]
  end, available)
  for _, match in ipairs(matches) do
    if #remaining == 0 then
      break
    end
    if not match.label then
      match.label = table.remove(remaining, 1)
      labelled[match.label] = match
    end
  end
  return labelled
end

-- The first match after the cursor, wrapping to the top. <CR> jumps here.
local function next_match(matches)
  local cursor = vim.api.nvim_win_get_cursor(0)
  local after, first
  for _, match in ipairs(matches) do
    local is_after = match.line > cursor[1] or (match.line == cursor[1] and match.col > cursor[2])
    local is_before = function(other)
      return not other or match.line < other.line or (match.line == other.line and match.col < other.col)
    end
    if is_after and is_before(after) then
      after = match
    end
    if is_before(first) then
      first = match
    end
  end
  return after or first
end

local function draw(matches, target)
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)
  for _, match in ipairs(matches) do
    vim.api.nvim_buf_set_extmark(0, namespace, match.line - 1, match.col, {
      end_col = match.end_col,
      hl_group = match == target and "JumpCurrent" or "JumpMatch",
      priority = 5000,
    })
    if match.label then
      vim.api.nvim_buf_set_extmark(0, namespace, match.line - 1, match.end_col, {
        virt_text = { { match.label, "JumpLabel" } },
        virt_text_pos = "overlay",
        hl_mode = "replace",
        priority = 5001,
      })
    end
  end
  vim.cmd.redraw()
end

-- Set on every jump, since :colorscheme clears highlight groups.
-- The label uses the colorscheme's FlashLabel group when it has one (rose-pine
-- does), so it stands out from the IncSearch match.
local function set_highlights()
  local has_flash_label = next(vim.api.nvim_get_hl(0, { name = "FlashLabel" })) ~= nil
  vim.api.nvim_set_hl(0, "JumpMatch", { link = "Search", default = true })
  vim.api.nvim_set_hl(0, "JumpCurrent", { link = "IncSearch", default = true })
  vim.api.nvim_set_hl(0, "JumpLabel", { link = has_flash_label and "FlashLabel" or "Substitute", default = true })
end

function M.jump()
  set_highlights()
  local typed = ""
  local matches = {}
  local labelled = {}
  local previous = {}

  while true do
    local key = read_key()
    if key == nil then
      return cancel()
    end
    if key == "enter" then
      local target = next_match(matches)
      if not target then
        return cancel()
      end
      return go_to(target)
    end
    if labelled[key] then
      return go_to(labelled[key])
    end

    if key == "backspace" then
      typed = vim.fn.strcharpart(typed, 0, vim.fn.strchars(typed) - 1)
    else
      typed = typed .. key
    end

    if typed == "" then
      matches, labelled, previous = {}, {}, {}
      vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)
      vim.cmd.redraw()
    else
      local pattern, ignore_case = build_pattern(typed)
      matches = find_matches(pattern)
      if #matches == 0 then
        vim.notify("No match for " .. typed, vim.log.levels.INFO)
        return cancel()
      end
      labelled = assign_labels(matches, free_labels(matches, ignore_case), previous)
      previous = {}
      for label, match in pairs(labelled) do
        previous[position_key(match)] = label
      end
      draw(matches, next_match(matches))
    end
  end
end

return M
