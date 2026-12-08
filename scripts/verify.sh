#!/usr/bin/env bash
# sci-lab 课件验收
#   1) 桌面大图截图
#   2) 窄屏越界断言（iframe 真 390 视口，数值判定，比看图可靠）
#   3) 窄屏视觉截图（Chrome headless 最小宽度约 504，仅作参考）
#
# 用法：bash verify.sh <课件.html 路径>

set -u
CHROME="/c/Program Files/Google/Chrome/Application/chrome.exe"
OUT="${TMPDIR:-/tmp}"

if [ $# -lt 1 ]; then echo "用法: bash verify.sh <课件.html 路径>"; exit 1; fi
F="$1"
[ -f "$F" ] || { echo "文件不存在: $F"; exit 1; }
[ -f "$CHROME" ] || { echo "找不到 Chrome: $CHROME"; exit 1; }

DIR=$(cd "$(dirname "$F")" && pwd)
BASE=$(basename "$F")

# ---------- 1. 桌面截图 ----------
WINPATH=$(cygpath -w "$F" 2>/dev/null || echo "$F")
URL=$(python -c "import sys,urllib.parse;p=sys.argv[1].replace(chr(92),'/');print('file:///'+urllib.parse.quote(p))" "$WINPATH")

"$CHROME" --headless=new --disable-gpu --hide-scrollbars --virtual-time-budget=3000 \
  --window-size=1280,900 --screenshot="$OUT/sci_desktop.png" "$URL" 2>&1 | grep -v libpng

# ---------- 2. 窄屏越界断言 ----------
SKILLDIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cp "$SKILLDIR/scripts/probe.html" "$DIR/_sci_probe.html"
PROBE_URL=$(python -c "import sys,urllib.parse;p=sys.argv[1].replace(chr(92),'/');print('file:///'+urllib.parse.quote(p))" \
  "$(cygpath -w "$DIR/_sci_probe.html" 2>/dev/null || echo "$DIR/_sci_probe.html")")
SRC_ENC=$(python -c "import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))" "$BASE")

RESULT=$("$CHROME" --headless=new --disable-gpu --allow-file-access-from-files \
  --window-size=900,950 --virtual-time-budget=4000 --dump-dom "$PROBE_URL?src=$SRC_ENC&w=390" 2>/dev/null \
  | grep -o "SW=[0-9]* BAD=[0-9]* WIDE=[0-9]*" | head -1)

echo
echo "=== 窄屏断言（iframe 真 390px 视口）==="
if [ -z "$RESULT" ]; then
  echo "探针未返回结果（可忽略，改看截图）"
else
  echo "$RESULT"
  SW=$(echo "$RESULT" | sed 's/.*SW=\([0-9]*\).*/\1/')
  BAD=$(echo "$RESULT" | sed 's/.*BAD=\([0-9]*\).*/\1/')
  WIDE=$(echo "$RESULT" | sed 's/.*WIDE=\([0-9]*\).*/\1/')
  if [ "$SW" -le 390 ] && [ "$BAD" -eq 0 ] && [ "$WIDE" -eq 0 ]; then
    echo "结论: PASS（无横向溢出、无越界元素）"
  else
    echo "结论: FAIL —— scrollWidth=$SW 越界=$BAD 超宽=$WIDE，需修布局"
  fi
fi

# ---------- 3. 窄屏视觉截图 ----------
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --virtual-time-budget=3000 \
  --window-size=504,900 --screenshot="$OUT/sci_narrow.png" "$URL" 2>&1 | grep -v libpng

rm -f "$DIR/_sci_probe.html" 2>/dev/null

echo
echo "桌面 1280x900 : $OUT/sci_desktop.png"
echo "窄屏 504x900  : $OUT/sci_narrow.png  （headless 最小宽度约 504，仅作视觉参考）"
echo
echo "还需人工确认："
echo "  1. 图形无超出画布的元素（速度矢量、标注文字）"
echo "  2. 轴刻度未被曲线压到看不清"
echo "  3. 统计数值与手算一致（算错比做丑严重）"
echo "  4. 滑块拉到两端无 NaN / 除零"
