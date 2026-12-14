-- Barebones Neovim config for the VSCode Neovim extension (asvetliakov.vscode-neovim).
--
-- VSCode owns the UI, LSP, completion, fuzzy-finding, git and diagnostics, so this file only carries what VSCode can't
-- do: modal-editing behaviour (options, keymaps, text-object plugins) and a few leader keys that call VSCode commands.
-- Nothing here should draw UI (statusline, colours, listchars, ...) as VSCode never shows it.
--
-- Used via the VSCode setting "vscode-neovim.neovimInitVimPaths.linux" (see settings.json). Plain `nvim` is unaffected.

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local opt = vim.opt
local map = vim.keymap.set

-- [[ Options that affect editing/searching behaviour ]]
opt.ignorecase = true
opt.smartcase = true
opt.textwidth = 120
opt.softtabstop = -1 -- <Tab> in insert mode uses 'shiftwidth'
opt.undofile = true
opt.swapfile = false
opt.timeoutlen = 400

-- [[ Keymaps shared with the main (LazyVim) config ]]
-- Follow visual lines for j/k, keep real-line motion on gj/gk
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = "Up" })
map({ "n", "x" }, "gj", "j", { desc = "Down (real line)" })
map({ "n", "x" }, "gk", "k", { desc = "Up (real line)" })

-- U is easier to reach than <C-R>, and redo is used far more than undo-line
map("n", "U", "<C-R>", { silent = true, desc = "Redo" })
map("n", "<C-R>", "U", { silent = true, desc = "Undo line" })

-- cw includes trailing whitespace unlike dw/yw (:h cw); make it change to end of word only
map("n", "cw", "dwi", { desc = "Change word" })
map("n", "cW", "dWi", { desc = "Change WORD" })

-- Very-magic search
map("n", "/", "/\\v", { desc = "Search (verymagic)" })
map("n", "?", "?\\v", { desc = "Search back (verymagic)" })

-- Replace word under cursor; repeat with . on subsequent matches
map("n", "c*", "*<C-O>cgn", { desc = "Replace word under cursor" })
map("n", "cg*", "g*<C-O>cgn", { desc = "Replace word under cursor (no boundary)" })

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<cr><Esc>", { desc = "Clear hlsearch" })

-- [[ Leader keys that delegate to VSCode (replacing snacks/LSP/which-key) ]]
if vim.g.vscode then
  local vscode = require("vscode")
  local function act(lhs, command, desc, mode)
    map(mode or "n", lhs, function() vscode.action(command) end, { desc = desc })
  end

  act("<leader><space>", "workbench.action.quickOpen", "Find file")
  act("<leader>ff", "workbench.action.quickOpen", "Find file")
  act("<leader>fr", "workbench.action.openRecent", "Recent")
  act("<leader>/", "workbench.action.findInFiles", "Grep")
  act("<leader>sg", "workbench.action.findInFiles", "Grep")
  act("<leader>ss", "workbench.action.gotoSymbol", "Symbols in file")
  act("<leader>sS", "workbench.action.showAllSymbols", "Symbols in workspace")
  act("<leader>e", "workbench.view.explorer", "Explorer")
  act("<leader>:", "workbench.action.showCommands", "Command palette")
  act("<leader>ca", "editor.action.quickFix", "Code action", { "n", "x" })
  act("<leader>cr", "editor.action.rename", "Rename")
  act("<leader>cf", "editor.action.formatDocument", "Format document")
  act("<leader>cf", "editor.action.formatSelection", "Format selection", "x")
  act("<leader>cd", "editor.action.showHover", "Hover")
  act("<leader>xx", "workbench.actions.view.problems", "Problems")
  act("]d", "editor.action.marker.next", "Next diagnostic")
  act("[d", "editor.action.marker.prev", "Prev diagnostic")
  act("]c", "workbench.action.editor.nextChange", "Next change")
  act("[c", "workbench.action.editor.previousChange", "Prev change")
  act("gr", "editor.action.goToReferences", "References")
  act("gI", "editor.action.goToImplementation", "Implementation")
  act("<leader>bd", "workbench.action.closeActiveEditor", "Close buffer")
  -- gc/gcc commenting is already provided by the extension itself
end

-- Copy full file path to clipboard
map("n", "<leader>fy", function()
  local path = vim.fn.expand("%:p")
  vim.fn.setreg("+", path)
  vim.fn.setreg("*", path)
end, { desc = "Copy file path" })

-- [[ Plugins: only text-editing ones ]]
-- Deliberately independent of the main Neovim config: no plugin manager, and plugins are cloned on first run into a
-- directory owned by this file (not ~/.local/share/nvim/lazy). Update with `git -C <dir>/<name> pull`.
local plugin_dir = vim.fn.stdpath("data") .. "/site/pack/vscode/opt"
local function load_plugin(repo)
  local name = repo:match("[^/]+$")
  if not vim.uv.fs_stat(plugin_dir .. "/" .. name) then
    vim.fn.mkdir(plugin_dir, "p")
    local res = vim.system({ "git", "clone", "--depth=1", "https://github.com/" .. repo,
      plugin_dir .. "/" .. name }):wait()
    if res.code ~= 0 then
      vim.notify("nvim-init: failed to clone " .. repo .. "\n" .. (res.stderr or ""), vim.log.levels.WARN)
      return false
    end
  end
  vim.cmd.packadd(name)
  return true
end

-- dial.nvim: <C-a>/<C-x> that also cycle booleans, dates, hex, weekdays, semver, and C-style member access
if load_plugin("monaqa/dial.nvim") then
  local augend = require("dial.augend")
  require("dial.config").augends:register_group({
    default = {
      augend.integer.alias.decimal_int,
      augend.integer.alias.hex,
      augend.date.alias["%Y/%m/%d"],
      augend.date.alias["%Y-%m-%d"],
      augend.constant.alias.bool,
      augend.semver.alias.semver,
      augend.constant.alias.alpha,
      augend.constant.new({ elements = { "True", "False" }, word = true, cyclic = true }),
      augend.constant.new({ elements = { ".", "->", "::" }, word = false, cyclic = true }),
    },
  })
  map("n", "<C-a>", function() return require("dial.map").inc_normal() end, { expr = true, desc = "Increment" })
  map("n", "<C-x>", function() return require("dial.map").dec_normal() end, { expr = true, desc = "Decrement" })
  map("n", "g<C-a>", function() return require("dial.map").inc_gnormal() end, { expr = true, desc = "Increment" })
  map("n", "g<C-x>", function() return require("dial.map").dec_gnormal() end, { expr = true, desc = "Decrement" })
  map("v", "<C-a>", function() return require("dial.map").inc_visual() end, { expr = true, desc = "Increment" })
  map("v", "<C-x>", function() return require("dial.map").dec_visual() end, { expr = true, desc = "Decrement" })
  map("v", "g<C-a>", function() return require("dial.map").inc_gvisual() end, { expr = true, desc = "Increment" })
  map("v", "g<C-x>", function() return require("dial.map").dec_gvisual() end, { expr = true, desc = "Decrement" })
end

-- mini.surround: gsa/gsd/gsr/gsf/gsF/gsh/gsn
if load_plugin("echasnovski/mini.surround") then
  require("mini.surround").setup({
    mappings = {
      add = "gsa", delete = "gsd", find = "gsf", find_left = "gsF",
      highlight = "gsh", replace = "gsr", update_n_lines = "gsn",
    },
  })
end
