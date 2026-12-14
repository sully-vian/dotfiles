---@type vim.lsp.Config
local phpantom = {
    cmd = { "phpantom_lsp" },
    filetypes = { "php" },
    root_markers = { ".phpantom.toml", "composer.json", ".git" },
    init_options = {
        stubs = { path = vim.env.COMPOSER_HOME .. "/vendor/jetbrains/phpstorm-stubs" }
    }
}

vim.lsp.config("phpantom", phpantom)
vim.lsp.enable("phpantom")
