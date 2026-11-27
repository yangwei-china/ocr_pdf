#!/bin/bash
# ocr_pdf 启动器（macOS）
# 双击本文件 → 弹出原生选择框 → 选「文件」或「文件夹」→ 自动识别
# 也可在终端里把文件路径当参数传入：启动.command 证据.pdf --table

DIR="$(cd "$(dirname "$0")" && pwd)"
SCRIPT="$DIR/ocr_pdf"

if [ ! -f "$SCRIPT" ]; then
    echo "找不到主脚本：$SCRIPT"
    echo "请确认 ocr_pdf 与本启动器在同一文件夹内。"
    read -r -p "按回车关闭窗口..." _
    exit 1
fi

files=()

if [ $# -gt 0 ]; then
    # 终端传入参数
    files=("$@")
else
    # 双击：弹原生选择框
    SEL="$(osascript <<'APPLESCRIPT' 2>/dev/null
set theChoice to button returned of (display dialog "请选择要识别的内容：" buttons {"文件夹", "文件"} default button "文件" with title "扫描件 OCR")
if theChoice is "文件夹" then
    set picked to choose folder with prompt "选择文件夹（递归识别其中 PDF / 图片）"
    return POSIX path of picked
else
    set picked to choose file with prompt "选择 PDF 或图片（可多选）" with multiple selections allowed
    set out to ""
    repeat with f in picked
        set out to out & (POSIX path of f) & linefeed
    end repeat
    return out
end if
APPLESCRIPT
)"
    if [ -z "$SEL" ]; then
        echo "已取消。"
        read -r -p "按回车关闭窗口..." _
        exit 0
    fi
    while IFS= read -r line; do
        [ -n "$line" ] && files+=("$line")
    done <<< "$SEL"
fi

echo "正在识别，请稍候……"
echo ""
"$SCRIPT" "${files[@]}" --table
echo ""
echo "完成。输出 .md / .xlsx 已生成在源文件旁。"
read -r -p "按回车关闭窗口..." _
