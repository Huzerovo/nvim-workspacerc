local M = {}

---@class WSConfig
---@field path ?string
---@field mode "prefix" | "match" | nil
---@field filetype ?string
---@field cb ?function

local AUTOCMD_GROUP = "workspacerc"

local function startWith(str, prefix)
    return string.sub(str, 1, #prefix) == prefix
end

---@param ft string
---@param cb function
local function add_callback_for_filetype(path, ft, cb)
    vim.api.nvim_create_autocmd({ "FileType" }, {
        group = AUTOCMD_GROUP,
        desc = "Run workspacerc callback for filetype " .. ft .. " in workspace " .. path,
        callback = function()
            if ft == "*" or ft == vim.bo.filetype then
                cb()
            end
        end
    })
end

local function is_filepath_match(cwd, path, mode)
    if cwd == nil or cwd == "" then
        return false
    end

    -- 默认情况下对所有路径匹配
    if path == nil or path == "*" then
        return true
    end

    if mode == "match" and cwd == path then
        return true
    end

    if mode == "prefix" and startWith(cwd, path) then
        return true
    end

    return false
end

---@param user_config WSConfig
function M.setup(user_config)
    user_config = user_config or {}
    vim.api.nvim_create_augroup(AUTOCMD_GROUP,{clear = true})

    local current_path = vim.fn.getcwd()
    for _, ws in pairs(user_config) do
        if is_filepath_match(current_path, ws.path, ws.mode) then
            add_callback_for_filetype(ws.path or "*", ws.filetype or "*", ws.cb)
        end
    end
end

return M
