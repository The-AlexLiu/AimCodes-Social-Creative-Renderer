#!/bin/zsh

set -u

RENDERER_DIR="${0:A:h}"
RENDERER_PORT=4180

if ! command -v python3 >/dev/null 2>&1; then
  /usr/bin/osascript -e 'display alert "AimCodes 渲染器启动失败" message "没有找到 Python 3。请先安装 Python 3。" as critical'
  exit 1
fi

while /usr/sbin/lsof -iTCP:"$RENDERER_PORT" -sTCP:LISTEN >/dev/null 2>&1; do
  RENDERER_PORT=$((RENDERER_PORT + 1))
done

RENDERER_URL="http://127.0.0.1:${RENDERER_PORT}/renderer/"
RENDERER_LOG="/tmp/aimcodes-social-renderer-${RENDERER_PORT}.log"

cd "$RENDERER_DIR" || exit 1
python3 -m http.server "$RENDERER_PORT" --bind 127.0.0.1 >"$RENDERER_LOG" 2>&1 &
RENDERER_PID=$!

for RENDERER_ATTEMPT in {1..20}; do
  if /usr/bin/curl -fsS "$RENDERER_URL" >/dev/null 2>&1; then
    break
  fi
  /bin/sleep 0.3
done

if ! /usr/bin/curl -fsS "$RENDERER_URL" >/dev/null 2>&1; then
  /usr/bin/osascript -e "display alert \"AimCodes 渲染器启动失败\" message \"本地页面没有成功启动。日志：${RENDERER_LOG}\" as critical"
  kill "$RENDERER_PID" 2>/dev/null || true
  exit 1
fi

/usr/bin/open "$RENDERER_URL"
echo "AimCodes 素材渲染器已打开：$RENDERER_URL"
echo "关闭这个终端窗口即可停止本地服务。"

wait "$RENDERER_PID"
