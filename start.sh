#!/bin/bash
# 相机租赁管理系统 - 一键启动脚本 (Mac/Linux)
echo "======================================="
echo "  📷 光影租赁 - 相机租赁管理系统"
echo "======================================="

BASE_DIR=$(cd "$(dirname "$0")" && pwd)

# 启动后端
echo ""
echo "[1/3] 启动后端 Spring Boot..."
cd "$BASE_DIR/backend"
mvn spring-boot:run -q &
BACKEND_PID=$!
echo "  后端 PID: $BACKEND_PID"

# 等待后端就绪
echo "  等待后端启动（约15秒）..."
sleep 15

# 启动管理端
echo ""
echo "[2/3] 启动管理端 (art-design-pro)..."
cd "$BASE_DIR/admin"
pnpm dev &
ADMIN_PID=$!
echo "  管理端 PID: $ADMIN_PID"

# 启动用户端
echo ""
echo "[3/3] 启动用户端前端..."
cd "$BASE_DIR/frontend"
npm run dev &
FRONTEND_PID=$!
echo "  用户端 PID: $FRONTEND_PID"

# 保存PID
echo "$BACKEND_PID $ADMIN_PID $FRONTEND_PID" > "$BASE_DIR/.pids"

sleep 3
echo ""
echo "======================================="
echo "  ✅ 所有服务已启动！"
echo ""
echo "  后端 API:     http://localhost:8080"
echo "  管理端:       http://localhost:5173"
echo "  用户端:       http://localhost:3000"
echo ""
echo "  管理员登录:   admin / 123456"
echo "  维护员登录:   maintainer1 / 123456"
echo "  普通用户:     user1 / 123456"
echo ""
echo "  停止服务:     bash stop.sh"
echo "======================================="

wait
