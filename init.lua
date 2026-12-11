require('config.DestNgxVim')

-- require('utils.globals')
require('utils.functions')

require('config.options')
require('config.lazy')
require('config.keymappings')
require('config.autocmds')
require('config.lsp')

-- require('lsp.config')
-- require('lsp.setup')
-- require('lsp.functions')
require('internal.cursorword')
require('internal.worktree').setup()
require('internal.home').setup()
require('internal.external_open').setup()
