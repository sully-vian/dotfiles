-- Shows the `git blame` of the line under the cursor.

local M = {}

function M.blame()
    local line = vim.fn.line(".")
    local file = vim.api.nvim_buf_get_name(0)
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    if vim.bo.eol or vim.bo.fixeol then
        table.insert(lines, "") -- the saved file ends with a newline, so stdin should too
    end
    local dir = vim.fs.dirname(file)
    local out = vim.fn.systemlist({ "git-blame-md", dir, tostring(line), file }, lines)
    if vim.v.shell_error ~= 0 then
        vim.notify(table.concat(out, "\n"), vim.log.levels.WARN)
        return
    end
    vim.lsp.util.open_floating_preview(out, "markdown", { focus_id = "git_blame" })
end

return M
