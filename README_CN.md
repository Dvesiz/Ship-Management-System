<div align="center">

<br />

<img src="./ship-management-front/public/logo.png" alt="Ship Management System" width="84" />

# 船舶管理系统

**面向船队日常调度的前后端分离业务后台**

[English](./README.md) · [界面预览](#界面预览) · [系统架构](#系统架构) · [快速启动](#快速启动) · [接口速查](#接口速查)

<br />

![Vue](https://img.shields.io/badge/Vue-3.5-1B4965?style=flat-square&logo=vuedotjs&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.3-1B4965?style=flat-square&logo=springboot&logoColor=white)
![Java](https://img.shields.io/badge/Java-17-1B4965?style=flat-square&logo=openjdk&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.0-1B4965?style=flat-square&logo=mysql&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-6+-1B4965?style=flat-square&logo=redis&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-4A6572?style=flat-square)

<br />

<img src="https://github.com/user-attachments/assets/37e66d3e-4755-46b3-bc86-f55be8065cd0" alt="系统主界面预览" width="100%" />

</div>

<br />

这个项目把船舶档案、船员分配、航次计划、维修记录、燃油台账、证书到期提醒、站内消息和操作日志收进了同一个后台里。后端用 Spring Boot 3 + MyBatis-Plus + MySQL + Redis，前端用 Vue 3 + Element Plus + ECharts，没有花哨的中间层，适合直接本地跑起来或者二次开发。

---

## 界面预览

<table>
  <tr>
    <td width="50%" align="center">
      <img src="https://github.com/user-attachments/assets/fba76e08-67fc-4ece-88a8-056cfc943c60" alt="界面预览 1" width="100%" />
    </td>
    <td width="50%" align="center">
      <img src="https://github.com/user-attachments/assets/6d6d4a86-0160-4574-920e-d27119ecae0b" alt="界面预览 2" width="100%" />
    </td>
  </tr>
  <tr>
    <td colspan="2" align="center">
      <img src="https://github.com/user-attachments/assets/bc371849-e073-4843-b206-16f0c30f9c83" alt="界面预览 3" width="100%" />
    </td>
  </tr>
</table>

---

## 模块概览

| 模块 | 主要能力 | 权限 / 备注 |
| --- | --- | --- |
| **船舶与分类** | 档案 CRUD、分类维护、状态流转（在役 / 维修中 / 停运 / 航行中）、图片上传 | S3 / 阿里云 OSS，支持批量删除 |
| **船员管理** | 档案维护、船舶关联、职务管理（船长 / 大副 / 轮机长等） | 支持批量删除与条件筛选 |
| **航次记录** | 航次排期、起止港口、状态跟踪（计划中 / 执行中 / 已完成） | 支持批量删除与时间检索 |
| **维修保养** | 维修登记、类型分类、费用记录与统计 | 支持批量删除与图表汇总 |
| **燃油记录** | HFO / MDO 等油品消耗登记、供应商与成本记录 | 支持批量删除与 Excel 导出 |
| **证书管理** | 证书台账、到期状态更新与提醒 | 支持批量删除 |
| **消息中心** | 系统 / 维护 / 航次 / 证书多类型通知、已读标记、删除 | 30 秒轮询未读数 |
| **操作日志** | 基于 `@OperLog` AOP 切面与 `@Async` 异步入库，记录操作人、耗时与参数 | 仅 `ADMIN` 可见 |
| **用户与认证** | 账号密码 / 邮箱验证码登录、注册、重置密码、角色管理 | JWT + Redis + Turnstile |

> 登录页与重置密码页已拆分为 `src/components/auth/` 独立组件，配套 Vitest + `@vue/test-utils` 基础测试。

---

## 系统架构

```mermaid
flowchart LR
  subgraph Client["前端 (Vue 3 + Vite)"]
    UI["Element Plus + ECharts"]
    AuthUI["auth/ 登录与重置密码组件"]
    Store["Pinia + Vue Router 守卫"]
  end

  subgraph Server["后端 (Spring Boot 3)"]
    Interceptor["LoginInterceptor<br/>(JWT + Redis 校验)"]
    Controller["REST Controllers (12)"]
    AOP["OperationLogAspect<br/>(@OperLog + @Async)"]
    Service["Service / MyBatis-Plus"]
  end

  subgraph Infra["数据与外部服务"]
    MySQL[("MySQL 8")]
    Redis[("Redis 6+")]
    OSS["S3 / 阿里云 OSS"]
    Mail["Resend SMTP"]
    CF["Cloudflare Turnstile"]
  end

  Client -->|"/api -> localhost:8080"| Interceptor
  Interceptor --> Controller
  Controller --> AOP
  Controller --> Service
  Service --> MySQL
  Interceptor --> Redis
  Service --> OSS
  Service --> Mail
  Controller --> CF
```

---

## 技术栈

<table>
  <thead>
    <tr>
      <th width="16%">端</th>
      <th>组件与版本</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>后端</strong></td>
      <td>Java 17 · Spring Boot 3.3.0 · MyBatis-Plus 3.5.7 · MySQL 8 · Redis 6+ · java-jwt 4.4.0 · spring-security-crypto (BCrypt) · Spring AOP · Spring Mail · AWS S3 SDK 2.25.11 · Aliyun OSS 3.17.4 · Hutool 5.8.26 · spring-dotenv 4.0.0</td>
    </tr>
    <tr>
      <td><strong>前端</strong></td>
      <td>Vue 3.5.24 · Vite 7.2.4 · Element Plus 2.13.0 · Pinia 3.0.4 · Vue Router 4.6.4 · Axios 1.13.2 · ECharts 6.0.0 · xlsx 0.18.5 · vue-i18n 9.14.5 · Vitest 3.2.4 · Biome 2.3.11</td>
    </tr>
  </tbody>
</table>

---

## 快速启动

**环境要求**：JDK 17+、Maven 3.8+、Node.js 18+、MySQL 8.0+、Redis 6+

### 1. 初始化数据库

```sql
CREATE DATABASE ship_management CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

按顺序执行迁移脚本：

```text
ship-manage-backend/src/main/resources/db/migration/V1__init_schema.sql
ship-manage-backend/src/main/resources/db/migration/V2__add_new_features.sql
```

`V1__init_schema.sql` 会写入一个初始管理员账号：`admin` / `123456`（BCrypt 哈希）。

### 2. 启动后端

```bash
cd ship-manage-backend
cp .env.example .env   # 按需填写数据库、Redis、邮件、S3、Turnstile 配置
mvn spring-boot:run
```

服务默认监听 `http://localhost:8080`。`jwt.expiration` 单位为**小时**（默认 `12`），`JWT_SECRET` 建议不少于 32 个字符。

### 3. 启动前端

```bash
cd ship-management-front
cp .env.example .env   # 如启用人机验证，填入 VITE_TURNSTILE_SITE_KEY
npm install
npm run dev
```

打开 `http://localhost:5173`，Vite 会将 `/api` 请求代理到 `http://localhost:8080`。

### 4. 测试与构建

```bash
cd ship-management-front
npm test       # Vitest 单元测试
npm run build  # 生产构建
```

<details>
<summary><strong>环境变量参考</strong></summary>

<br />

| 文件 | 变量 | 说明 |
| --- | --- | --- |
| `ship-manage-backend/.env` | `DB_URL` / `DB_USERNAME` / `DB_PASSWORD` | MySQL 连接信息 |
| `ship-manage-backend/.env` | `REDIS_HOST` / `REDIS_PORT` / `REDIS_PASSWORD` | Redis 连接信息 |
| `ship-manage-backend/.env` | `JWT_SECRET` | JWT 签名密钥（建议 ≥ 32 位） |
| `ship-manage-backend/.env` | `RESEND_API_KEY` / `RESEND_FROM_EMAIL` | 验证码发信配置（Resend SMTP） |
| `ship-manage-backend/.env` | `S3_ENDPOINT` / `S3_REGION` / `S3_ACCESS_KEY` / `S3_SECRET_KEY` / `S3_BUCKET_NAME` | 对象存储配置 |
| `ship-manage-backend/.env` | `TURNSTILE_SECRET_KEY` | Cloudflare Turnstile 服务端密钥 |
| `ship-management-front/.env` | `VITE_TURNSTILE_SITE_KEY` | Cloudflare Turnstile 前端站点密钥 |

</details>

---

## 目录结构

```text
.
├── ship-manage-backend/
│   ├── src/main/java/com/dhy/shipmanagebackend/
│   │   ├── annotation/       # @OperLog 自定义注解
│   │   ├── aspect/           # OperationLogAspect 审计切面
│   │   ├── config/           # MyBatis-Plus 与拦截器配置
│   │   ├── controller/       # 12 个 REST 控制器
│   │   ├── dto/              # BatchDeleteRequest
│   │   ├── entity/           # 实体类、UserVO、Result
│   │   ├── exception/        # GlobalExceptionHandler
│   │   ├── interceptors/     # LoginInterceptor (JWT + Redis)
│   │   ├── mapper/           # MyBatis-Plus Mapper
│   │   ├── service/          # 业务接口与实现
│   │   └── utils/            # JWT / BCrypt / S3 / OSS / Turnstile
│   ├── src/main/resources/
│   │   ├── application.yml
│   │   └── db/migration/     # V1__init_schema.sql, V2__add_new_features.sql
│   └── .env.example
├── ship-management-front/
│   ├── src/
│   │   ├── api/              # 接口封装
│   │   ├── components/auth/  # 登录与重置密码拆分组件
│   │   ├── layout/           # 后台框架布局
│   │   ├── router/           # 路由与角色守卫
│   │   ├── stores/           # Pinia 状态管理
│   │   ├── styles/           # 全局与认证页样式
│   │   ├── tests/            # Vitest 用例
│   │   ├── utils/            # Axios 与导出工具
│   │   └── views/            # 业务视图
│   ├── .env.example
│   └── vite.config.js
└── docs/plans/               # 登录页重构设计记录
```

---

## 接口速查

<details open>
<summary><strong>认证与个人接口（<code>/user</code>）</strong></summary>

<br />

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| `POST` | `/user/send-code` | 发送邮箱验证码（60 秒防刷，5 分钟有效） |
| `POST` | `/user/register` | 邮箱验证码注册 |
| `POST` | `/user/login` | 账号密码登录（含 Turnstile 校验） |
| `POST` | `/user/loginByEmail` | 邮箱验证码登录 |
| `POST` | `/user/reset-password` | 邮箱验证码重置密码 |
| `GET` | `/user/info` | 获取当前登录用户信息 |
| `PUT` | `/user/update` | 更新个人资料 |
| `PATCH` | `/user/password` | 修改密码 |
| `PATCH` | `/user/avatar` | 更新头像 URL |

</details>

<details>
<summary><strong>批量删除接口（8 个模块）</strong></summary>

<br />

| 模块 | 路径 | 请求体 |
| --- | --- | --- |
| 用户管理（管理员） | `DELETE /admin/user/batch` | `[1, 2, 3]`（自动过滤当前用户） |
| 船舶 | `DELETE /ship/batch` | `{"ids": [1, 2, 3]}` |
| 船舶分类 | `DELETE /ship-categories/batch` | `{"ids": [1, 2, 3]}` |
| 船员 | `DELETE /crew/batch` | `{"ids": [1, 2, 3]}` |
| 航次 | `DELETE /voyages/batch` | `{"ids": [1, 2, 3]}` |
| 维修保养 | `DELETE /maintenance/batch` | `{"ids": [1, 2, 3]}` |
| 燃油记录 | `DELETE /fuel/batch` | `{"ids": [1, 2, 3]}` |
| 船舶证书 | `DELETE /certificate/batch` | `{"ids": [1, 2, 3]}` |

</details>

---

<div align="center">

<br />

基于 [MIT License](./LICENSE) 开源 · [English Documentation](./README.md)

<br />

</div>
