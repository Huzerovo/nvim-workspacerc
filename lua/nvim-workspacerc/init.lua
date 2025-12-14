local M = {}

---@class WSConfig
---@field path ?string
---@field mode "prefix" | "match" | nil
---@field filetype ?string
---@field cb ?function

local function startWith(str, prefix)
    return string.sub(str, 1, #prefix) == prefix
end

local function handle_filetype(ws)
    if ws.filetype == nil or ws.filetype == vim.o.filetype then
        ws.cb()
    end
end

---@param user_config WSConfig
function M.setup(user_config)
    user_config = user_config or {}
    local current_path = vim.fn.getcwd()

    for _, ws in pairs(user_config) do
        if ws.path ~= nil then
            if ws.mode == "match" and current_path == ws.path then
                handle_filetype(ws)
                return
            elseif ws.mode == "prefix" and startWith(current_path, ws.path) then
                handle_filetype(ws)
                return
            end
        else
            handle_filetype(ws)
            return
        end
    end
end

return M
