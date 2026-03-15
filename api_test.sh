#!/bin/bash
# ================================================================
# 相机租赁系统 - 全接口自动化测试脚本
# 覆盖: 用户端 + 管理端 + 维护员端 全部API
# ================================================================

BASE_URL="http://localhost:8110/api"
PASS=0
FAIL=0
TOTAL=0

# 颜色
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# ================================================================
# 工具函数
# ================================================================
assert_success() {
    local name="$1"
    local response="$2"
    local code
    TOTAL=$((TOTAL + 1))
    code=$(echo "$response" | jq -r '.code' 2>/dev/null)
    if [ "$code" = "200" ]; then
        PASS=$((PASS + 1))
        echo -e "  ${GREEN}✅ PASS${NC} - $name"
    else
        FAIL=$((FAIL + 1))
        echo -e "  ${RED}❌ FAIL${NC} - $name"
        echo -e "    ${RED}响应: $(echo "$response" | head -c 200)${NC}"
    fi
}

assert_http_not_200() {
    local name="$1"
    local http_code="$2"
    TOTAL=$((TOTAL + 1))
    if [ "$http_code" != "200" ]; then
        PASS=$((PASS + 1))
        echo -e "  ${GREEN}✅ PASS${NC} - $name (HTTP $http_code, 正确拒绝)"
    else
        FAIL=$((FAIL + 1))
        echo -e "  ${RED}❌ FAIL${NC} - $name (期望非200, 实际HTTP $http_code)"
    fi
}

section() {
    echo ""
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}📋 $1${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

# ================================================================
# 前置检查: 后端服务是否运行
# ================================================================
echo ""
echo -e "${CYAN}🔍 检查后端服务是否运行...${NC}"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/cameras?page=1&size=1" 2>/dev/null)
if [ "$HTTP_CODE" != "200" ]; then
    echo -e "${RED}❌ 后端服务未运行! 请先启动 (端口8110)${NC}"
    echo -e "${RED}   HTTP状态码: $HTTP_CODE${NC}"
    exit 1
fi
echo -e "${GREEN}✅ 后端服务运行正常${NC}"

# ================================================================
# 1. 认证模块
# ================================================================
section "1. 认证模块 (Auth)"

# 1.1 用户注册
RESP=$(curl -s -X POST "$BASE_URL/auth/register" \
    -H "Content-Type: application/json" \
    -d '{"username":"testuser_api","password":"test123456","realName":"测试用户","phone":"13999990001","email":"testuser@test.com"}')
assert_success "POST /auth/register - 用户注册" "$RESP"

# 1.2 用户登录 (普通用户)
RESP=$(curl -s -X POST "$BASE_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d '{"username":"user1","password":"123456"}')
assert_success "POST /auth/login - 普通用户登录" "$RESP"
USER_TOKEN=$(echo "$RESP" | jq -r '.data.token')

# 1.3 管理员登录
RESP=$(curl -s -X POST "$BASE_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d '{"username":"admin","password":"123456"}')
assert_success "POST /auth/login - 管理员登录" "$RESP"
ADMIN_TOKEN=$(echo "$RESP" | jq -r '.data.token')

# 1.4 维护员登录
RESP=$(curl -s -X POST "$BASE_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d '{"username":"maintainer1","password":"123456"}')
assert_success "POST /auth/login - 维护员登录" "$RESP"
MAINTAINER_TOKEN=$(echo "$RESP" | jq -r '.data.token')

# 1.5 获取当前用户信息
RESP=$(curl -s -X GET "$BASE_URL/auth/me" \
    -H "Authorization: Bearer $USER_TOKEN")
assert_success "GET /auth/me - 获取用户信息(USER)" "$RESP"

RESP=$(curl -s -X GET "$BASE_URL/auth/me" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /auth/me - 获取用户信息(ADMIN)" "$RESP"

RESP=$(curl -s -X GET "$BASE_URL/auth/me" \
    -H "Authorization: Bearer $MAINTAINER_TOKEN")
assert_success "GET /auth/me - 获取用户信息(MAINTAINER)" "$RESP"

# 1.6 未授权访问测试
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X GET "$BASE_URL/users")
assert_http_not_200 "GET /users - 未授权应拒绝访问" "$HTTP_CODE"

# ================================================================
# 2. 相机分类模块
# ================================================================
section "2. 相机分类模块 (Categories)"

# 2.1 分类列表(无分页)
RESP=$(curl -s -X GET "$BASE_URL/categories")
assert_success "GET /categories - 分类列表(无分页)" "$RESP"

# 2.2 分类列表(分页)
RESP=$(curl -s -X GET "$BASE_URL/categories?page=1&size=10")
assert_success "GET /categories?page=1&size=10 - 分类列表(分页)" "$RESP"

# 2.3 分类详情
RESP=$(curl -s -X GET "$BASE_URL/categories/1")
assert_success "GET /categories/1 - 分类详情" "$RESP"

# 2.4 管理员创建分类
RESP=$(curl -s -X POST "$BASE_URL/categories" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $ADMIN_TOKEN" \
    -d '{"name":"无人机航拍","description":"航拍无人机及配件","sortOrder":7}')
assert_success "POST /categories - 创建分类(ADMIN)" "$RESP"

# 2.5 管理员更新分类
RESP=$(curl -s -X GET "$BASE_URL/categories?page=1&size=100")
NEW_CAT_ID=$(echo "$RESP" | jq -r '.data | if type == "array" then .[-1].id elif .records then .records[-1].id else empty end' 2>/dev/null)
if [ -n "$NEW_CAT_ID" ] && [ "$NEW_CAT_ID" != "null" ]; then
    RESP=$(curl -s -X PUT "$BASE_URL/categories/$NEW_CAT_ID" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -d '{"name":"无人机航拍设备","description":"专业航拍无人机及相关配件","sortOrder":7}')
    assert_success "PUT /categories/$NEW_CAT_ID - 更新分类(ADMIN)" "$RESP"

    # 2.6 管理员删除分类
    RESP=$(curl -s -X DELETE "$BASE_URL/categories/$NEW_CAT_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN")
    assert_success "DELETE /categories/$NEW_CAT_ID - 删除分类(ADMIN)" "$RESP"
else
    echo -e "  ${RED}⚠️  无法获取新分类ID，跳过更新/删除测试${NC}"
fi

# ================================================================
# 3. 相机模块
# ================================================================
section "3. 相机模块 (Cameras)"

# 3.1 相机列表(分页)
RESP=$(curl -s -X GET "$BASE_URL/cameras?page=1&size=5")
assert_success "GET /cameras?page=1&size=5 - 相机列表" "$RESP"

# 3.2 关键词搜索
RESP=$(curl -s -G "$BASE_URL/cameras" --data-urlencode "page=1" --data-urlencode "size=10" --data-urlencode "keyword=佳能")
assert_success "GET /cameras?keyword=佳能 - 关键词搜索" "$RESP"

# 3.3 按分类筛选
RESP=$(curl -s -X GET "$BASE_URL/cameras?page=1&size=10&categoryId=2")
assert_success "GET /cameras?categoryId=2 - 按分类筛选(微单)" "$RESP"

# 3.4 按品牌筛选
RESP=$(curl -s -X GET "$BASE_URL/cameras?page=1&size=10&brand=Canon")
assert_success "GET /cameras?brand=Canon - 按品牌筛选" "$RESP"

# 3.5 可租用相机列表
RESP=$(curl -s -X GET "$BASE_URL/cameras/available?page=1&size=10")
assert_success "GET /cameras/available - 可租用列表" "$RESP"

# 3.6 可租用+关键词
RESP=$(curl -s -G "$BASE_URL/cameras/available" --data-urlencode "page=1" --data-urlencode "size=10" --data-urlencode "keyword=索尼")
assert_success "GET /cameras/available?keyword=索尼 - 可租用+搜索" "$RESP"

# 3.7 相机详情
RESP=$(curl -s -X GET "$BASE_URL/cameras/1")
assert_success "GET /cameras/1 - 相机详情" "$RESP"

# 3.8 相机图片
RESP=$(curl -s -X GET "$BASE_URL/cameras/1/images")
assert_success "GET /cameras/1/images - 相机图片" "$RESP"

# 3.9 品牌列表
RESP=$(curl -s -X GET "$BASE_URL/cameras/brands")
assert_success "GET /cameras/brands - 品牌列表" "$RESP"

# 3.10 管理员创建相机
RESP=$(curl -s -X POST "$BASE_URL/cameras" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $ADMIN_TOKEN" \
    -d '{
        "name":"索尼 A7CR","brand":"Sony","model":"A7CR",
        "categoryId":2,"pixels":"6100万","lensModel":"FE 28-60mm F4-5.6",
        "storageCapacity":"单SD卡槽","dailyPrice":300.00,"weeklyPrice":1800.00,
        "monthlyPrice":6000.00,"deposit":4500.00,
        "damageStandard":"镜头划伤赔偿30%,机身损坏赔偿50%",
        "usageYears":1,"location":"A区-06柜","totalStock":2,
        "coverImage":"https://picsum.photos/seed/sony-a7cr/600/400",
        "description":"索尼最小最轻全画幅微单,6100万像素高分辨率","status":1
    }')
assert_success "POST /cameras - 创建相机(ADMIN)" "$RESP"

# 获取最新相机列表找到新增ID
RESP=$(curl -s -X GET "$BASE_URL/cameras?page=1&size=100")
NEW_CAM_ID=$(echo "$RESP" | jq -r '.data.records[-1].id' 2>/dev/null)

# 3.11 管理员更新相机
if [ -n "$NEW_CAM_ID" ] && [ "$NEW_CAM_ID" != "null" ]; then
    RESP=$(curl -s -X PUT "$BASE_URL/cameras/$NEW_CAM_ID" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -d '{
            "name":"索尼 A7CR (已更新)","brand":"Sony","model":"A7CR",
            "categoryId":2,"pixels":"6100万","dailyPrice":320.00,
            "deposit":4500.00,"totalStock":3,"status":1
        }')
    assert_success "PUT /cameras/$NEW_CAM_ID - 更新相机(ADMIN)" "$RESP"

    # 3.12 管理员删除相机
    RESP=$(curl -s -X DELETE "$BASE_URL/cameras/$NEW_CAM_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN")
    assert_success "DELETE /cameras/$NEW_CAM_ID - 删除相机(ADMIN)" "$RESP"
else
    echo -e "  ${RED}⚠️  无法获取新相机ID，跳过更新/删除测试${NC}"
fi

# ================================================================
# 4. 订单模块 (用户端)
# ================================================================
section "4. 订单模块 - 用户端 (Orders)"

# 4.1 创建订单 (使用未来日期)
RESP=$(curl -s -X POST "$BASE_URL/orders" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN" \
    -d '{
        "cameraId":14,"rentalType":1,
        "startDate":"2026-04-01","endDate":"2026-04-03",
        "pickupMethod":1,"remark":"API测试订单"
    }')
assert_success "POST /orders - 创建订单(USER)" "$RESP"
NEW_ORDER_ID=$(echo "$RESP" | jq -r '.data.id' 2>/dev/null)

# 4.2 订单列表(用户视角)
RESP=$(curl -s -X GET "$BASE_URL/orders?page=1&size=10" \
    -H "Authorization: Bearer $USER_TOKEN")
assert_success "GET /orders - 我的订单列表(USER)" "$RESP"

# 4.3 按状态筛选
RESP=$(curl -s -X GET "$BASE_URL/orders?page=1&size=10&status=0" \
    -H "Authorization: Bearer $USER_TOKEN")
assert_success "GET /orders?status=0 - 待支付订单(USER)" "$RESP"

# 4.4 订单详情
if [ -n "$NEW_ORDER_ID" ] && [ "$NEW_ORDER_ID" != "null" ]; then
    RESP=$(curl -s -X GET "$BASE_URL/orders/$NEW_ORDER_ID" \
        -H "Authorization: Bearer $USER_TOKEN")
    assert_success "GET /orders/$NEW_ORDER_ID - 订单详情" "$RESP"
fi

# ================================================================
# 5. 支付模块
# ================================================================
section "5. 支付模块 (Payments)"

# 5.1 支付订单
if [ -n "$NEW_ORDER_ID" ] && [ "$NEW_ORDER_ID" != "null" ]; then
    RESP=$(curl -s -X POST "$BASE_URL/payments?orderId=$NEW_ORDER_ID&paymentMethod=1" \
        -H "Authorization: Bearer $USER_TOKEN")
    assert_success "POST /payments - 支付订单(微信)" "$RESP"
    NEW_PAYMENT_ID=$(echo "$RESP" | jq -r '.data.id' 2>/dev/null)
fi

# 5.2 支付记录列表
RESP=$(curl -s -X GET "$BASE_URL/payments?page=1&size=10" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /payments - 支付记录列表" "$RESP"

# 5.3 按订单查询支付记录
RESP=$(curl -s -X GET "$BASE_URL/payments?page=1&size=10&orderId=1" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /payments?orderId=1 - 按订单查询支付" "$RESP"

# 5.4 支付记录详情
RESP=$(curl -s -X GET "$BASE_URL/payments/1" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /payments/1 - 支付记录详情" "$RESP"

# 5.5 退款(ADMIN)
if [ -n "$NEW_PAYMENT_ID" ] && [ "$NEW_PAYMENT_ID" != "null" ]; then
    RESP=$(curl -s -X PUT "$BASE_URL/payments/$NEW_PAYMENT_ID/refund" \
        -H "Authorization: Bearer $ADMIN_TOKEN")
    assert_success "PUT /payments/$NEW_PAYMENT_ID/refund - 退款(ADMIN)" "$RESP"
fi

# ================================================================
# 6. 订单状态管理 (管理端)
# ================================================================
section "6. 订单管理 - 管理端 (Orders Admin)"

# 6.1 管理员查看所有订单
RESP=$(curl -s -X GET "$BASE_URL/orders?page=1&size=10" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /orders - 全部订单列表(ADMIN)" "$RESP"

# 6.2 按用户筛选订单
RESP=$(curl -s -X GET "$BASE_URL/orders?page=1&size=10&userId=4" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /orders?userId=4 - 按用户筛选(ADMIN)" "$RESP"

# 6.3 关键词搜索订单
RESP=$(curl -s -G "$BASE_URL/orders" --data-urlencode "page=1" --data-urlencode "size=10" --data-urlencode "keyword=佳能" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /orders?keyword=佳能 - 关键词搜索(ADMIN)" "$RESP"

# 6.4 取消订单(USER)
if [ -n "$NEW_ORDER_ID" ] && [ "$NEW_ORDER_ID" != "null" ]; then
    RESP=$(curl -s -X PUT "$BASE_URL/orders/$NEW_ORDER_ID/cancel" \
        -H "Authorization: Bearer $USER_TOKEN")
    assert_success "PUT /orders/$NEW_ORDER_ID/cancel - 取消订单(USER)" "$RESP"
fi

# 6.5 创建一个新订单用于状态流转测试
RESP=$(curl -s -X POST "$BASE_URL/orders" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN" \
    -d '{
        "cameraId":14,"rentalType":1,
        "startDate":"2026-04-10","endDate":"2026-04-12",
        "pickupMethod":1,"remark":"状态流转测试"
    }')
assert_success "POST /orders - 创建新订单(状态流转)" "$RESP"
FLOW_ORDER_ID=$(echo "$RESP" | jq -r '.data.id' 2>/dev/null)

# 支付此订单
if [ -n "$FLOW_ORDER_ID" ] && [ "$FLOW_ORDER_ID" != "null" ]; then
    RESP=$(curl -s -X POST "$BASE_URL/payments?orderId=$FLOW_ORDER_ID&paymentMethod=2" \
        -H "Authorization: Bearer $USER_TOKEN")
    assert_success "POST /payments - 支付(状态流转)" "$RESP"

    # 管理员更新状态: 1(已支付待取) -> 2(租赁中)
    RESP=$(curl -s -X PUT "$BASE_URL/orders/$FLOW_ORDER_ID/status?status=2" \
        -H "Authorization: Bearer $ADMIN_TOKEN")
    assert_success "PUT /orders/$FLOW_ORDER_ID/status=2 - 确认取机(ADMIN)" "$RESP"

    # 2(租赁中) -> 3(待归还检查)
    RESP=$(curl -s -X PUT "$BASE_URL/orders/$FLOW_ORDER_ID/status?status=3" \
        -H "Authorization: Bearer $ADMIN_TOKEN")
    assert_success "PUT /orders/$FLOW_ORDER_ID/status=3 - 待归还检查(ADMIN)" "$RESP"
fi

# ================================================================
# 7. 归还检查模块 (维护员)
# ================================================================
section "7. 归还检查模块 (Returns)"

# 7.1 提交归还检查
if [ -n "$FLOW_ORDER_ID" ] && [ "$FLOW_ORDER_ID" != "null" ]; then
    RESP=$(curl -s -X POST "$BASE_URL/returns" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $MAINTAINER_TOKEN" \
        -d "{
            \"orderId\":$FLOW_ORDER_ID,
            \"appearanceCheck\":\"外观完好，无划痕磨损\",
            \"performanceCheck\":\"快门对焦正常，各功能正常\",
            \"accessoryCheck\":\"电池充电器镜头齐全\",
            \"damageFee\":0,
            \"checkResult\":1
        }")
    assert_success "POST /returns - 提交归还检查(MAINTAINER)" "$RESP"
fi

# 7.2 归还记录列表
RESP=$(curl -s -X GET "$BASE_URL/returns?page=1&size=10" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /returns - 归还记录列表" "$RESP"

# 7.3 按订单查询归还记录
RESP=$(curl -s -X GET "$BASE_URL/returns/order/1" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /returns/order/1 - 按订单查询归还记录" "$RESP"

# 7.4 归还记录详情
RESP=$(curl -s -X GET "$BASE_URL/returns/1" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /returns/1 - 归还记录详情" "$RESP"

# ================================================================
# 8. 设备维护模块 (维护员/管理员)
# ================================================================
section "8. 设备维护模块 (Maintenance)"

# 8.1 创建维护记录
RESP=$(curl -s -X POST "$BASE_URL/maintenance" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $MAINTAINER_TOKEN" \
    -d '{
        "cameraId":5,"maintenanceType":1,
        "maintenanceContent":"机身清洁保养，镜头擦拭，固件检查",
        "maintenanceCost":0,"maintenanceDate":"2026-03-15",
        "nextMaintenanceDate":"2026-06-15","status":1,
        "remark":"API测试维护记录"
    }')
assert_success "POST /maintenance - 创建维护记录(MAINTAINER)" "$RESP"

# 8.2 维护记录列表
RESP=$(curl -s -X GET "$BASE_URL/maintenance?page=1&size=10" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /maintenance - 维护记录列表" "$RESP"
LAST_MAINT_ID=$(echo "$RESP" | jq -r '.data.records[-1].id' 2>/dev/null)

# 8.3 按相机筛选
RESP=$(curl -s -X GET "$BASE_URL/maintenance?page=1&size=10&cameraId=1" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /maintenance?cameraId=1 - 按相机筛选" "$RESP"

# 8.4 按状态筛选
RESP=$(curl -s -X GET "$BASE_URL/maintenance?page=1&size=10&status=1" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /maintenance?status=1 - 按状态筛选(已完成)" "$RESP"

# 8.5 维护记录详情
RESP=$(curl -s -X GET "$BASE_URL/maintenance/1" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /maintenance/1 - 维护记录详情" "$RESP"

# 8.6 更新维护记录
if [ -n "$LAST_MAINT_ID" ] && [ "$LAST_MAINT_ID" != "null" ]; then
    RESP=$(curl -s -X PUT "$BASE_URL/maintenance/$LAST_MAINT_ID" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $MAINTAINER_TOKEN" \
        -d "{
            \"cameraId\":5,\"maintenanceType\":1,
            \"maintenanceContent\":\"机身清洁保养，镜头擦拭，固件已更新至最新版本\",
            \"maintenanceCost\":0,\"maintenanceDate\":\"2026-03-15\",
            \"nextMaintenanceDate\":\"2026-06-15\",\"status\":1,
            \"remark\":\"已更新维护内容\"
        }")
    assert_success "PUT /maintenance/$LAST_MAINT_ID - 更新维护记录" "$RESP"

    # 8.7 删除维护记录
    RESP=$(curl -s -X DELETE "$BASE_URL/maintenance/$LAST_MAINT_ID" \
        -H "Authorization: Bearer $MAINTAINER_TOKEN")
    assert_success "DELETE /maintenance/$LAST_MAINT_ID - 删除维护记录" "$RESP"
fi

# ================================================================
# 9. 用户管理模块 (管理员)
# ================================================================
section "9. 用户管理模块 (Users - ADMIN)"

# 9.1 用户列表
RESP=$(curl -s -X GET "$BASE_URL/users?page=1&size=10" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /users - 用户列表" "$RESP"

# 9.2 按关键词搜索
RESP=$(curl -s -G "$BASE_URL/users" --data-urlencode "page=1" --data-urlencode "size=10" --data-urlencode "keyword=王" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /users?keyword=王 - 按关键词搜索" "$RESP"

# 9.3 按角色筛选
RESP=$(curl -s -X GET "$BASE_URL/users?page=1&size=10&role=USER" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /users?role=USER - 按角色筛选" "$RESP"

RESP=$(curl -s -X GET "$BASE_URL/users?page=1&size=10&role=MAINTAINER" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /users?role=MAINTAINER - 按角色筛选(维护员)" "$RESP"

# 9.4 用户详情
RESP=$(curl -s -X GET "$BASE_URL/users/4" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /users/4 - 用户详情" "$RESP"

# 9.5 查找测试注册的用户
RESP=$(curl -s -X GET "$BASE_URL/users?page=1&size=100&keyword=testuser" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
TEST_USER_ID=$(echo "$RESP" | jq -r '.data.records[0].id' 2>/dev/null)

# 9.6 更新用户信息
if [ -n "$TEST_USER_ID" ] && [ "$TEST_USER_ID" != "null" ]; then
    RESP=$(curl -s -X PUT "$BASE_URL/users/$TEST_USER_ID" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -d "{\"realName\":\"测试用户(已更新)\",\"phone\":\"13999990099\"}")
    assert_success "PUT /users/$TEST_USER_ID - 更新用户(ADMIN)" "$RESP"

    # 9.7 禁用用户
    RESP=$(curl -s -X PUT "$BASE_URL/users/$TEST_USER_ID/status?status=0" \
        -H "Authorization: Bearer $ADMIN_TOKEN")
    assert_success "PUT /users/$TEST_USER_ID/status=0 - 禁用用户" "$RESP"

    # 9.8 启用用户
    RESP=$(curl -s -X PUT "$BASE_URL/users/$TEST_USER_ID/status?status=1" \
        -H "Authorization: Bearer $ADMIN_TOKEN")
    assert_success "PUT /users/$TEST_USER_ID/status=1 - 启用用户" "$RESP"

    # 9.9 删除用户
    RESP=$(curl -s -X DELETE "$BASE_URL/users/$TEST_USER_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN")
    assert_success "DELETE /users/$TEST_USER_ID - 删除用户(ADMIN)" "$RESP"
fi

# ================================================================
# 10. 统计模块
# ================================================================
section "10. 统计模块 (Stats)"

# 10.1 统计概览
RESP=$(curl -s -X GET "$BASE_URL/stats/overview")
assert_success "GET /stats/overview - 统计概览" "$RESP"

# 10.2 租赁趋势
RESP=$(curl -s -X GET "$BASE_URL/stats/rental-trend")
assert_success "GET /stats/rental-trend - 租赁趋势" "$RESP"

# 10.3 热门相机
RESP=$(curl -s -X GET "$BASE_URL/stats/popular-cameras")
assert_success "GET /stats/popular-cameras - 热门相机" "$RESP"

# ================================================================
# 11. 系统配置模块
# ================================================================
section "11. 系统配置模块 (Configs)"

# 11.1 配置列表
RESP=$(curl -s -X GET "$BASE_URL/configs" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /configs - 配置列表" "$RESP"

# 11.2 按Key获取配置
RESP=$(curl -s -X GET "$BASE_URL/configs/store_address" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
assert_success "GET /configs/store_address - 按Key获取" "$RESP"

# 11.3 创建新配置
RESP=$(curl -s -X POST "$BASE_URL/configs" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $ADMIN_TOKEN" \
    -d '{"configKey":"test_config_api","configValue":"test_value_123","configDesc":"API测试配置项"}')
assert_success "POST /configs - 创建配置(ADMIN)" "$RESP"

# 获取新配置ID
RESP=$(curl -s -X GET "$BASE_URL/configs/test_config_api" \
    -H "Authorization: Bearer $ADMIN_TOKEN")
NEW_CONFIG_ID=$(echo "$RESP" | jq -r '.data.id' 2>/dev/null)

# 11.4 更新配置
if [ -n "$NEW_CONFIG_ID" ] && [ "$NEW_CONFIG_ID" != "null" ]; then
    RESP=$(curl -s -X PUT "$BASE_URL/configs/$NEW_CONFIG_ID" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -d '{"configKey":"test_config_api","configValue":"test_value_456_updated","configDesc":"API测试配置项(已更新)"}')
    assert_success "PUT /configs/$NEW_CONFIG_ID - 更新配置(ADMIN)" "$RESP"

    # 11.5 删除配置
    RESP=$(curl -s -X DELETE "$BASE_URL/configs/$NEW_CONFIG_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN")
    assert_success "DELETE /configs/$NEW_CONFIG_ID - 删除配置(ADMIN)" "$RESP"
fi

# ================================================================
# 12. 权限验证 (越权测试)
# ================================================================
section "12. 权限验证 (权限边界测试)"

# 12.1 普通用户不能访问用户管理
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X GET "$BASE_URL/users?page=1&size=10" \
    -H "Authorization: Bearer $USER_TOKEN")
assert_http_not_200 "普通用户不能访问用户管理" "$HTTP_CODE"

# 12.2 普通用户不能创建相机
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$BASE_URL/cameras" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN" \
    -d '{"name":"test","brand":"test","model":"test","categoryId":1,"dailyPrice":100,"deposit":500}')
assert_http_not_200 "普通用户不能创建相机" "$HTTP_CODE"

# 12.3 普通用户不能更新订单状态
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X PUT "$BASE_URL/orders/1/status?status=2" \
    -H "Authorization: Bearer $USER_TOKEN")
assert_http_not_200 "普通用户不能更新订单状态" "$HTTP_CODE"

# 12.4 普通用户不能创建维护记录
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$BASE_URL/maintenance" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN" \
    -d '{"cameraId":1,"maintenanceType":1,"maintenanceContent":"test","maintenanceDate":"2026-03-15"}')
assert_http_not_200 "普通用户不能创建维护记录" "$HTTP_CODE"

# ================================================================
# 最终清理: 完成状态流转订单
# ================================================================
if [ -n "$FLOW_ORDER_ID" ] && [ "$FLOW_ORDER_ID" != "null" ]; then
    RESP=$(curl -s -X PUT "$BASE_URL/orders/$FLOW_ORDER_ID/status?status=4" \
        -H "Authorization: Bearer $ADMIN_TOKEN")
    assert_success "PUT /orders/$FLOW_ORDER_ID/status=4 - 订单完成(ADMIN)" "$RESP"
fi

# ================================================================
# 测试报告
# ================================================================
echo ""
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📊 测试报告${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "  总计: ${TOTAL} 个测试"
echo -e "  ${GREEN}通过: ${PASS} ✅${NC}"
echo -e "  ${RED}失败: ${FAIL} ❌${NC}"
echo ""
if [ "$FAIL" -eq 0 ]; then
    echo -e "${GREEN}🎉 全部测试通过!${NC}"
else
    echo -e "${RED}⚠️  有 ${FAIL} 个测试失败，请检查上方输出!${NC}"
fi
echo ""
