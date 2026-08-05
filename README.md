# My WezTerm Config

本项目基于原始的 [KevinSilvester/wezterm-config](https://github.com/KevinSilvester/wezterm-config) 进行了深度定制，重点优化了 Windows 平台开发及类似 Windows Terminal 的快捷操作体验。

> [!NOTE]
> 关于原项目的安装步骤、核心特性、默认键位绑定等详细文档，请直接访问：
> **[原项目 README.md 链接](https://github.com/KevinSilvester/wezterm-config/blob/master/README.md)**

---

## 对比原项目的修改与优化 (Modifications & Optimizations)

相比于原项目，本项目主要进行了以下优化和修改：

### 1. 状态栏本地化与模块定制 (Status Bar Customization)
*   **本地化加载提升稳定性**：
    *   将原项目在线引用的 `bar` 插件本地化，加载 `./plugin/bar_wezterm/` 本地插件，彻底规避因网络波动导致状态栏加载失败或报错的问题。
*   **模块显示与颜色定制**：
    *   **位置调整**：状态栏放置于底部 (`bottom`)。
    *   **定制显示模块**：启用了 `workspace`、`username`、`git`、`clock` 和 `cwd`（当前工作目录）模块，禁用了冗余的 `leader`、`pane`（窗格状态）和 `hostname` 模块。
    *   **色彩主题匹配**：调整了各模块与活动/非活动标签页的前景色，采用与 Catppuccin Mocha 更加匹配的亮丽颜色方案（如 peach、lavender、sky、teal 等）。
    *   *配置见*：[wezterm.lua](./wezterm.lua)

### 2. 自定义壁纸系统 (Custom Wallpaper System)
*   **扩展壁纸路径扫描**：
    *   在原项目只扫描默认 `./backdrops/` 目录的基础上，额外集成了自定义壁纸仓库的扫描路径 `./GraphBed/壁纸/`，便于集中管理本地壁纸。
    *   *配置见*：[wezterm.lua](./wezterm.lua)
*   **智能防刷新重载**：
    *   通过将当前壁纸索引记录在 `wezterm.GLOBAL` 全局状态中，避免了由于执行 `git` 类似命令触发 WezTerm 频繁重载配置而导致壁纸非预期自动刷新的问题。
    *   *实现见*：[utils/backdrops.lua](./utils/backdrops.lua)
*   **如何自定义壁纸目录或同步在线仓库**：
    *   **添加本地自定义壁纸目录**：
        您可以在 [wezterm.lua](./wezterm.lua) 的配置链中，通过 `:add_images_dir('目录绝对路径')` 注册任意本地文件夹。例如：
        ```lua
        require('utils.backdrops')
           :scan_images_dir()
           :add_images_dir(require('wezterm').config_dir .. '/GraphBed/壁纸/')
           :add_images_dir('D:/Pictures/Wallpapers/') -- 额外注册您的本地壁纸文件夹
           :random()
        ```
    *   **同步在线壁纸仓库/图床**：
        由于 WezTerm 仅支持加载本地文件，如需同步在线壁纸仓（如 GitHub 图床或网络共享库），推荐使用 Git 或同步脚本：
        1. 在配置目录下将在线壁纸仓库克隆为子目录，例如：`git clone <在线壁纸仓库地址> ./online_backdrops`。
        2. 在 [wezterm.lua](./wezterm.lua) 中将克隆出的本地目录注册进扫描链：
           ```lua
           :add_images_dir(require('wezterm').config_dir .. '/online_backdrops/')
           ```
        3. 后续在该子目录中执行 `git pull` 即可同步获取最新的在线壁纸。

### 3. 智能复制与粘贴体验 (Smart Copy/Paste)
*   **智能 `Ctrl + C`**：
    *   **有选中文字时**：按 `Ctrl + C` 会将选中内容复制到剪贴板，并**自动清除高亮选中状态**。
    *   **无选中内容时**：作为标准的终端中断信号（Interrupt / `SIGINT`）发送给当前运行的进程。
    *   *实现文件*：[config/bindings.lua](./config/bindings.lua)
*   **便捷 `Ctrl + V` 与智能粘贴（跨平台）**：
    *   支持直接使用 `Ctrl + V`（或 `Ctrl + Shift + V`）在终端进行粘贴。
    *   **自动识别剪贴板类型并智能粘贴**：
        *   **复制文件时**：自动粘贴文件的绝对路径（支持多文件，自动处理含空格路径的引号）
        *   **复制图片时**：自动保存为本地 PNG 文件（存于 `~/.config/wezterm/temp_images/`，仅保留最新一张），并粘贴图片路径
        *   **普通文本**：标准文本粘贴
    *   **跨平台支持**：
        *   **Windows**：使用原生 C# 程序（[clipboard_helper.exe](./utils/clipboard_helper.exe)），支持资源管理器复制的文件和截图
        *   **macOS**：使用系统自带的 `osascript`，支持 Finder 复制的文件和位图
        *   **Linux**：支持 Wayland (`wl-paste`) 和 X11 (`xclip`)，识别 `text/uri-list` 和 `image/png`
    *   **WSL 路径自动适配**：如果当前终端在 WSL 内运行，会自动将 Windows 路径（如 `C:\...`）智能转换为 WSL 支持的 `/mnt/c/...` 格式。
    *   *实现文件*：
        *   抽象层：[utils/clipboard.lua](./utils/clipboard.lua)
        *   Windows 后端：[utils/clipboard_helper.cs](./utils/clipboard_helper.cs)、[utils/build_clipboard_helper.cmd](./utils/build_clipboard_helper.cmd)
        *   macOS 后端：[utils/clipboard_helper_mac.sh](./utils/clipboard_helper_mac.sh)
        *   Linux 后端：[utils/clipboard_helper_linux.sh](./utils/clipboard_helper_linux.sh)
        *   绑定：[config/bindings.lua](./config/bindings.lua)
*   **右键智能操作（一击即贴）**：
    *   **有选中高亮时**：右键点击会直接**自动复制并清除高亮，且在同一次点击中立即执行粘贴**（解决了原生或常规配置需要右键两次才能粘贴的问题）。
    *   **无选中高亮时**：直接执行**粘贴**。
    *   *实现文件*：[config/bindings.lua](./config/bindings.lua)
*   **修复 Native 选中即复制 (Copy on Select)**：
    *   删除了已废弃且会导致报错的 `copy_on_select` 配置项，保留默认鼠标绑定，实现 Windows 平台下原生完美的鼠标拖动选中即复制体验。
    *   *相关文件*：[config/general.lua](./config/general.lua)

### 4. 标签页与 Shell 窗口管理 (Tab & Shell Management)
*   **快捷键 `Ctrl + W` 极速关闭**：
    *   绑定了 `Ctrl + W` 快捷键，无需确认即可直接关闭当前 Tab 页/Shell 会话，符合浏览器和主流 GUI 软件的使用习惯。
    *   *实现文件*：[config/bindings.lua](./config/bindings.lua)
*   **鼠标中键点击关闭**：
    *   在标签栏（胶囊状态栏）上，可以直接用 **鼠标中键**（滚轮键）点击任意标签页快速关闭该窗口。
