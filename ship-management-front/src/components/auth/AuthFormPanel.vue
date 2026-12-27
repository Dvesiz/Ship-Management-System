<script setup>
import { computed, ref } from 'vue'
import { User, Lock, Message, Key, View, Hide, Right, Promotion } from '@element-plus/icons-vue'
import logo from '@/assets/logo.jpg'

const props = defineProps({
  mode: {
    type: String,
    default: 'login'
  },
  loginType: {
    type: String,
    default: 'account'
  },
  form: {
    type: Object,
    required: true
  },
  rules: {
    type: Object,
    required: true
  },
  timer: {
    type: Number,
    default: 0
  },
  sendingCode: {
    type: Boolean,
    default: false
  },
  submitting: {
    type: Boolean,
    default: false
  },
  showPassword: {
    type: Boolean,
    default: false
  },
  turnstileContainerId: {
    type: String,
    default: 'turnstile-container'
  }
})

const emit = defineEmits([
  'update:loginType',
  'update:showPassword',
  'submit',
  'send-code',
  'toggle-mode',
  'forgot-password'
])

const formRef = ref()

const isRegister = computed(() => props.mode === 'register')
const isAccountLogin = computed(() => !isRegister.value && props.loginType === 'account')
const isEmailLogin = computed(() => !isRegister.value && props.loginType === 'email')

const panelTitle = computed(() => {
  if (isRegister.value) return '创建账号'
  if (isEmailLogin.value) return '邮箱验证码登录'
  return '欢迎回来'
})

const panelDescription = computed(() => {
  if (isRegister.value) return '注册后即可开始管理船舶业务与协同流程'
  if (isEmailLogin.value) return '输入邮箱并完成验证码校验，快速进入系统'
  return '请输入账号信息，进入船舶管理系统'
})

const togglePassword = () => {
  emit('update:showPassword', !props.showPassword)
}

const switchLoginType = (type) => {
  emit('update:loginType', type)
}

const validate = async () => formRef.value?.validate()
const resetFields = () => formRef.value?.resetFields()
const clearValidate = (fields) => formRef.value?.clearValidate(fields)
const validateField = (field) => formRef.value?.validateField(field)

defineExpose({
  validate,
  resetFields,
  clearValidate,
  validateField,
  formRef
})
</script>

<template>
  <section class="auth-form-panel">
    <div class="auth-form-panel__inner">
      <div class="auth-form-panel__mobile-brand">
        <img :src="logo" alt="船舶管理系统" />
        <span>船舶管理系统</span>
      </div>

      <div class="auth-form-panel__header">
        <p class="auth-form-panel__kicker">SHIP MANAGEMENT PORTAL</p>
        <h2>{{ panelTitle }}</h2>
        <p>{{ panelDescription }}</p>
      </div>

      <div v-if="!isRegister" class="auth-form-panel__switches">
        <button
          type="button"
          class="auth-form-panel__switch"
          :class="{ 'is-active': loginType === 'account' }"
          @click="switchLoginType('account')"
        >
          <el-icon><User /></el-icon>
          <span>账号密码登录</span>
        </button>
        <button
          type="button"
          class="auth-form-panel__switch"
          :class="{ 'is-active': loginType === 'email' }"
          @click="switchLoginType('email')"
        >
          <el-icon><Promotion /></el-icon>
          <span>邮箱验证码登录</span>
        </button>
      </div>

      <el-form ref="formRef" :model="form" :rules="rules" class="auth-form-panel__form" label-position="top">
        <el-form-item v-if="isRegister || isAccountLogin" prop="username" class="auth-field">
          <template #label>用户名</template>
          <el-input
            v-model="form.username"
            placeholder="请输入用户名"
            :prefix-icon="User"
            size="large"
            class="auth-field__input"
          />
        </el-form-item>

        <el-form-item v-if="isRegister || isAccountLogin" prop="password" class="auth-field">
          <template #label>密码</template>
          <el-input
            v-model="form.password"
            :type="showPassword ? 'text' : 'password'"
            placeholder="请输入密码"
            :prefix-icon="Lock"
            size="large"
            class="auth-field__input"
          >
            <template #suffix>
              <button
                type="button"
                class="auth-field__toggle"
                :aria-label="showPassword ? '隐藏密码' : '显示密码'"
                @click="togglePassword"
              >
                <el-icon><Hide v-if="showPassword" /><View v-else /></el-icon>
              </button>
            </template>
          </el-input>
        </el-form-item>

        <el-form-item v-if="isRegister" prop="confirmPassword" class="auth-field">
          <template #label>确认密码</template>
          <el-input
            v-model="form.confirmPassword"
            :type="showPassword ? 'text' : 'password'"
            placeholder="请再次输入密码"
            :prefix-icon="Lock"
            size="large"
            class="auth-field__input"
          />
        </el-form-item>

        <el-form-item v-if="isRegister || isEmailLogin" prop="email" class="auth-field">
          <template #label>邮箱</template>
          <el-input
            v-model="form.email"
            placeholder="请输入邮箱地址"
            :prefix-icon="Message"
            size="large"
            class="auth-field__input"
          />
        </el-form-item>

        <el-form-item v-if="isRegister || isEmailLogin" prop="code" class="auth-field">
          <template #label>邮箱验证码</template>
          <el-input
            v-model="form.code"
            placeholder="请输入邮箱验证码"
            :prefix-icon="Key"
            size="large"
            class="auth-field__input auth-field__input--code"
          >
            <template #append>
              <button
                type="button"
                class="auth-field__code-btn"
                :disabled="timer > 0 || !form.email || sendingCode"
                @click="emit('send-code')"
              >
                {{ timer > 0 ? `重新发送 ${timer}s` : sendingCode ? '发送中...' : '获取验证码' }}
              </button>
            </template>
          </el-input>
        </el-form-item>

        <div v-if="!isRegister" class="auth-form-panel__turnstile-wrap">
          <div :id="turnstileContainerId" class="auth-form-panel__turnstile"></div>
        </div>

        <div v-if="!isRegister" class="auth-form-panel__meta-row">
          <div class="auth-form-panel__remember">
            <span class="auth-form-panel__remember-dot"></span>
            <span>保持 30 天登录状态</span>
          </div>
          <button type="button" class="auth-form-panel__forgot" @click="emit('forgot-password')">
            忘记密码？
          </button>
        </div>

        <el-button
          type="primary"
          class="auth-form-panel__submit"
          :loading="submitting"
          @click="emit('submit')"
        >
          {{ isRegister ? '立即创建账号' : '进入船舶管理系统' }}
          <el-icon><Right /></el-icon>
        </el-button>
      </el-form>

      <div class="auth-form-panel__divider">
        <span>{{ isRegister ? '已有账户？' : '还没有账户？' }}</span>
      </div>

      <button type="button" class="auth-mode-toggle" @click="emit('toggle-mode')">
        {{ isRegister ? '返回登录' : '创建账号' }}
      </button>
    </div>
  </section>
</template>
