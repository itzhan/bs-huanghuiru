#!/bin/bash
# 相机租赁管理系统 - 停止脚本
echo "正在停止所有服务..."

BASE_DIR=$(cd "$(dirname "$0")" && pwd)

if [ -f "$BASE_DIR/.pids" ]; then
  read -r PIDS < "$BASE_DIR/.pids"
  for PID in $PIDS; do
    if kill -0 "$PID" 2>/dev/null; then
      kill "$PID" 2>/dev/null
      echo "  已停止进程: $PID"
    fi
  done
  rm -f "$BASE_DIR/.pids"
fi

# 额外清理端口
lsof -ti:8080 | xargs kill -9 2>/dev/null
lsof -ti:5173 | xargs kill -9 2>/dev/null
lsof -ti:3000 | xargs kill -9 2>/dev/null

echo "✅ 所有服务已停止"
