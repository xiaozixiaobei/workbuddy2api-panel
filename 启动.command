#!/bin/bash
set -e
cd "$(dirname "$0")"
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:/usr/local/go/bin"
export TZ=Asia/Shanghai
umask 077
mkdir -p auths data
URL="http://127.0.0.1:7863/panel/"
if curl --noproxy '*' --max-time 2 -fsS "$URL" >/dev/null 2>&1; then
  echo "服务已在运行：$URL"
  open "$URL"
  exit 0
fi
if [ ! -x ./wb2api ]; then
  if ! command -v go >/dev/null 2>&1; then
    echo "首次启动需要 Go 以构建 wb2api，请先安装 Go。"
    exit 1
  fi
  echo "正在构建 wb2api…"
  go build -o wb2api ./cmd/server
fi
nohup ./wb2api -config config.json >>data/server.log 2>&1 </dev/null &
pid=$!
echo "$pid" >data/server.pid
for i in {1..30}; do
  if ! kill -0 "$pid" 2>/dev/null; then
    rm -f data/server.pid
    break
  fi
  if curl --noproxy '*' --max-time 2 -fsS "$URL" >/dev/null 2>&1; then
    echo "服务已启动：$URL"
    echo "首次使用请从本地 config.json 获取 api_key，在面板粘贴密钥，然后添加账号。"
    open "$URL"
    exit 0
  fi
  sleep 1
done
echo "启动失败，请查看 data/server.log。"
read -r -p "按回车关闭窗口。" || true
exit 1
