-- clipboard.lua - 跨平台剪贴板探测
--
-- 统一协议：后端程序输出以下三种格式之一
--   FILES:<路径1>\n<路径2>...  资源管理器复制的文件/文件夹（多个路径用 \n 分隔）
--   IMAGE:<路径>               截图等位图，已存为 PNG
--   TEXT                       其他情况，交由 wezterm 走标准粘贴
--
-- 输出必须为 UTF-8，否则含中文路径会导致 wezterm SendString 报错。

local wezterm = require('wezterm')
local platform = require('utils.platform')

local M = {}

--- 探测剪贴板并返回 { type = "files"|"image"|"text", content = string|nil }
--- 当 type == "files" 或 "image" 时，content 为路径（files 时多个路径已用空格分隔并处理引号）
--- 当 type == "text" 时返回 nil，调用方应走标准 PasteFrom('Clipboard')
function M.detect(pane)
   local backend_path

   if platform.is_win then
      backend_path = wezterm.config_dir .. '/utils/clipboard_helper.exe'
   elseif platform.is_mac then
      backend_path = wezterm.config_dir .. '/utils/clipboard_helper_mac.sh'
   elseif platform.is_linux then
      backend_path = wezterm.config_dir .. '/utils/clipboard_helper_linux.sh'
   else
      wezterm.log_warn('clipboard.detect: unknown platform')
      return { type = 'text' }
   end

   -- 后端需要 config_dir 来确定图片保存位置
   local success, stdout, stderr = wezterm.run_child_process({ backend_path, wezterm.config_dir })
   if not success then
      wezterm.log_error('clipboard.detect: backend failed: ' .. (stderr or ''))
      return { type = 'text' }
   end

   stdout = stdout:gsub('^%s*(.-)%s*$', '%1')

   if stdout:sub(1, 6) == 'FILES:' then
      local raw_paths = stdout:sub(7)
      local is_wsl = M._is_pane_wsl(pane)
      local formatted = M._format_paths(raw_paths, is_wsl)
      return { type = 'files', content = formatted }
   elseif stdout:sub(1, 6) == 'IMAGE:' then
      local raw_path = stdout:sub(7)
      local is_wsl = M._is_pane_wsl(pane)
      local formatted = M._format_paths(raw_path, is_wsl)
      return { type = 'image', content = formatted }
   else
      -- TEXT 或任何不识别的输出都退回到标准粘贴
      return { type = 'text' }
   end
end

--- 判断当前 pane 是否运行在 WSL 内（仅 Windows 宿主机有意义）
function M._is_pane_wsl(pane)
   local domain = pane:get_domain_name() or ""
   local proc = pane:get_foreground_process_name() or ""
   return domain:lower():find('wsl') ~= nil or proc:lower():find('wsl') ~= nil
end

--- 格式化路径字符串：多行路径 -> 空格分隔，WSL 转为 /mnt/...，含空格自动加引号
function M._format_paths(path_str, is_wsl)
   local paths = {}
   for raw_line in path_str:gmatch("[^\r\n]+") do
      local line = raw_line:gsub('^%s*(.-)%s*$', '%1')
      if line ~= '' then
         if is_wsl then
            -- Windows 路径 C:\... 转为 /mnt/c/...
            local drive = line:match("^([a-zA-Z]):")
            if drive then
               line = "/mnt/" .. drive:lower() .. line:sub(3)
            end
            line = line:gsub("\\", "/")
         end
         -- 含空格且未加引号时自动加引号
         if line:find(" ") and not (line:sub(1, 1) == '"' and line:sub(-1) == '"') then
            line = '"' .. line .. '"'
         end
         table.insert(paths, line)
      end
   end
   return table.concat(paths, " ")
end

return M
