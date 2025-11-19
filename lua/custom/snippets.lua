-- Load snippets from vscode format
local code = require "luasnip.loaders.from_vscode"
code.lazy_load { paths = { vim.fn.stdpath "config" .. "/snippets" } }

