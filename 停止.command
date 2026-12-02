#!/bin/bash
set -e
cd "$(dirname "$0")"
if [ ! -f data/server.pid ]; then
  echo "没有找到服务进程记录。"
  exit 0
fi
pid=$(cat data/server.pid)
case "$pid" in ''|*[!0-9]*) echo "进程记录无效。"; exit 1;; esac
command=$(ps -p "$pid" -o command= 2>/dev/null || true)
case "$command" in
  *wb2api*"-config config.json"*) kill -TERM "$pid"; echo "已发送停止指令。";;
  *) echo "服务已停止。";;
esac
rm -f data/server.pid
