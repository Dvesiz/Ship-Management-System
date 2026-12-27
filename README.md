<div align="center">

<br />

<img src="./ship-management-front/public/logo.png" alt="Ship Management System" width="84" />

# Ship Management System

**A full-stack fleet management console built with Spring Boot 3 and Vue 3**

[中文](./README_CN.md) · [Screenshots](#screenshots) · [Architecture](#architecture) · [Quick Start](#quick-start) · [API Reference](#api-reference)

<br />

![Vue](https://img.shields.io/badge/Vue-3.5-1B4965?style=flat-square&logo=vuedotjs&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.3-1B4965?style=flat-square&logo=springboot&logoColor=white)
![Java](https://img.shields.io/badge/Java-17-1B4965?style=flat-square&logo=openjdk&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.0-1B4965?style=flat-square&logo=mysql&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-6+-1B4965?style=flat-square&logo=redis&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-4A6572?style=flat-square)

<br />

<img src="https://github.com/user-attachments/assets/37e66d3e-4755-46b3-bc86-f55be8065cd0" alt="Main Dashboard Preview" width="100%" />

</div>

<br />

This repository brings vessel records, crew assignments, voyage scheduling, maintenance logs, fuel records, certificate expiry tracking, internal messaging, and audit logging into a single web console. The backend runs on Spring Boot 3, MyBatis-Plus, MySQL, and Redis; the frontend uses Vue 3, Element Plus, and ECharts.

---

## Screenshots

<table>
  <tr>
    <td width="50%" align="center">
      <img src="https://github.com/user-attachments/assets/fba76e08-67fc-4ece-88a8-056cfc943c60" alt="Preview 1" width="100%" />
    </td>
    <td width="50%" align="center">
      <img src="https://github.com/user-attachments/assets/6d6d4a86-0160-4574-920e-d27119ecae0b" alt="Preview 2" width="100%" />
    </td>
  </tr>
  <tr>
    <td colspan="2" align="center">
      <img src="https://github.com/user-attachments/assets/bc371849-e073-4843-b206-16f0c30f9c83" alt="Preview 3" width="100%" />
    </td>
  </tr>
</table>

---

## Modules

| Module | What it covers | Notes |
| --- | --- | --- |
| **Ships & Categories** | Vessel CRUD, categories, status tracking (in service / maintenance / idle / sailing), image uploads | S3 or Aliyun OSS, batch delete |
| **Crew** | Profiles, vessel assignment, role tracking (Captain, Chief Officer, Chief Engineer, etc.) | Filtering and batch delete |
| **Voyages** | Voyage scheduling, departure/arrival ports, status tracking (planned / active / completed) | Date filtering and batch delete |
| **Maintenance** | Maintenance logs, categories, cost recording and stats | Charts and batch delete |
| **Fuel Records** | HFO / MDO consumption, suppliers, and fuel cost logs | Batch delete and Excel export |
| **Certificates** | Vessel certificate records, status updates, and expiry reminders | Batch delete |
| **Message Center** | System, maintenance, voyage, and certificate notifications with read/delete actions | 30s unread count polling |
| **Operation Logs** | Async audit trail recorded via `@OperLog` AOP aspect and `@Async` | `ADMIN` only |
| **Users & Auth** | Password or email-code login, signup, password reset, and user role management | JWT + Redis + Turnstile |

> Login and password-reset views are split into `src/components/auth/` components with basic Vitest + `@vue/test-utils` tests.

---

## Architecture

```mermaid
flowchart LR
  subgraph Client["Frontend (Vue 3 + Vite)"]
    UI["Element Plus + ECharts"]
    AuthUI["auth/ Login & Reset Views"]
    Store["Pinia + Vue Router Guard"]
  end

  subgraph Server["Backend (Spring Boot 3)"]
    Interceptor["LoginInterceptor<br/>(JWT + Redis)"]
    Controller["REST Controllers (12)"]
    AOP["OperationLogAspect<br/>(@OperLog + @Async)"]
    Service["Service / MyBatis-Plus"]
  end

  subgraph Infra["Data & External Services"]
    MySQL[("MySQL 8")]
    Redis[("Redis 6+")]
    OSS["S3 / Aliyun OSS"]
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

## Tech Stack

<table>
  <thead>
    <tr>
      <th width="16%">Layer</th>
      <th>Packages & Versions</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>Backend</strong></td>
      <td>Java 17 · Spring Boot 3.3.0 · MyBatis-Plus 3.5.7 · MySQL 8 · Redis 6+ · java-jwt 4.4.0 · spring-security-crypto (BCrypt) · Spring AOP · Spring Mail · AWS S3 SDK 2.25.11 · Aliyun OSS 3.17.4 · Hutool 5.8.26 · spring-dotenv 4.0.0</td>
    </tr>
    <tr>
      <td><strong>Frontend</strong></td>
      <td>Vue 3.5.24 · Vite 7.2.4 · Element Plus 2.13.0 · Pinia 3.0.4 · Vue Router 4.6.4 · Axios 1.13.2 · ECharts 6.0.0 · xlsx 0.18.5 · vue-i18n 9.14.5 · Vitest 3.2.4 · Biome 2.3.11</td>
    </tr>
  </tbody>
</table>

---

## Quick Start

**Requirements**: JDK 17+, Maven 3.8+, Node.js 18+, MySQL 8.0+, and Redis 6+.

### 1. Database

```sql
CREATE DATABASE ship_management CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

Run the schema migrations in order:

```text
ship-manage-backend/src/main/resources/db/migration/V1__init_schema.sql
ship-manage-backend/src/main/resources/db/migration/V2__add_new_features.sql
```

`V1__init_schema.sql` seeds a default admin user: `admin` / `123456` (BCrypt hash).

### 2. Backend

```bash
cd ship-manage-backend
cp .env.example .env   # Fill in DB, Redis, mail, S3, and Turnstile settings
mvn spring-boot:run
```

Listens on `http://localhost:8080` by default. `jwt.expiration` is in **hours** (default `12`); set `JWT_SECRET` to a random string of at least 32 characters.

### 3. Frontend

```bash
cd ship-management-front
cp .env.example .env   # Set VITE_TURNSTILE_SITE_KEY if using Turnstile
npm install
npm run dev
```

Visit `http://localhost:5173`. Vite proxies `/api` requests to `http://localhost:8080`.

### 4. Tests & Build

```bash
cd ship-management-front
npm test       # Vitest unit tests
npm run build  # Production build
```

<details>
<summary><strong>Environment Variables</strong></summary>

<br />

| File | Variables | Purpose |
| --- | --- | --- |
| `ship-manage-backend/.env` | `DB_URL` / `DB_USERNAME` / `DB_PASSWORD` | MySQL connection |
| `ship-manage-backend/.env` | `REDIS_HOST` / `REDIS_PORT` / `REDIS_PASSWORD` | Redis connection |
| `ship-manage-backend/.env` | `JWT_SECRET` | JWT signing secret (≥ 32 chars) |
| `ship-manage-backend/.env` | `RESEND_API_KEY` / `RESEND_FROM_EMAIL` | Verification email sender (Resend SMTP) |
| `ship-manage-backend/.env` | `S3_ENDPOINT` / `S3_REGION` / `S3_ACCESS_KEY` / `S3_SECRET_KEY` / `S3_BUCKET_NAME` | Object storage settings |
| `ship-manage-backend/.env` | `TURNSTILE_SECRET_KEY` | Cloudflare Turnstile server secret |
| `ship-management-front/.env` | `VITE_TURNSTILE_SITE_KEY` | Cloudflare Turnstile public site key |

</details>

---

## Project Layout

```text
.
├── ship-manage-backend/
│   ├── src/main/java/com/dhy/shipmanagebackend/
│   │   ├── annotation/       # @OperLog annotation
│   │   ├── aspect/           # OperationLogAspect
│   │   ├── config/           # MyBatis-Plus and interceptor config
│   │   ├── controller/       # 12 REST controllers
│   │   ├── dto/              # BatchDeleteRequest
│   │   ├── entity/           # Entities, UserVO, Result wrapper
│   │   ├── exception/        # GlobalExceptionHandler
│   │   ├── interceptors/     # LoginInterceptor (JWT + Redis)
│   │   ├── mapper/           # MyBatis-Plus mappers
│   │   ├── service/          # Service interfaces and impls
│   │   └── utils/            # JWT, BCrypt, S3, OSS, Turnstile helpers
│   ├── src/main/resources/
│   │   ├── application.yml
│   │   └── db/migration/     # V1__init_schema.sql, V2__add_new_features.sql
│   └── .env.example
├── ship-management-front/
│   ├── src/
│   │   ├── api/              # API wrappers
│   │   ├── components/auth/  # Login & reset-password components
│   │   ├── layout/           # Admin shell layout
│   │   ├── router/           # Routes and role guard
│   │   ├── stores/           # Pinia stores
│   │   ├── styles/           # Global and auth-page styles
│   │   ├── tests/            # Vitest specs
│   │   ├── utils/            # Axios and export helpers
│   │   └── views/            # Business pages
│   ├── .env.example
│   └── vite.config.js
└── docs/plans/               # Login redesign notes
```

---

## API Reference

<details open>
<summary><strong>Auth & Profile (<code>/user</code>)</strong></summary>

<br />

| Method | Path | Description |
| --- | --- | --- |
| `POST` | `/user/send-code` | Send email verification code (60s cooldown, 5m TTL) |
| `POST` | `/user/register` | Register with email verification code |
| `POST` | `/user/login` | Username/password login (with Turnstile) |
| `POST` | `/user/loginByEmail` | Email verification code login |
| `POST` | `/user/reset-password` | Reset password via email code |
| `GET` | `/user/info` | Current user profile |
| `PUT` | `/user/update` | Update profile |
| `PATCH` | `/user/password` | Change password |
| `PATCH` | `/user/avatar` | Update avatar URL |

</details>

<details>
<summary><strong>Batch Delete (8 Modules)</strong></summary>

<br />

| Module | Endpoint | Body |
| --- | --- | --- |
| Users (Admin) | `DELETE /admin/user/batch` | `[1, 2, 3]` (skips current user) |
| Ships | `DELETE /ship/batch` | `{"ids": [1, 2, 3]}` |
| Categories | `DELETE /ship-categories/batch` | `{"ids": [1, 2, 3]}` |
| Crew | `DELETE /crew/batch` | `{"ids": [1, 2, 3]}` |
| Voyages | `DELETE /voyages/batch` | `{"ids": [1, 2, 3]}` |
| Maintenance | `DELETE /maintenance/batch` | `{"ids": [1, 2, 3]}` |
| Fuel Records | `DELETE /fuel/batch` | `{"ids": [1, 2, 3]}` |
| Certificates | `DELETE /certificate/batch` | `{"ids": [1, 2, 3]}` |

</details>

---

<div align="center">

<br />

Released under the [MIT License](./LICENSE) · [中文文档](./README_CN.md)

<br />

</div>
