# Inventory: what the LazyVim config uses today

Source: `~/.config/nvim` (LazyVim 16.0.3, Neovim 0.12.7), read 2026-12-13.

Mark each **?** row as `keep` or `drop`. Rows marked keep/drop are my suggestion; overrule freely.

## Decisions to make first

| Decision | Suggestion | Why |
| --- | --- | --- |
| Plugin manager | **Decided: `vim.pack`** | Built into 0.12, lockfile included. |
| Plugin updates | **Decided: manual**, lockfile in git | No automatic update checker. |
| Clipboard | **Decided: as today** | `clipboard=unnamedplus` (empty over SSH) and the `<leader>y` maps both kept. |
| Folder name | **Decided: `~/.config/notlazyvim`** (working title) | Run with `NVIM_APPNAME=notlazyvim nvim`. |

## Plugins you added yourself (keep all, port as-is)

| Plugin | Notes |
| --- | --- |
| oil.nvim | Explorer on `-` and `<leader>e`, float, hidden files |
| 99 (ThePrimeagen) | `<leader>9s/9x/9v`, Claude provider. Model is pinned to `claude-sonnet-4-5`: consider updating |
| nvim-jdtls | Minimal: root = `pom.xml`, no DAP. Needs a small `ftplugin/java.lua` without LazyVim's wrapper |
| lualine.nvim | Custom separators, location/progress, rose-pine-dawn theme |
| snacks.nvim picker | `vertical_fullscreen` layout, `root = false` |
| gitsigns.nvim | Your branch-base diff: `<leader>gm` diff against base, **`<leader>gM`** pick and remember base (moved from `<leader>gB`) |

## Colorschemes

| Plugin | ? |
| --- | --- |
| rose-pine (active, `background=light`) | keep |
| gruvbox.nvim | drop |
| gruvbox-materiar (+ custom lualine theme) | drop |
| kanso.nvim | drop |
| brygga.nvim | keep, claude code integration |

## Plugins LazyVim brings in

| Plugin | What it gives you | ? |
| --- | --- | --- |
| blink.cmp + friendly-snippets | Completion menu, snippets | keep (built-in completion is rougher) |
| conform.nvim | Format on save, `<leader>cf`, prettier | keep |
| nvim-lspconfig | Server definitions for `vim.lsp.enable()` | keep |
| mason.nvim | Installs LSP servers/formatters | keep |
| mason-lspconfig.nvim | Auto-enables mason-installed servers | drop (call `vim.lsp.enable` yourself) |
| nvim-treesitter | Highlighting, parsers | keep |
| nvim-treesitter-textobjects | `]f` `[f` `]c` jumps, `af`/`if` objects | drop |
| nvim-ts-autotag | Auto close/rename HTML/Svelte tags | drop |
| ts-comments.nvim | Correct `gc` comments in tsx/svelte | drop (plain `gc` is built in) |
| lazydev.nvim | Lua LSP knows the Neovim API | keep |
| which-key.nvim | Popup of keymaps after `<leader>` | keep |
| flash.nvim | `s` jump-to-label, `S` treesitter select | replace, i think i
found a 40 line lua on reddit that does what s does, thats the only thing i need |
| mini.ai | Extra text objects (`a(`, `iq`, `af`...) | drop |
| mini.pairs | Auto-insert closing brackets/quotes | drop |
| mini.surround | `gsa` / `gsd` / `gsr` surround (extra you chose) | drop |
| mini.icons / nvim-web-devicons | Icons | keep one (mini.icons) |
| noice.nvim + nui.nvim | Floating cmdline/messages; makes `cmdheight=0` usable | keep, for now (0.12's experimental built-in message UI could replace it) |
| harpoon (extra you chose) | Add with `<leader>H`, menu `<leader>h`, jump `<leader>1-9` | drop, if its possible to map <leader>1-9 to my items in my quicklist |
| inc-rename.nvim | Live preview of LSP rename | drop (plain `vim.lsp.buf.rename` works) |
| grug-far.nvim | `<leader>sr` project-wide search/replace | drop (you also have your own `<leader>r*` maps) |
| trouble.nvim | `<leader>xx` diagnostics/quickfix list | drop |
| todo-comments.nvim | Highlight TODO/FIXME, `]t`, `<leader>st` | drop |
| persistence.nvim | Restore session, `<leader>qs` | drop |
| nvim-lint | Linters (markdownlint for markdown) | keep |
| render-markdown.nvim | Pretty markdown in the buffer | keep |
| markdown-preview.nvim | Browser preview | drop |
| SchemaStore.nvim | JSON/YAML schemas for jsonls/yamlls | keep if you keep json/yaml |
| venv-selector.nvim | Pick Python venv | drop |
| plenary.nvim | Library needed by harpoon/99 | keep or drop depending on harpoon (dependency) |

### Which snacks.nvim modules do you use?

| Module | Keymap in LazyVim | ? |
| --- | --- | --- |
| picker | `<leader><space>`, `<leader>ff`, `<leader>sg`, `<leader>-` (yours), `gd`/`gr` | keep |
| lazygit | `<leader>gg` | drop |
| terminal | `<C-/>`, `<leader>ft` | drop |
| notifier | Notification popups | drop |
| git browse | **Decided: keep.** `<leader>gB` open in browser, `<leader>gY` copy link | keep |
| blame line | `<leader>gb` | keep |
| bufdelete | `<leader>bd` | keep |
| words | Highlight references under cursor, `]]` | keep |
| indent / scope | Indent guides | dont know what it is, but i think probably keep |
| explorer (extra) | `<leader>fe` | drop (you use oil) |
| toggles | `<leader>u*` (wrap, spell, diagnostics...) | keep, love it! |

## Languages and LSP servers

| Language | Server(s) | ? |
| --- | --- | --- |
| Java | jdtls | keep |
| Lua | lua_ls | keep |
| GraphQL | graphql + your graphitron-lsp | keep |
| TypeScript | vtsls / tsc extra | keep |
| Svelte | svelte | drop |
| Go | gopls | keep |
| Python | pyright/basedpyright + ruff | keep |
| JSON / YAML / TOML | jsonls, yamlls, taplo | keep |
| Markdown | marksman | keep |
| Docker | dockerls, docker-compose | keep |
| Fish | fish_lsp | keep |
| Bicep | bicep | drop |
| dotfiles (`util.dot` extra) | bashls, hyprlang filetypes | keep |

Note: `lsp.lua` configures a server named `lua`; the real name is `lua_ls`, so that entry does nothing today.

## LazyVim defaults you may rely on without knowing

Mark the ones you'd miss.

**Keymaps**

would miss- `<C-h/j/k/l>` window moves, `<C-arrows>` resize

- `<A-j>` / `<A-k>` move lines
- `H` / `L` previous/next buffer, `<leader>bd` delete buffer
would miss - `<C-s>` save, `<Esc>` clears search highlight
would miss - `[d` `]d` `[e` `]e` diagnostics, `<leader>cd` line diagnostic
would miss - LSP: `gd`, `gr`, `gI`, `K`, `<leader>ca`, `<leader>cr` (several are now Neovim defaults: `grn`, `gra`, `grr`, `K`)
would miss- `[q` `]q` quickfix, `<leader>xq` quickfix list
would miss- `<leader>qq` quit all, `<leader>l` Lazy

**Autocmds**

would miss- Highlight on yank

would miss- Jump to last position when reopening a file
would miss- `q` closes help/qf/man windows
would miss- Reload file when changed outside (`checktime`)

- Equalize splits on resize
- Create missing parent dirs on save
would miss- Wrap + spell in markdown/gitcommit

**Options** (from LazyVim's `options.lua`)

would miss- `relativenumber`, `signcolumn=yes`, `scrolloff=4`, `smartindent`, `expandtab`, `shiftwidth=2`

- `clipboard=unnamedplus` (decided: keep)
would miss- `undofile`, `ignorecase` + `smartcase`, `splitright` + `splitbelow`
would miss- `laststatus=3` (one global statusline), `conceallevel=2`
dont know, guess not- Root detection: LazyVim finds the project root (git/LSP) for pickers. You turned it off for the picker.

## Your own config to port unchanged

- `options.lua`: light background, `textwidth=80`, `colorcolumn=+1`, `cmdheight=0`

- `keymaps.lua`: all of it; replace `LazyVim.pick("live_grep")` with `Snacks.picker.grep`
- `autocmds.lua`: NOTES.md without diagnostics, `nb,en` spell, gopass safety

## Decisions after marking (2026-12-13)

- Unmarked LazyVim defaults are dropped: `<A-j>`/`<A-k>` move lines, `H`/`L` buffers, equalize splits on resize, create parent dirs on save.
- `<leader>l` runs `vim.pack.update()` (review pending updates before they apply).
- Picker keymaps: a short set only (files, grep, buffers, recent, help, keymaps, diagnostics, LSP symbols, resume). Add more when missed.
- plenary.nvim dropped (only harpoon needed it).
- TypeScript uses the `tsc` server; Python uses pyright + ruff.
- flash.nvim dropped. Own `s` jump (~50 lines, `lua/jump.lua`): press `s`, type 2 characters, press a letter label to jump. Current window only, works in normal, visual and operator-pending mode (`ds`, `ys`...), follows `ignorecase`/`smartcase`. The Reddit "label the search with numbers" snippet was rejected: different workflow, more keys, `<c-j>` clashes with window moves.
- Harpoon dropped. `<leader>1`-`<leader>9` jump to quickfix entry N (`:cc N`), only while the quickfix window is open. No add-to-list keymap; the list comes from grep/picker as usual.

### Still open

Nothing open.


## Status (2026-12-13)

Base config built and checked headless: plugins install, no startup errors,
treesitter and LSP attach in Lua, Java (jdtls in fs-plattform) and TypeScript
(tsc in fs-admin), `s` jump and quickfix `<leader>1-9` tested.

Pinned Mason tools (in `lua/plugins/mason.lua`):
- gopls v0.23.0: newer versions need Go 1.27, the machine has 1.26. Unpin after upgrading Go.
- jdtls v1.63.0: the registry's current snapshot link returned 404. Unpin when it's fixed.

Not ported from LazyVim (add if missed):
- treesitter folding
- snacks statuscolumn, input, notifier, bigfile

## Fable review fixes and review workflow (2026-12-13)

- Fixed all 13 findings from the Fable review (filetype detection order, NOTES.md
  disabling diagnostics everywhere, jump labels off-screen, `c` + cancelled `s`
  entering insert, `q` in man pages, treesitter indent without indent queries,
  Norwegian spell file, jdtls on non-file buffers, silent Mason/git failures,
  deprecated diagnostic float, docker compose and dotfile filetypes).
- 99 moved from `<leader>9*` to `<leader>a*`, so `<leader>9` is quickfix entry 9.
- Known limit: `.` after `ds…` asks for a new target instead of repeating.
- Added back for code review: `<leader>gs` git status, `<leader>gd` diff hunks,
  `<leader>gD` diff against origin, `<leader>gb` git log for line (as LazyVim),
  and all LazyVim gitsigns keymaps (`]h` `[h` `]H` `[H`, `<leader>gh*`, `ih`).

## Review workflow changes (2026-12-13)

- Review base (`lua/review.lua`): the branch saved with `<leader>gM`, otherwise
  `origin/HEAD`. Kept from the old `gm`: a branch made from a feature branch is
  reviewed against that feature branch.
- `<leader>gD` lists all changes since the review base (committed or not) and
  points gitsigns at the same merge-base, so `<leader>gm` is rarely needed.
  `<leader>gm` still applies the base without the picker. `<leader>gr` sets
  gitsigns back to the index.
- `<leader>ghd`: side-by-side diff of the file against the review base.
- Added nvim-treesitter-context (toggle `<leader>ut`).
- brygga: `<leader>as` sends the file, or the visual selection, to Claude.
- Dropped 99 (unused) and render-markdown (try without; add back if missed).

## Feedback after first try (2026-12-13)

- Smooth scrolling back on (snacks scroll, as in LazyVim).
- `s` rewritten closer to flash.nvim (read from its source): any number of
  characters, labels after the first one placed right after each match,
  letters that could continue a match are never labels, upper case labels too,
  labels stay put while typing, `<CR>` jumps to the next match, `<BS>` works.
  Not copied on purpose: dimming, other windows, f/t char mode, S/r/R.
