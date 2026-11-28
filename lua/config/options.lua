local o = vim.opt
-- Hybrid line numbers: the current line shows its absolute number, every other line its distance from the cursor
-- (so `5dd`, `12yy`, `d7j`, `>3k` can be read off the gutter).
o.number, o.relativenumber = true, true
-- `number` / `relativenumber` are window options. A terminal turns them off for its window, and the next file
-- shown in that window would inherit that. Decide per buffer instead, every time a buffer enters a window:
-- files get both, terminals and tool windows (file tree, quickfix, pickers, ...) keep what they set themselves.
vim.api.nvim_create_autocmd({ "BufWinEnter", "BufEnter", "TermOpen" }, {
  callback = function(ev)
    local bt = vim.bo[ev.buf].buftype
    if bt == "terminal" then
      vim.wo.number, vim.wo.relativenumber = false, false
    elseif bt == "" and vim.bo[ev.buf].filetype ~= "NvimTree" then
      vim.wo.number, vim.wo.relativenumber = true, true
    end
  end,
})
o.signcolumn = "yes"
o.cursorline = true
o.termguicolors = true
o.mouse = "a"
o.clipboard = "unnamedplus"
o.undofile = true
o.ignorecase, o.smartcase = true, true
o.scrolloff = 8
o.splitright, o.splitbelow = true, true
o.updatetime = 250
o.completeopt = { "menu", "menuone", "noselect" }
-- Defaults: 4 spaces, no tabs, 150-column ruler. Projects can override (e.g. vim.opt.shiftwidth = 2).
o.expandtab, o.shiftwidth, o.tabstop, o.softtabstop = true, 4, 4, 4
o.colorcolumn = "150"
o.exrc = true -- allow trusted project-local .nvim.lua

-- clangd config files are YAML
vim.filetype.add({
  filename = { [".clangd"] = "yaml", [".clang-format"] = "yaml" },
  pattern = { ["CMakePresets%.json"] = "jsonc" },
})
vim.api.nvim_create_autocmd("TextYankPost", { callback = function() vim.hl.on_yank() end })

-- Set to true after installing a Nerd Font in your *terminal* (e.g. JetBrainsMono Nerd Font)
-- and selecting it in the terminal's font settings. Enables file/folder icons.
vim.g.have_nerd_font = true

-- Remote/headless machines have no system clipboard tool: copy through the terminal with OSC 52 so `y` reaches the Mac clipboard.
-- (Needs a terminal that supports OSC 52, e.g. iTerm2 with "Applications in terminal may access clipboard".)
local has_provider = vim.fn.executable("xclip") == 1 or vim.fn.executable("xsel") == 1
  or vim.fn.executable("wl-copy") == 1
if not has_provider then
  local osc52 = require("vim.ui.clipboard.osc52")
  local function paste() return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") } end
  vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
end
