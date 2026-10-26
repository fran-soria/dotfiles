-- Fast load for require()-heavy configs.
vim.loader.enable()

-- Set <space> as the leader key
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- oil.nvim replaces netrw as the directory handler
vim.g.loaded_netrwPlugin = 1

-- [[ Basic options ]]
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.inccommand = 'split'
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.confirm = true -- prompt instead of failing on :q with unsaved changes

-- Reload a file modified outside the editor
vim.opt.autoread = true

-- [[ Basic keymaps ]]
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix (location) list' })
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Split navigation
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })


-- [[ Basic autocommands ]]
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('config-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Restore cursor position when reopening a file
vim.api.nvim_create_autocmd('BufReadPost', {
  desc = 'Restore last cursor position',
  group = vim.api.nvim_create_augroup('config-restore-cursor', { clear = true }),
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- [[ Plugins: vim.pack (built-in, Neovim 0.12+) ]]
-- Single vim.pack.add() call: everything loads at startup, no lazy loading.
-- Predictable over clever. See :h vim.pack
vim.pack.add({
  'https://github.com/tpope/vim-sleuth', -- detect tabstop/shiftwidth automatically
  'https://github.com/lewis6991/gitsigns.nvim', -- git gutter signs
  'https://github.com/folke/which-key.nvim', -- pending keybind hints
  'https://github.com/folke/snacks.nvim', -- picker (replaces telescope)
  'https://github.com/echasnovski/mini.nvim', -- ai/surround/pairs/statusline in one plugin
  'https://github.com/axkirillov/unified.nvim', -- inline unified git diffs
  'https://github.com/stevearc/oil.nvim', -- file explorer: edit directories like buffers
  { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' }, -- colorscheme (linux)
  'https://github.com/ellisonleao/gruvbox.nvim', -- colorscheme (macOS)
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' }, -- parser installer (highlighting is built into nvim)
  { src = 'https://github.com/Saghen/blink.cmp', version = vim.version.range('1.*') }, -- autocomplete
})

-- Drop plugins that are installed but no longer in the spec above (telescope, plenary, ...).
local stale = vim.iter(vim.pack.get())
  :filter(function(p) return not p.active end)
  :map(function(p) return p.spec.name end)
  :totable()
if #stale > 0 then
  vim.pack.del(stale)
end

-- [[ oil.nvim ]]
require('oil').setup({
  default_file_explorer = true,
  skip_confirm_for_simple_edits = true,
  view_options = { show_hidden = true },
})
vim.keymap.set('n', '<leader>e', '<cmd>Oil<CR>', { desc = '[E]xplore files (oil)' })
vim.keymap.set('n', '-', '<cmd>Oil<CR>', { desc = 'Open parent directory (oil)' })

-- [[ gitsigns ]]
require('gitsigns').setup({
  signs = {
    add = { text = '+' },
    change = { text = '~' },
    delete = { text = '_' },
    topdelete = { text = '‾' },
    changedelete = { text = '~' },
  },
})

local gs = require('gitsigns')
vim.keymap.set('n', '<leader>hp', gs.preview_hunk, { desc = 'Git [H]unk [P]review' })
vim.keymap.set('n', '<leader>hs', gs.stage_hunk, { desc = 'Git [H]unk [S]tage/unstage' })
vim.keymap.set('n', '<leader>hr', gs.reset_hunk, { desc = 'Git [H]unk [R]eset' })
vim.keymap.set('n', '<leader>hb', gs.blame_line, { desc = 'Git [H]unk [B]lame line' })

-- [[ unified.nvim ]]
require('unified').setup()
-- From an oil buffer, close oil first (back to the file you came from) so its window
-- doesn't stay open next to unified's tree.
local function from_file(fn)
  return function()
    if vim.bo.filetype == 'oil' then
      require('oil').close()
    end
    fn()
  end
end
vim.keymap.set('n', '<leader>ud', from_file(require('unified').toggle), { desc = '[U]nified [D]iff toggle' })
vim.keymap.set('n', '<leader>uc', from_file(require('unified').pick_commit), { desc = '[U]nified [C]ommit picker' })
vim.keymap.set('n', '<leader>sc', from_file(function() vim.cmd('Unified -s HEAD') end), { desc = '[S]earch [C]hanged files (unified + snacks)' })
vim.keymap.set('n', ']h', function() require('unified.navigation').next_hunk() end, { desc = 'Next hunk' })
vim.keymap.set('n', '[h', function() require('unified.navigation').previous_hunk() end, { desc = 'Previous hunk' })
vim.keymap.set('n', '<leader>us', require('unified.hunk_actions').stage_hunk, { desc = '[U]nified [S]tage hunk' })
vim.keymap.set('n', '<leader>uu', require('unified.hunk_actions').unstage_hunk, { desc = '[U]nified [U]nstage hunk' })
vim.keymap.set('n', '<leader>ur', require('unified.hunk_actions').revert_hunk, { desc = '[U]nified [R]evert hunk' })

-- [[ which-key ]]
require('which-key').setup({
  delay = 0,
  spec = {
    { '<leader>c', group = '[C]ode', mode = { 'n', 'x' } },
    { '<leader>s', group = '[S]earch' },
    { '<leader>t', group = '[T]oggle' },
    { '<leader>g', group = '[G]it', mode = { 'n', 'v' } },
    { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
    { '<leader>u', group = '[U]nified diff' },
  },
})

-- [[ snacks.nvim (picker only) ]]
require('snacks').setup({
  picker = { enabled = true },
  bigfile = { enabled = true }, -- disable heavy features on huge files
  quickfile = { enabled = true }, -- render files before plugins finish loading
  words = { enabled = true }, -- LSP reference highlight (jump keys mapped below)
  rename = { enabled = true }, -- LSP-aware file rename
  gitbrowse = { enabled = true }, -- open file/line on GitHub/GitLab
  bufdelete = { enabled = true }, -- delete buffer without breaking window layout
})
local picker = Snacks.picker
vim.keymap.set('n', '<leader>sh', function() picker.help() end, { desc = '[S]earch [H]elp' })
vim.keymap.set('n', '<leader>sk', function() picker.keymaps() end, { desc = '[S]earch [K]eymaps' })
vim.keymap.set('n', '<leader>sf', function() picker.files() end, { desc = '[S]earch [F]iles' })
vim.keymap.set('n', '<leader>ss', function() picker.pickers() end, { desc = '[S]earch [S]elect picker' })
vim.keymap.set({ 'n', 'x' }, '<leader>sw', function() picker.grep_word() end, { desc = '[S]earch current [W]ord' })
vim.keymap.set('n', '<leader>sg', function() picker.grep() end, { desc = '[S]earch by [G]rep' })
vim.keymap.set('n', '<leader>sd', function() picker.diagnostics() end, { desc = '[S]earch [D]iagnostics' })
vim.keymap.set('n', '<leader>sr', function() picker.resume() end, { desc = '[S]earch [R]esume' })
vim.keymap.set('n', '<leader>s.', function() picker.recent() end, { desc = '[S]earch Recent Files ("." for repeat)' })
vim.keymap.set('n', '<leader><leader>', function() picker.buffers() end, { desc = '[ ] Find existing buffers' })
vim.keymap.set('n', '<leader>sn', function()
  picker.files({ cwd = vim.fn.stdpath('config') })
end, { desc = '[S]earch [N]eovim files' })

-- snacks QoL
vim.keymap.set('n', ']]', function() Snacks.words.jump(vim.v.count1) end, { desc = 'Next reference' })
vim.keymap.set('n', '[[', function() Snacks.words.jump(-vim.v.count1) end, { desc = 'Previous reference' })
vim.keymap.set('n', '<leader>bd', function() Snacks.bufdelete() end, { desc = '[B]uffer [D]elete' })
vim.keymap.set('n', '<leader>cR', function() Snacks.rename.rename_file() end, { desc = '[C]ode [R]ename file' })
vim.keymap.set({ 'n', 'v' }, '<leader>gB', function() Snacks.gitbrowse() end, { desc = '[G]it [B]rowse' })

-- [[ mini.nvim ]]
require('mini.ai').setup({ n_lines = 500 })
require('mini.surround').setup()
require('mini.pairs').setup()
require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()
require('mini.statusline').setup({ use_icons = vim.g.have_nerd_font })

-- [[ blink.cmp ]]
require('blink.cmp').setup({
  keymap = { preset = 'default' },
  appearance = { nerd_font_variant = vim.g.have_nerd_font and 'mono' or nil },
  completion = {
    documentation = { auto_show = true },
  },
  signature = { enabled = true },
  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
  },
})

-- [[ tree-sitter ]]
-- Neovim ships the highlighter; nvim-treesitter (main) only installs parsers,
-- and needs the `tree-sitter` CLI + a C compiler to build them.
local ts_langs = { 'go', 'gomod', 'gowork', 'gosum', 'proto', 'lua', 'vim', 'vimdoc', 'markdown', 'markdown_inline', 'json', 'yaml', 'bash' }
if vim.fn.executable('tree-sitter') == 1 then
  require('nvim-treesitter').install(ts_langs)
else
  vim.notify('tree-sitter CLI not found: skipping parser install', vim.log.levels.WARN)
end
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('config-treesitter', { clear = true }),
  callback = function(args)
    if pcall(vim.treesitter.start, args.buf) then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- [[ colorscheme ]]
if vim.fn.has('mac') == 1 then
  -- macOS: gruvbox, light/dark follows the system appearance, transparent so
  -- Ghostty's Liquid Glass shows through.
  require('gruvbox').setup({ transparent_mode = true })
  vim.opt.pumblend = 12

  local glass_groups = {
    'Normal', 'NormalNC', 'NormalFloat', 'FloatBorder', 'SignColumn',
    'LineNr', 'FoldColumn', 'WhichKeyFloat', 'MsgArea',
  }
  local function glassify()
    for _, g in ipairs(glass_groups) do
      local hl = vim.api.nvim_get_hl(0, { name = g, link = false })
      hl.bg = nil
      hl.ctermbg = nil
      vim.api.nvim_set_hl(0, g, hl)
    end
  end
  vim.api.nvim_create_autocmd('ColorScheme', { pattern = 'gruvbox', callback = glassify })

  local function set_theme()
    local handle = io.popen('defaults read -g AppleInterfaceStyle 2>/dev/null')
    if handle then
      local result = handle:read('*a')
      handle:close()
      vim.o.background = result:match('Dark') and 'dark' or 'light'
      vim.cmd.colorscheme('gruvbox')
    end
  end

  set_theme()
  vim.api.nvim_create_autocmd('FocusGained', { callback = set_theme })
else
  -- Linux (ThinkPad): Catppuccin Latte with peach as the accent (same as niri/DMS).
  require('catppuccin').setup({
    flavour = 'latte',
    custom_highlights = function(c)
      return {
        Cursor = { fg = c.base, bg = c.peach },
        CursorLineNr = { fg = c.peach, bold = true },
        Search = { fg = c.base, bg = c.peach },
        CurSearch = { fg = c.base, bg = c.red },
        MatchParen = { fg = c.peach, bold = true },
        FloatBorder = { fg = c.peach },
        WinSeparator = { fg = c.peach },
        PmenuSel = { fg = c.base, bg = c.peach },
        Visual = { bg = c.surface1, bold = true },
        MiniStatuslineModeNormal = { fg = c.base, bg = c.peach, bold = true },
      }
    end,
  })
  vim.cmd.colorscheme('catppuccin-latte')
end

-- [[ LSP: native, no lspconfig/mason ]]
-- Install servers yourself: `go install golang.org/x/tools/gopls@latest`
-- and `brew install lua-language-server`.
vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })

-- Only attach to real files: skips diffview://, oil://, etc. (gopls rejects non-file URIs).
local function root_dir(markers)
  return function(bufnr, on_dir)
    if vim.api.nvim_buf_get_name(bufnr):match('^%w[%w+.-]*://') then
      return
    end
    local root = vim.fs.root(bufnr, markers)
    if root then
      on_dir(root)
    end
  end
end

vim.lsp.config('lua_ls', {
  cmd = { 'lua-language-server' },
  filetypes = { 'lua' },
  root_dir = root_dir({ '.luarc.json', '.luarc.jsonc', '.git' }),
  settings = {
    Lua = {
      completion = { callSnippet = 'Replace' },
    },
  },
})

vim.lsp.config('gopls', {
  cmd = { 'gopls' },
  filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' },
  root_dir = root_dir({ 'go.work', 'go.mod', '.git' }),
  settings = {
    gopls = {
      gofumpt = true,
      staticcheck = true,
      usePlaceholders = true,
    },
  },
})

vim.lsp.config('buf_ls', {
  cmd = { 'buf', 'lsp', 'serve' },
  filetypes = { 'proto' },
  root_dir = root_dir({ 'buf.yaml', '.git' }),
})

vim.lsp.enable({ 'lua_ls', 'gopls', 'buf_ls' })

vim.diagnostic.config({
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = vim.diagnostic.severity.ERROR },
  virtual_text = { source = 'if_many', spacing = 2 },
})

-- Organize Go imports, then format, on save. One autocmd so the order is
-- guaranteed. Scoped to gopls so a slow/unrelated client can't stall saves.
vim.api.nvim_create_autocmd('BufWritePre', {
  pattern = '*.go',
  group = vim.api.nvim_create_augroup('go-format-on-save', { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_clients({ bufnr = args.buf, name = 'gopls' })[1]
    if not client then
      return
    end

    local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
    params.context = { only = { 'source.organizeImports' }, diagnostics = {} }
    local res = client:request_sync('textDocument/codeAction', params, 1000, args.buf)
    for _, action in ipairs(res and res.result or {}) do
      if action.edit then
        vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
      end
      if action.command then
        client:exec_cmd(action.command, { bufnr = args.buf })
      end
    end

    vim.lsp.buf.format({ bufnr = args.buf, name = 'gopls', async = false, timeout_ms = 2000 })
  end,
})

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc, mode)
      vim.keymap.set(mode or 'n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    map('gd', function() Snacks.picker.lsp_definitions() end, '[G]oto [D]efinition')
    map('gr', function() Snacks.picker.lsp_references() end, '[G]oto [R]eferences')
    map('gI', function() Snacks.picker.lsp_implementations() end, '[G]oto [I]mplementation')
    map('<leader>D', function() Snacks.picker.lsp_type_definitions() end, 'Type [D]efinition')
    map('<leader>ds', function() Snacks.picker.lsp_symbols() end, '[D]ocument [S]ymbols')
    map('<leader>ws', function() Snacks.picker.lsp_workspace_symbols() end, '[W]orkspace [S]ymbols')
    map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
    map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
    map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then
      return
    end

    if client:supports_method('textDocument/inlayHint') then
      map('<leader>th', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
      end, '[T]oggle Inlay [H]ints')
    end
  end,
})

-- vim: ts=2 sts=2 sw=2 et
