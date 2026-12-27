# Ship Management System

[中文](./README_CN.md) | English

A full-stack ship management system built with Spring Boot 3 and Vue 3, covering fleet records, crew assignments, voyage scheduling, maintenance logs, fuel records, certificate expiry tracking, internal messages, and operation audit logs.

![Vue 3](https://img.shields.io/badge/Vue-3.5-4FC08D?logo=vuedotjs&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.3-6DB33F?logo=springboot&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-6+-DC382D?logo=redis&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

## Screenshots

| | |
| :---: | :---: |
| <img src="https://github.com/user-attachments/assets/37e66d3e-4755-46b3-bc86-f55be8065cd0" alt="Screenshot 1" width="100%" /> | <img src="https://github.com/user-attachments/assets/fba76e08-67fc-4ece-88a8-056cfc943c60" alt="Screenshot 2" width="100%" /> |
| <img src="https://github.com/user-attachments/assets/6d6d4a86-0160-4574-920e-d27119ecae0b" alt="Screenshot 3" width="100%" /> | <img src="https://github.com/user-attachments/assets/bc371849-e073-4843-b206-16f0c30f9c83" alt="Screenshot 4" width="100%" /> |

## Features

- **Ships & Categories**: Vessel CRUD, category management, status tracking (in service / maintenance / idle / sailing), and image upload via S3 or Aliyun OSS.
- **Crew & Voyages**: Crew profiles, vessel assignment, positions; voyage scheduling, departure/arrival ports, and status tracking.
- **Maintenance & Fuel**: Maintenance records and costs; fuel types (HFO, MDO, etc.), consumption, supplier, and cost records.
- **Certificates & Messages**: Certificate expiry reminders; internal message center with polling unread counts, read/delete actions, and multi-type notifications.
- **Auth & Audit Logs**: JWT + Redis session validation, `ADMIN` / `USER` roles, email verification codes for signup and password reset, Cloudflare Turnstile check, and async operation logging via AOP (`@OperLog` + `@Async`).
- **Batch Ops & Export**: Batch delete across 8 modules, paginated filtering, Excel export, and ECharts dashboards.
- **Redesigned Auth UI**: Login and reset-password views split into `src/components/auth/` components with basic Vitest coverage.

## Tech Stack

- **Backend** (`ship-manage-backend/`): Java 17, Spring Boot 3.3.0, MyBatis-Plus 3.5.7, MySQL 8, Redis, java-jwt 4.4.0, spring-security-crypto (BCrypt), Spring AOP, Spring Mail (Resend SMTP), AWS S3 SDK / Aliyun OSS, Hutool 5.8.26, spring-dotenv
- **Frontend** (`ship-management-front/`): Vue 3.5.24, Vite 7.2.4, Element Plus 2.13.0, Pinia 3.0.4, Vue Router 4.6.4, Axios 1.13.2, ECharts 6.0.0, xlsx 0.18.5, Vitest 3.2.4

## Project Layout

```text
.
├── ship-manage-backend/          # Spring Boot backend
│   ├── src/main/java/com/dhy/shipmanagebackend/
│   │   ├── annotation/           # @OperLog annotation
│   │   ├── aspect/               # Operation log AOP aspect
│   │   ├── config/               # MyBatis-Plus and interceptor config
│   │   ├── controller/           # 12 REST controllers
│   │   ├── dto/                  # BatchDeleteRequest, etc.
│   │   ├── entity/               # Entities, VO, Result wrapper
│   │   ├── exception/            # Global exception handler
│   │   ├── interceptors/         # JWT + Redis auth interceptor
│   │   ├── mapper/               # MyBatis-Plus mappers
│   │   ├── service/              # Service interfaces and impls
│   │   └── utils/                # JWT, BCrypt, S3, OSS, Turnstile helpers
│   ├── src/main/resources/
│   │   ├── application.yml       # Configured via env placeholders
│   │   └── db/migration/         # V1__init_schema.sql, V2__add_new_features.sql
│   └── .env.example              # Backend env template
├── ship-management-front/        # Vue 3 frontend
│   ├── src/
│   │   ├── api/                  # API wrappers
│   │   ├── components/           # Shared components and auth/ views
│   │   ├── layout/               # Admin layout
│   │   ├── router/               # Routes and admin guard
│   │   ├── stores/               # Pinia stores
│   │   ├── styles/               # Stylesheets
│   │   ├── tests/                # Vitest specs
│   │   ├── utils/                # Axios and export helpers
│   │   └── views/                # Feature pages
│   ├── .env.example              # Frontend env template
│   └── vite.config.js            # Proxies /api -> http://localhost:8080
└── docs/plans/                   # Login redesign notes
```

## Local Setup

Prerequisites: JDK 17+, Maven 3.8+, Node.js 18+, MySQL 8.0+, and Redis 6+.

### 1. Database

```sql
CREATE DATABASE ship_management CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

Run the migration scripts in order:

- `ship-manage-backend/src/main/resources/db/migration/V1__init_schema.sql`
- `ship-manage-backend/src/main/resources/db/migration/V2__add_new_features.sql`

> The seeded admin account in `V1__init_schema.sql` is `admin` / `123456` (BCrypt hash).

### 2. Backend

```bash
cd ship-manage-backend
cp .env.example .env   # Fill in DB, Redis, Mail, S3, and Turnstile values
mvn spring-boot:run
```

Runs on `http://localhost:8080` by default. `jwt.expiration` in `application.yml` is in **hours** (default `12`), and `JWT_SECRET` should be a random string of at least 32 characters.

### 3. Frontend

```bash
cd ship-management-front
cp .env.example .env   # Set VITE_TURNSTILE_SITE_KEY if using Turnstile
npm install
npm run dev
```

Open `http://localhost:5173`. Vite proxies `/api` requests to `http://localhost:8080`.

### 4. Tests & Build

```bash
cd ship-management-front
npm test       # Vitest unit tests
npm run build  # Production build
```

## Key Endpoints

Auth (`/user`):

| Method | Path | Description |
| --- | --- | --- |
| POST | `/user/send-code` | Send email verification code |
| POST | `/user/register` | Register with email code |
| POST | `/user/login` | Password login (with Turnstile) |
| POST | `/user/loginByEmail` | Email code login |
| POST | `/user/reset-password` | Reset password via email code |
| GET | `/user/info` | Get current user profile |
| PUT | `/user/update` | Update profile |
| PATCH | `/user/password` | Change password |
| PATCH | `/user/avatar` | Update avatar URL |

Batch delete:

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

## License

[MIT License](./LICENSE)
