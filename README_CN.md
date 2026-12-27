# 船舶管理系统

[English](./README.md) | 中文

基于 Spring Boot 3 和 Vue 3 的前后端分离船舶管理系统，覆盖船舶档案、船员、航次、维修保养、燃油记录、证书到期提醒、站内消息和操作日志等日常管理功能。

![Vue 3](https://img.shields.io/badge/Vue-3.5-4FC08D?logo=vuedotjs&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.3-6DB33F?logo=springboot&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-6+-DC382D?logo=redis&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

## 界面预览

| | |
| :---: | :---: |
| <img src="https://github.com/user-attachments/assets/37e66d3e-4755-46b3-bc86-f55be8065cd0" alt="预览图 1" width="100%" /> | <img src="https://github.com/user-attachments/assets/fba76e08-67fc-4ece-88a8-056cfc943c60" alt="预览图 2" width="100%" /> |
| <img src="https://github.com/user-attachments/assets/6d6d4a86-0160-4574-920e-d27119ecae0b" alt="预览图 3" width="100%" /> | <img src="https://github.com/user-attachments/assets/bc371849-e073-4843-b206-16f0c30f9c83" alt="预览图 4" width="100%" /> |

## 功能范围

- **船舶与分类**：船舶档案增删改查、分类管理、状态跟踪（在役 / 维修中 / 停运 / 航行中）、图片上传（S3 / 阿里云 OSS）。
- **船员与航次**：船员信息及所属船舶分配、职位管理；航次计划、起止港口与航次状态跟踪。
- **维修与燃油**：维修记录和费用统计；燃油类型（HFO / MDO 等）、消耗量、供应商与成本记录。
- **证书与消息**：船舶证书档案与到期提醒；站内消息中心（轮询未读计数、多类型通知、已读/删除）。
- **权限与审计**：JWT + Redis 会话校验、`ADMIN` / `USER` 角色区分、邮箱验证码注册与找回密码、Cloudflare Turnstile 人机验证，以及基于 AOP + `@Async` 的操作日志记录。
- **批量操作与导出**：8 个业务模块支持批量删除；列表支持分页筛选和 Excel 导出，首页提供 ECharts 统计图表。
- **登录页重构**：登录与重置密码页面已拆分为 `src/components/auth/` 独立组件，配套 Vitest 基础测试。

## 技术栈

- **后端**（`ship-manage-backend/`）：Java 17、Spring Boot 3.3.0、MyBatis-Plus 3.5.7、MySQL 8、Redis、java-jwt 4.4.0、spring-security-crypto (BCrypt)、Spring AOP、Spring Mail (Resend SMTP)、AWS S3 SDK / 阿里云 OSS、Hutool 5.8.26、spring-dotenv
- **前端**（`ship-management-front/`）：Vue 3.5.24、Vite 7.2.4、Element Plus 2.13.0、Pinia 3.0.4、Vue Router 4.6.4、Axios 1.13.2、ECharts 6.0.0、xlsx 0.18.5、Vitest 3.2.4

## 目录结构

```text
.
├── ship-manage-backend/          # Spring Boot 后端
│   ├── src/main/java/com/dhy/shipmanagebackend/
│   │   ├── annotation/           # @OperLog 自定义注解
│   │   ├── aspect/               # 操作日志切面
│   │   ├── config/               # MyBatis-Plus / 拦截器配置
│   │   ├── controller/           # 12 个 REST 控制器
│   │   ├── dto/                  # BatchDeleteRequest 等
│   │   ├── entity/               # 实体类与 VO / Result
│   │   ├── exception/            # 全局异常处理
│   │   ├── interceptors/         # JWT + Redis 登录拦截器
│   │   ├── mapper/               # MyBatis-Plus Mapper
│   │   ├── service/              # 业务逻辑接口与实现
│   │   └── utils/                # JWT / BCrypt / S3 / OSS / Turnstile
│   ├── src/main/resources/
│   │   ├── application.yml       # 使用环境变量占位符
│   │   └── db/migration/         # V1__init_schema.sql, V2__add_new_features.sql
│   └── .env.example              # 后端环境变量模板
├── ship-management-front/        # Vue 3 前端
│   ├── src/
│   │   ├── api/                  # 接口封装
│   │   ├── components/           # 通用组件与 auth/ 登录页组件
│   │   ├── layout/               # 后台布局
│   │   ├── router/               # 路由与管理员权限守卫
│   │   ├── stores/               # Pinia store
│   │   ├── styles/               # 样式文件
│   │   ├── tests/                # Vitest 测试
│   │   ├── utils/                # Axios 与导出工具
│   │   └── views/                # 各业务页面
│   ├── .env.example              # 前端环境变量模板
│   └── vite.config.js            # 代理 /api -> http://localhost:8080
└── docs/plans/                   # 登录页重构设计记录
```

## 本地运行

需要本地已安装 JDK 17+、Maven 3.8+、Node.js 18+、MySQL 8.0+ 和 Redis 6+。

### 1. 初始化数据库

```sql
CREATE DATABASE ship_management CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

按顺序执行迁移脚本：

- `ship-manage-backend/src/main/resources/db/migration/V1__init_schema.sql`
- `ship-manage-backend/src/main/resources/db/migration/V2__add_new_features.sql`

> `V1__init_schema.sql` 中的初始管理员账号为 `admin` / `123456`（BCrypt 哈希）。

### 2. 配置环境变量并启动后端

```bash
cd ship-manage-backend
cp .env.example .env   # 填入数据库、Redis、邮件、S3、Turnstile 等实际配置
mvn spring-boot:run
```

默认监听 `http://localhost:8080`。`application.yml` 中的 JWT 过期时间单位为**小时**（默认 `12`），密钥通过 `JWT_SECRET` 环境变量传入（建议不少于 32 位）。

### 3. 启动前端

```bash
cd ship-management-front
cp .env.example .env   # 填入 VITE_TURNSTILE_SITE_KEY（如需开启人机验证）
npm install
npm run dev
```

访问 `http://localhost:5173`，Vite 会将 `/api` 请求代理到 `http://localhost:8080`。

### 4. 测试与构建

```bash
cd ship-management-front
npm test       # 运行 Vitest 单元测试
npm run build  # 生产构建
```

## 主要接口一览

认证接口（`/user`）：

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| POST | `/user/send-code` | 发送邮箱验证码 |
| POST | `/user/register` | 邮箱验证码注册 |
| POST | `/user/login` | 账号密码登录（含 Turnstile 校验） |
| POST | `/user/loginByEmail` | 邮箱验证码登录 |
| POST | `/user/reset-password` | 邮箱验证码重置密码 |
| GET | `/user/info` | 获取当前用户信息 |
| PUT | `/user/update` | 更新个人信息 |
| PATCH | `/user/password` | 修改密码 |
| PATCH | `/user/avatar` | 更新头像 |

批量删除接口：

| 模块 | 路径 | 请求体 |
| --- | --- | --- |
| 用户管理（管理员） | `DELETE /admin/user/batch` | `[1, 2, 3]`（会自动过滤当前用户） |
| 船舶 | `DELETE /ship/batch` | `{"ids": [1, 2, 3]}` |
| 船舶分类 | `DELETE /ship-categories/batch` | `{"ids": [1, 2, 3]}` |
| 船员 | `DELETE /crew/batch` | `{"ids": [1, 2, 3]}` |
| 航次 | `DELETE /voyages/batch` | `{"ids": [1, 2, 3]}` |
| 维修保养 | `DELETE /maintenance/batch` | `{"ids": [1, 2, 3]}` |
| 燃油记录 | `DELETE /fuel/batch` | `{"ids": [1, 2, 3]}` |
| 船舶证书 | `DELETE /certificate/batch` | `{"ids": [1, 2, 3]}` |

## 许可证

[MIT License](./LICENSE)
