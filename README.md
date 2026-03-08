# 相机租赁管理系统

> 毕业设计 · 黄慧茹 · 基于 Vue3 + Spring Boot 的相机租赁管理系统

## 📁 项目结构

```
├── backend/          # Spring Boot 后端
├── admin/            # 后台管理端 (art-design-pro)
├── frontend/         # 用户端前端 (Vite + Vue3 + Ant Design Vue)
├── start.sh          # 一键启动
├── stop.sh           # 一键停止
└── README.md
```

## 🚀 快速开始

### 环境要求

| 环境 | 版本 |
|------|------|
| JDK | 8+ |
| Maven | 3.6+ |
| Node.js | 18+ |
| MySQL | 8.0 |
| pnpm | 8+ |

### 1. 初始化数据库

```bash
mysql -u root -p < backend/sql/init.sql
mysql -u root -p camera_rental < backend/sql/data.sql
```

### 2. 配置数据库连接

编辑 `backend/src/main/resources/application.yml`，修改数据库连接信息。

### 3. 一键启动

```bash
chmod +x start.sh stop.sh
bash start.sh
```

### 4. 分别启动

```bash
# 后端
cd backend && mvn spring-boot:run

# 管理端
cd admin && pnpm dev

# 用户端
cd frontend && npm run dev
```

## 🔗 访问地址

| 服务 | 地址 |
|------|------|
| 后端 API | http://localhost:8080 |
| 管理端 | http://localhost:5173 |
| 用户端 | http://localhost:3000 |

## 👤 测试账号

| 角色 | 用户名 | 密码 |
|------|--------|------|
| 管理员 | admin | 123456 |
| 维护员 | maintainer1 | 123456 |
| 普通用户 | user1 | 123456 |

## 📋 功能模块

### 用户端
- 🏠 首页：Hero 展示、分类导航、热门推荐、平台优势
- 📷 相机列表：搜索/分类/品牌筛选、分页展示
- 🔍 相机详情：参数信息、价格展示、在线预约
- 📋 我的订单：订单状态 Tab、付款/取消操作
- 👤 个人中心：用户信息、快捷操作

### 管理端
- 📊 数据看板：统计概览、租赁趋势、热门排行
- 📷 相机管理：CRUD、分类管理
- 📋 订单管理：状态流转（待付款→已付款→使用中→待归还→已完成）
- 🔧 设备管理：归还检查、维护记录
- 💳 财务管理：支付记录、退款操作
- ⚙️ 系统设置：配置管理

### 后端 API
- JWT 三角色权限：ADMIN / MAINTAINER / USER
- RESTful API 设计
- MyBatis-Plus 分页查询
- 统一响应封装 + 全局异常处理

## 🛠️ 技术栈

| 层次 | 技术 |
|------|------|
| 后端 | Spring Boot 2.7 + MyBatis-Plus + Spring Security + JWT |
| 管理端 | Vue 3 + Vite + Element Plus + TypeScript (art-design-pro) |
| 用户端 | Vue 3 + Vite + Ant Design Vue + TypeScript |
| 数据库 | MySQL 8.0 |
| 设计风格 | 自然摄影风（暖色调 #c8956c） |
