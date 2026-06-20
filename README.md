# My WezTerm Config

本项目基于原始的 [KevinSilvester/wezterm-config](https://github.com/KevinSilvester/wezterm-config) 进行了深度定制，重点优化了 Windows 平台开发及类似 Windows Terminal 的快捷操作体验。

> [!NOTE]
> 关于原项目的安装步骤、核心特性、默认键位绑定等详细文档，请直接访问：
> **[原项目 README.md 链接](https://github.com/KevinSilvester/wezterm-config/blob/master/README.md)**

---

## 对比原项目的修改与优化 (Modifications & Optimizations)

相比于原项目，本项目主要进行了以下优化和修改：

### 1. 智能复制与粘贴体验 (Smart Copy/Paste)
*   **智能 `Ctrl + C`**：
    *   **有选中文字时**：按 `Ctrl + C` 会将选中内容复制到剪贴板，并**自动清除高亮选中状态**。
    *   **无选中内容时**：作为标准的终端中断信号（Interrupt / `SIGINT`）发送给当前运行的进程。
    *   *实现文件*：[config/bindings.lua](./config/bindings.lua)
*   **便捷 `Ctrl + V`**：
    *   支持直接使用 `Ctrl + V` 在终端进行粘贴，无需再按繁琐的 `Ctrl + Shift + V`。
    *   *实现文件*：[config/bindings.lua](./config/bindings.lua)
*   **右键智能操作（一击即贴）**：
    *   **有选中高亮时**：右键点击会直接**自动复制并清除高亮，且在同一次点击中立即执行粘贴**（解决了原生或常规配置需要右键两次才能粘贴的问题）。
    *   **无选中高亮时**：直接执行**粘贴**。
    *   *实现文件*：[config/bindings.lua](./config/bindings.lua)

### 2. 标签页与 Shell 窗口管理 (Tab & Shell Management)
*   **快捷键 `Ctrl + W` 极速关闭**：
    *   绑定了 `Ctrl + W` 快捷键，无需确认即可直接关闭当前 Tab 页/Shell 会话，符合浏览器和主流 GUI 软件的使用习惯。
    *   *实现文件*：[config/bindings.lua](./config/bindings.lua)
*   **鼠标中键点击关闭**：
    *   在标签栏（胶囊状态栏）上，可以直接用 **鼠标中键**（滚轮键）点击任意标签页快速关闭该窗口。
