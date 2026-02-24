local M = {}

---@alias ModeType "prefix" | "full"

---@class WorkSpaceConfig
---@field path ?string
---@field mode ModeType | nil
---@field filetype ?string
---@field cb ?function

local AUTOCMD_GROUP = "workspacerc"

---@param str string
---@param prefix string
local function startWith(str, prefix)
    return string.sub(str, 1, #prefix) == prefix
end

---@param path string
---@param ft string
---@param cb function
local function add_callback(path, ft, cb)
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

---@param path string
---@param mode ModeType | nil
local function is_filepath_match(cwd, path, mode)
    if cwd == nil or cwd == "" then
        return false
    end

    -- 默认情况下对所有路径匹配
    if path == nil or path == "*" then
        return true
    end

    if mode == "full" and cwd == path then
        return true
    end

    if mode == "prefix" and startWith(cwd, path) then
        return true
    end

    return false
end

---@param user_config WorkSpaceConfig
function M.setup(user_config)
    user_config = user_config or {}
    vim.api.nvim_create_augroup(AUTOCMD_GROUP, { clear = true })

    local current_path = vim.fn.getcwd()
    for _, ws in pairs(user_config) do
        if is_filepath_match(current_path, ws.path, ws.mode) then
            local filetypes = { "*" };
            if (type(ws.filetype) == "string") then
                filetypes = { ws.filetype }
            elseif (type(ws.filetype) == "table") then
                filetypes = ws.filetype
            end

            for _, ft in pairs(filetypes) do
                add_callback(ws.path or "*", ft, ws.cb)
            end
        end
    end
end

return M
