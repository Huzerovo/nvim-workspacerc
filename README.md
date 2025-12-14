# nvim workspacerc

## 配置说明

配置字段说明：
- `path`：工作区路径。
- `mode`：匹配模式，可选`prefix`或者`match`。
  `prefix`：运行在工作区及其子目录下。
  `match`：仅在完全匹配的路径下运行，在其子目录下不会运行。
- `filetype`：仅在对应的文件类型时运行。
- `cb`：运行的回调函数，在这里进行配置。

```lua
require("nvim-workspacerc").setup({
    -- workspace 1
    { paht = "/path/to/workspace1", mode="match", cb = function() print("this will run in workspace1") end },
    -- workspace 2
    { paht = "/path/to/workspace2", mode="prefix", cb = function() print("this will run in workspace2") end },
})
```
