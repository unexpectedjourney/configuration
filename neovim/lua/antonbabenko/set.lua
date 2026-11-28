local indent, width = 4, 80

vim.opt.expandtab = true                           -- Use spaces instead of tabs
vim.opt.shiftwidth = indent                        -- Size of an indent
vim.opt.smartindent = true                         -- Insert indents automatically
vim.opt.tabstop = indent                           -- Number of spaces tabs count for
vim.opt.softtabstop = indent                       -- Number of spaces tabs count for
vim.opt.textwidth = width                          -- Maximum width of text
vim.opt.completeopt = 'menuone,noinsert,noselect'  -- Completion options (for deoplete)
vim.opt.hidden = true                              -- Enable modified buffers in background
vim.opt.ignorecase = true                          -- Ignore case
vim.opt.joinspaces = false                         -- No double spaces with join after a dot
vim.opt.scrolloff = 4                              -- Lines of context
vim.opt.shiftround = true                          -- Round indent
vim.opt.sidescrolloff = 8                          -- Columns of context
vim.opt.smartcase = true                           -- Don't ignore case with capitals
vim.opt.splitbelow = true                          -- Put new windows below current
vim.opt.splitright = true                          -- Put new windows right of current
vim.opt.wildmode = 'list:longest'                  -- Command-line completion mode
vim.opt.termguicolors = true
vim.opt.colorcolumn = tostring(width)              -- Line length marker
vim.opt.cursorline = true                          -- Highlight cursor line
vim.opt.list = true                                -- Show some invisible characters (tabs...)
vim.opt.number = true                              -- Print line number
vim.opt.relativenumber = true                      -- Relative line numbers
vim.opt.signcolumn = 'yes'                         -- Show sign column
vim.opt.wrap = false                               -- Disable line wrap
vim.opt.swapfile = false
vim.opt.backup = false

-- Black hole deletes: d/D/x/c never overwrite the yank register
for _, mode in ipairs({ 'n', 'v', 'x' }) do
    for _, key in ipairs({ 'd', 'D', 'x', 'c', 'C' }) do
        vim.keymap.set(mode, key, '"_' .. key)
    end
end


-- Clipboard: built-in OSC52 (copy works over SSH/tmux); paste from the
-- unnamed register to avoid terminals that block OSC52 reads.
local osc52 = require('vim.ui.clipboard.osc52')
local function paste()
    return { vim.fn.split(vim.fn.getreg(''), '\n'), vim.fn.getregtype('') }
end
vim.g.clipboard = {
    name = 'osc52',
    copy = { ['+'] = osc52.copy('+'), ['*'] = osc52.copy('*') },
    paste = { ['+'] = paste, ['*'] = paste },
}
vim.keymap.set('n', '<leader>c', '"+y')
vim.keymap.set('n', '<leader>cc', '"+yy')
vim.keymap.set('v', '<leader>c', '"+y')
