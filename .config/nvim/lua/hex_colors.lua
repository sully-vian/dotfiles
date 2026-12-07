-- Highlights `#rrggbb` hex color codes in every buffer with their own color as
-- background (black or white text for readability). Uses a decoration provider
-- so only the lines being drawn are scanned: cost scales with the window size,
-- not the buffer size, and it stays in sync while typing and scrolling.

local M = {}

local hex_ns = vim.api.nvim_create_namespace("hex_colors")

-- Calculate relative luminance to ensure text remains readable over the colored background
local function get_fg_contrast(hex)
    local r = tonumber(hex:sub(2, 3), 16)
    local g = tonumber(hex:sub(4, 5), 16)
    local b = tonumber(hex:sub(6, 7), 16)
    local luminance = 0.299 * r + 0.587 * g + 0.114 * b
    return luminance > 128 and "#000000" or "#ffffff"
end

-- Called for each line being redrawn: place ephemeral extmarks (valid for this redraw only)
local function on_line(_, _, buf, row)
    local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
    if not line or not line:find("#", 1, true) then return end

    local start_idx = 1
    while true do
        -- Lua pattern to match '#' strictly followed by 6 hex characters
        local s, e, hex = line:find("(#%x%x%x%x%x%x)", start_idx)
        if not s then break end

        local hl_group = "HexColor_" .. hex:sub(2)

        -- Generate the highlight group with the background color
        vim.api.nvim_set_hl(0, hl_group, { bg = hex, fg = get_fg_contrast(hex) })

        vim.api.nvim_buf_set_extmark(buf, hex_ns, row, s - 1, {
            end_col = e,
            hl_group = hl_group,
            ephemeral = true,
        })

        start_idx = e + 1
    end
end

function M.setup()
    vim.api.nvim_set_decoration_provider(hex_ns, {
        on_win = function() return true end,
        on_line = on_line,
    })
end

return M
