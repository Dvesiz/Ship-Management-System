# 船舶管理系统登录页重构 Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 将当前 Vue 登录页重构为更接近 CareerCompass 参考页的双栏品牌登录页，在保留现有登录/注册/邮箱验证码登录/Turnstile 业务能力的前提下，实现高还原的布局层次、动画氛围和响应式体验。

**Architecture:** 采用“页面壳 + 左侧品牌展示区 + 右侧认证表单区 + 细粒度子组件”的结构。保留现有 `Login.vue` 作为认证入口与状态调度层，把视觉区、表单区、装饰动画、社交按钮拆分成可维护组件；动画优先使用 Vue 内置过渡与 CSS Keyframes，不新增重量级动画库。

**Tech Stack:** Vue 3 `<script setup>`、Vite、Element Plus、Pinia、Vue Router、现有用户 API、Cloudflare Turnstile、CSS 动画

---

## 方案总览

### 目标对齐
- **保留你的项目特征**：米色主题、船舶管理品牌、现有账号密码登录、邮箱验证码登录、注册、重置密码、Turnstile。
- **高还原参考页体验**：桌面端左右双栏、左侧品牌+插画/角色动画、右侧表单卡、输入聚焦联动、密码显隐、Google 风格的第二登录按钮、底部切换入口。
- **不照搬技术栈**：参考页是 Next.js + Firebase；你的项目是 Vue + Spring Boot。迁移的是页面架构、组件划分和视觉交互，不迁移其认证实现。

### 推荐迁移原则
1. **只迁移表现层，不迁移认证逻辑**。
2. **保留 `Login.vue` 作为业务编排层**，避免把登录、注册、验证码倒计时、Turnstile 状态打散。
3. **把视觉和表单拆组件**，否则当前 `Login.vue` 会继续膨胀。
4. **动画先用 CSS + Vue 状态驱动**，避免引入新依赖破坏现有工程稳定性。

---

### Task 1: 建立登录页新架构骨架

**Files:**
- Modify: `ship-management-front/src/Login.vue`
- Create: `ship-management-front/src/components/auth/AuthShell.vue`
- Create: `ship-management-front/src/components/auth/AuthHeroPanel.vue`
- Create: `ship-management-front/src/components/auth/AuthFormPanel.vue`
- Create: `ship-management-front/src/styles/auth-page.css`

**Step 1: 写出页面骨架设计注释**

在 `Login.vue` 顶部标出新的职责分层：
- 页面状态与登录逻辑仍在 `Login.vue`
- 左侧品牌展示在 `AuthHeroPanel.vue`
- 右侧表单展示在 `AuthFormPanel.vue`
- 总布局在 `AuthShell.vue`

**Step 2: 搭建最小壳组件**

`AuthShell.vue` 最小结构：
```vue
<template>
  <div class="auth-shell">
    <div class="auth-shell__hero">
      <slot name="hero" />
    </div>
    <div class="auth-shell__form">
      <slot name="form" />
    </div>
  </div>
</template>
```

**Step 3: 把 `Login.vue` 切换到壳组件结构**

目标结构：
```vue
<AuthShell>
  <template #hero>
    <AuthHeroPanel ... />
  </template>
  <template #form>
    <AuthFormPanel ... />
  </template>
</AuthShell>
```

**Step 4: 引入独立样式文件**

在 `Login.vue` 中引入：
```js
import './styles/auth-page.css'
```

**Step 5: 验证页面不报错**

Run: `npm run build`
Expected: 构建通过，登录页仍可正常打开

**Step 6: Commit**

```bash
git add ship-management-front/src/Login.vue ship-management-front/src/components/auth ship-management-front/src/styles/auth-page.css
git commit -m "refactor: split login page into auth shell components"
```

---

### Task 2: 迁移左侧品牌展示区（高还原参考页布局）

**Files:**
- Create: `ship-management-front/src/components/auth/AuthHeroPanel.vue`
- Modify: `ship-management-front/src/assets/`（如需新增船舶主题插画或 logo 资源）
- Modify: `ship-management-front/src/styles/auth-page.css`

**Step 1: 实现左侧布局结构**

`AuthHeroPanel.vue` 建议结构：
```vue
<template>
  <section class="auth-hero">
    <router-link to="/login" class="auth-hero__brand">
      <img :src="logo" alt="船舶管理系统" />
      <span>Ship Management</span>
    </router-link>

    <div class="auth-hero__visual">
      <div class="port-scene">
        <div class="port-scene__ship"></div>
        <div class="port-scene__waves"></div>
        <div class="port-scene__radar"></div>
      </div>
    </div>

    <div class="auth-hero__footer-links">
      <a href="#">隐私政策</a>
      <a href="#">服务条款</a>
    </div>
  </section>
</template>
```

**Step 2: 把参考页的“角色动画”改成你的项目语义**

不要照搬人物动画，改成船舶系统专属视觉：
- 船体轻微上下浮动
- 波浪水平流动
- 雷达脉冲扩散
- 浮动数据卡片（航次、船员、证书到期）缓慢漂移

**Step 3: 实现背景层次**

建议背景层：
- 主渐变底色：米白 → 暖灰蓝，贴合你的项目品牌
- 网格纹理蒙层
- 2~3 个模糊光斑
- 半透明玻璃数据浮层

**Step 4: 实现响应式规则**

- `lg` 以上显示完整左侧区
- 平板与手机隐藏左侧区
- 小屏把 logo 移到右侧表单顶部显示

**Step 5: 验证视觉区独立工作**

检查：
- 大屏左侧满高显示
- 动画不卡顿
- 暗/亮色仍能读清内容

**Step 6: Commit**

```bash
git add ship-management-front/src/components/auth/AuthHeroPanel.vue ship-management-front/src/styles/auth-page.css ship-management-front/src/assets
git commit -m "feat: add branded animated hero panel for auth page"
```

---

### Task 3: 迁移右侧表单容器与登录头部

**Files:**
- Create: `ship-management-front/src/components/auth/AuthFormPanel.vue`
- Modify: `ship-management-front/src/Login.vue`
- Modify: `ship-management-front/src/styles/auth-page.css`

**Step 1: 将表单壳从 `Login.vue` 中抽离**

`AuthFormPanel.vue` 接收 props：
```js
const props = defineProps({
  isRegister: Boolean,
  loginType: String,
  sendingCode: Boolean,
  submitting: Boolean,
  timer: Number,
  turnstileToken: String,
  form: Object,
  rules: Object
})
```

并通过 emits 抛出：
```js
const emit = defineEmits([
  'submit',
  'send-code',
  'toggle-mode',
  'switch-login-type',
  'forgot-password'
])
```

**Step 2: 统一头部文案逻辑**

建议映射：
- 登录：`欢迎回来` / `请输入账号信息进入船舶管理系统`
- 注册：`创建账号` / `注册后即可开始管理船舶业务`
- 邮箱登录：`邮箱验证码登录` / `验证码将发送至你的邮箱`

**Step 3: 保留现有业务分支**

表单组件只负责展示，不直接调用 API。所有以下逻辑继续保留在 `Login.vue`：
- `handleSubmit`
- `sendEmailCode`
- `toggleMode`
- `handleForgotPassword`
- Turnstile 的 `load/render/reset`
- 登录成功后的 token 保存与路由跳转

**Step 4: 建立统一卡片容器样式**

右侧建议使用：
- 居中纵向布局
- 最大宽度 `420px ~ 460px`
- 轻微毛玻璃/白底卡片
- 输入间距统一 `16px ~ 20px`

**Step 5: 验证功能未回归**

检查：
- 登录模式可用
- 注册模式可用
- 邮箱验证码可发送
- 忘记密码跳转正常

**Step 6: Commit**

```bash
git add ship-management-front/src/components/auth/AuthFormPanel.vue ship-management-front/src/Login.vue ship-management-front/src/styles/auth-page.css
git commit -m "refactor: extract auth form panel from login page"
```

---

### Task 4: 重做输入区交互，贴近参考页体验

**Files:**
- Modify: `ship-management-front/src/components/auth/AuthFormPanel.vue`
- Modify: `ship-management-front/src/styles/auth-page.css`

**Step 1: 统一输入控件样式层**

不要直接依赖默认 `el-input` 外观，给输入组件包一层：
```vue
<div class="auth-field">
  <label class="auth-field__label">邮箱</label>
  <el-input ... class="auth-field__input" />
</div>
```

**Step 2: 模拟参考页的圆角输入样式**

样式目标：
- 高度 `48px ~ 52px`
- 大圆角 `24px ~ 26px`
- 柔和边框
- 聚焦时边框高亮 + 外发光
- placeholder 更浅

**Step 3: 密码显隐按钮改造**

保留当前 `showPassword` 状态，但改成输入框内部右侧浮层按钮，样式更轻。

**Step 4: 输入联动左侧动画**

把 `isTyping`、`showPassword`、`password.length` 继续传给 `AuthHeroPanel.vue`：
- 聚焦输入时，左侧船体/波浪节奏增强
- 输入密码时，雷达/锁形状态高亮

**Step 5: 错误态视觉统一**

- 字段错误显示在输入框下方
- 表单整体错误继续显示为顶部/中部红色提示块
- 错误色不要太刺眼，和现有主题协调

**Step 6: Commit**

```bash
git add ship-management-front/src/components/auth/AuthFormPanel.vue ship-management-front/src/styles/auth-page.css
git commit -m "feat: enhance auth field interactions and visual states"
```

---

### Task 5: 保留并升级你现有的认证能力展示

**Files:**
- Modify: `ship-management-front/src/components/auth/AuthFormPanel.vue`
- Modify: `ship-management-front/src/Login.vue`

**Step 1: 登录主流程继续保留原有实现**

保留当前：
- 账号密码登录
- 邮箱验证码登录
- 注册
- Turnstile 校验

**Step 2: 重新组织视图切换，而不是改业务逻辑**

推荐改成三段式视图：
- `account-login`
- `email-login`
- `register`

由显示层决定显示哪些字段：
- 账号登录：`username + password + Turnstile`
- 邮箱登录：`email + code + Turnstile`
- 注册：`username + email + password + confirmPassword + code`

**Step 3: 为次级登录方式增加视觉分组**

在主登录按钮下面加一个分隔区：
```vue
<div class="auth-divider"><span>或使用其他方式</span></div>
```

下面放：
- 邮箱验证码登录切换按钮
- 未来可扩展的第三方登录按钮占位

**Step 4: 明确“参考页的 Google 按钮在你的项目中的迁移方式”**

因为你的项目目前没有 Google OAuth，建议：
- **方案 A（推荐）**：先做成“邮箱验证码登录”次按钮，视觉上复刻参考页的第二按钮位置和风格
- **方案 B**：保留按钮位但文案写“企业 SSO（预留）”并置灰
- 不建议直接做假 Google 登录按钮

**Step 5: Commit**

```bash
git add ship-management-front/src/components/auth/AuthFormPanel.vue ship-management-front/src/Login.vue
git commit -m "feat: restructure auth modes with reference-style secondary actions"
```

---

### Task 6: 实现动画系统而不引入新依赖

**Files:**
- Modify: `ship-management-front/src/components/auth/AuthHeroPanel.vue`
- Modify: `ship-management-front/src/styles/auth-page.css`

**Step 1: 编写基础关键帧**

建议关键帧：
```css
@keyframes floatY {}
@keyframes waveMove {}
@keyframes pulseRadar {}
@keyframes driftCard {}
@keyframes fadeSlideUp {}
```

**Step 2: 将动画绑定到具体元素**

- 船体：`floatY`
- 波浪：`waveMove`
- 雷达圆环：`pulseRadar`
- 数据卡：`driftCard`
- 表单容器首次进入：`fadeSlideUp`

**Step 3: 加入状态驱动类名**

根据 props 切换：
```vue
<section :class="['auth-hero', { 'is-typing': isTyping, 'is-secure': showPassword || passwordLength > 0 }]">
```

**Step 4: 控制动画强度**

要求：
- 默认动画缓慢、低频
- 输入时轻微增强
- 不做大位移，不影响阅读
- 尊重 `prefers-reduced-motion`

**Step 5: 验证性能**

检查：
- 只用 `transform/opacity`
- 不频繁触发布局重排
- 中端电脑下无明显掉帧

**Step 6: Commit**

```bash
git add ship-management-front/src/components/auth/AuthHeroPanel.vue ship-management-front/src/styles/auth-page.css
git commit -m "feat: add css-driven auth page animations"
```

---

### Task 7: 响应式与主题收口

**Files:**
- Modify: `ship-management-front/src/styles/auth-page.css`
- Modify: `ship-management-front/src/Login.vue`

**Step 1: 处理断点行为**

建议断点：
- `>= 1024px`：双栏
- `768px ~ 1023px`：单栏，保留顶部 logo 和部分浅背景装饰
- `< 768px`：纯表单优先，减少多余动画

**Step 2: 与现有主题系统对齐**

使用你项目已有 CSS 变量，例如：
- `--bg-primary`
- `--bg-secondary`
- `--text-primary`
- `--border-color`
- `--primary-color`（如无则新增统一命名）

**Step 3: 保留现有品牌一致性**

虽然是高还原参考布局，但颜色应改成你的系统语义：
- 米白 / 海雾蓝 / 深海军蓝 / 金色点缀
- 不建议直接复制参考页灰黑体系

**Step 4: 可访问性处理**

- 输入框有清晰 `label`
- 密码可见按钮有 `aria-label`
- 错误文案可读
- 焦点状态清晰

**Step 5: Commit**

```bash
git add ship-management-front/src/styles/auth-page.css ship-management-front/src/Login.vue
git commit -m "style: polish responsive auth layout and theme integration"
```

---

### Task 8: 回归验证与交付

**Files:**
- Test: `ship-management-front/src/Login.vue`
- Test: `ship-management-front/src/components/auth/AuthHeroPanel.vue`
- Test: `ship-management-front/src/components/auth/AuthFormPanel.vue`

**Step 1: 运行构建**

Run: `npm run build`
Expected: 构建成功，无语法错误

**Step 2: 手动回归登录页**

检查场景：
- 账号密码登录
- 邮箱验证码登录
- 注册
- 切换模式时 Turnstile 是否正确 reset
- 忘记密码跳转
- 动画是否在桌面端正常
- 移动端是否退化自然

**Step 3: 重点检查你的后端契约未被破坏**

确认：
- `sendCodeService`
- `userRegisterService`
- `userLoginService`
- `userLoginByEmailService`
- `tokenStore.setToken`
- `userStore.getUser`

全部仍按原逻辑执行。

**Step 4: 最终提交**

```bash
git add ship-management-front/src/Login.vue ship-management-front/src/components/auth ship-management-front/src/styles/auth-page.css
git commit -m "feat: redesign login page with branded dual-panel auth experience"
```

---

## 组件职责拆分建议

### `Login.vue`
只保留：
- 表单状态
- 登录/注册模式切换
- Turnstile 加载与重置
- API 调用
- 登录成功后的 token 和用户信息处理
- 向子组件传递状态和事件

### `AuthShell.vue`
只负责：
- 页面总体布局
- 桌面双栏 / 移动单栏切换

### `AuthHeroPanel.vue`
只负责：
- 品牌 logo
- 船舶主题插画/动画
- 页脚链接
- 输入联动反馈动画

### `AuthFormPanel.vue`
只负责：
- 标题文案
- 表单项展示
- 次级操作按钮
- 错误展示
- 事件抛出

---

## 与参考页的“可迁移映射表”

| 参考页能力 | 你的项目迁移方式 |
|---|---|
| Next.js 双栏登录布局 | Vue 组件化双栏布局 |
| 左侧人物动画 | 左侧船舶/海面/雷达数据动效 |
| Firebase 邮箱密码登录 | 保留现有 Spring Boot 登录接口 |
| Google 登录按钮 | 替换成邮箱验证码登录按钮或预留企业 SSO 按钮 |
| React Hook Form + Zod | 保留 Element Plus 表单校验 + 现有响应式状态 |
| 品牌 Logo + 法务链接 | 改成你的系统名称与站内政策页 |
| 角色跳转 | 保留你现有 `router.push('/')` 后由路由守卫处理 |

---

## 不建议做的事

- 不要把整个 `Login.vue` 一次性重写成 1 个超大组件
- 不要为了还原参考页引入 React 风格动画库
- 不要直接复制 Google 登录按钮文案却没有真实能力
- 不要破坏现有 Turnstile 流程
- 不要为了视觉还原丢掉你项目原有品牌色和业务入口

---

## 最终交付标准

完成后应满足：
1. 桌面端登录页为高还原参考页的双栏结构
2. 左侧具有船舶业务语义的连续轻动画
3. 右侧表单保留全部现有认证能力
4. 移动端退化自然、操作清晰
5. 不新增不必要依赖
6. `npm run build` 通过
7. 现有登录、注册、重置密码、验证码逻辑均不回归

Plan complete and saved to `docs/plans/2026-03-07-login-page-redesign.md`. Two execution options:

**1. Subagent-Driven (this session)** - I dispatch fresh subagent per task, review between tasks, fast iteration

**2. Parallel Session (separate)** - Open new session with executing-plans, batch execution with checkpoints

**Which approach?**
