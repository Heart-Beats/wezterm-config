#!/bin/sh
# clipboard_helper_mac.sh — 剪贴板探测（macOS）
#
# 输出协议（与 utils/clipboard_helper.exe 保持一致）：
#   FILES:<路径1>\n<路径2>...  Finder 复制的文件/文件夹
#   IMAGE:<路径>               截图等位图，已存为 PNG
#   TEXT                       其他情况，交由 wezterm 走标准粘贴
#
# 全部依赖系统自带的 osascript / pbpaste，无需安装任何工具。
# $1 为 wezterm.config_dir，用于确定图片保存位置。

set -u

CONFIG_DIR="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
IMAGE_DIR="$CONFIG_DIR/temp_images"
IMAGE_PREFIX="clipboard_"

# --- 1. Finder 复制的文件 ---------------------------------------------------
# 剪贴板含 furl 类型时才是文件；逐个取出并转成 POSIX 路径。
files=$(osascript <<'APPLESCRIPT' 2>/dev/null
set out to ""
try
    set clipInfo to (clipboard info)
    set hasFile to false
    repeat with anEntry in clipInfo
        if (first item of anEntry) as text is "furl" then set hasFile to true
    end repeat
    if hasFile then
        set theItems to the clipboard as «class furl» list
        repeat with anItem in theItems
            set out to out & POSIX path of anItem & linefeed
        end repeat
    end if
end try
return out
APPLESCRIPT
)

# 去掉尾部空行后判断是否真的取到了路径
files=$(printf '%s' "$files" | sed -e 's/[[:space:]]*$//')
if [ -n "$files" ]; then
    printf 'FILES:%s' "$files"
    exit 0
fi

# --- 2. 位图 ---------------------------------------------------------------
# 剪贴板含 PNGf 或 TIFF 类型时视为图片。
has_image=$(osascript -e 'try
    set t to (clipboard info) as text
    if t contains "PNGf" or t contains "TIFF" then
        return "yes"
    end if
end try
return "no"' 2>/dev/null)

if [ "$has_image" = "yes" ]; then
    mkdir -p "$IMAGE_DIR" || { printf 'TEXT'; exit 0; }
    # 仅保留最新一张，先清理历史缓存
    rm -f "$IMAGE_DIR/$IMAGE_PREFIX"*.png 2>/dev/null

    target="$IMAGE_DIR/${IMAGE_PREFIX}$(date +%Y%m%d_%H%M%S)_$$.png"
    if osascript -e "try
        set pngData to the clipboard as «class PNGf»
        set fh to open for access POSIX file \"$target\" with write permission
        set eof fh to 0
        write pngData to fh
        close access fh
    end try" >/dev/null 2>&1 && [ -s "$target" ]; then
        printf 'IMAGE:%s' "$target"
        exit 0
    fi
    rm -f "$target" 2>/dev/null
fi

# --- 3. 其他情况 -----------------------------------------------------------
printf 'TEXT'
