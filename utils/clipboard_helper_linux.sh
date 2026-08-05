#!/bin/sh
# clipboard_helper_linux.sh — 剪贴板探测（Linux）
#
# 输出协议（与 utils/clipboard_helper.exe 保持一致）：
#   FILES:<路径1>\n<路径2>...  文件管理器复制的文件/文件夹
#   IMAGE:<路径>               截图等位图，已存为 PNG
#   TEXT                       其他情况，交由 wezterm 走标准粘贴
#
# 依赖 wl-paste（Wayland）或 xclip（X11），二者都没有时静默退回 TEXT。
# $1 为 wezterm.config_dir，用于确定图片保存位置。

set -u

CONFIG_DIR="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
IMAGE_DIR="$CONFIG_DIR/temp_images"
IMAGE_PREFIX="clipboard_"

# --- 选择可用后端 -----------------------------------------------------------
# 优先 Wayland，其次 X11；都不可用时直接走标准粘贴。
if [ -n "${WAYLAND_DISPLAY:-}" ] && command -v wl-paste >/dev/null 2>&1; then
    BACKEND="wayland"
elif command -v xclip >/dev/null 2>&1; then
    BACKEND="xclip"
else
    printf 'TEXT'
    exit 0
fi

list_types() {
    case "$BACKEND" in
        wayland) wl-paste --list-types 2>/dev/null ;;
        xclip)   xclip -selection clipboard -t TARGETS -o 2>/dev/null ;;
    esac
}

read_type() {
    case "$BACKEND" in
        wayland) wl-paste --no-newline --type "$1" 2>/dev/null ;;
        xclip)   xclip -selection clipboard -t "$1" -o 2>/dev/null ;;
    esac
}

TYPES=$(list_types)

# --- 1. 文件管理器复制的文件 -------------------------------------------------
# 文件以 text/uri-list 形式提供，每行一个 file:// URI。
if printf '%s' "$TYPES" | grep -qi '^text/uri-list$'; then
    uris=$(read_type text/uri-list)
    # Python 做 percent-decode 最可靠；若无 python 则退回标准粘贴
    if command -v python3 >/dev/null 2>&1 || command -v python >/dev/null 2>&1; then
        PY=$(command -v python3 2>/dev/null || command -v python)
        files=$(printf '%s\n' "$uris" | "$PY" -c '
import sys, urllib.parse
for line in sys.stdin:
    line = line.rstrip("\r\n")
    if not line or line in ("copy", "cut"):
        continue
    if not line.startswith("file://"):
        continue
    path = urllib.parse.unquote(line[7:])
    print(path)
')
        files=$(printf '%s' "$files" | sed -e 's/[[:space:]]*$//')
        if [ -n "$files" ]; then
            printf 'FILES:%s' "$files"
            exit 0
        fi
    fi
fi

# --- 2. 位图 ---------------------------------------------------------------
if printf '%s' "$TYPES" | grep -qi '^image/png$'; then
    mkdir -p "$IMAGE_DIR" || { printf 'TEXT'; exit 0; }
    # 仅保留最新一张，先清理历史缓存
    rm -f "$IMAGE_DIR/$IMAGE_PREFIX"*.png 2>/dev/null

    target="$IMAGE_DIR/${IMAGE_PREFIX}$(date +%Y%m%d_%H%M%S)_$$.png"
    if read_type image/png > "$target" 2>/dev/null && [ -s "$target" ]; then
        printf 'IMAGE:%s' "$target"
        exit 0
    fi
    rm -f "$target" 2>/dev/null
fi

# --- 3. 其他情况 -----------------------------------------------------------
printf 'TEXT'
