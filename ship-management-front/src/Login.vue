<script setup>
/**
 * @file 登录/注册页面组件
 * @description 提供用户注册和登录功能，支持账号密码登录和邮箱验证码登录，集成 Cloudflare Turnstile 人机验证
 * @author Dvesiz
 * @date 2025
 */

import { computed, nextTick, onBeforeUnmount, onMounted, reactive, ref, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { useRouter } from 'vue-router'
import { useTokenStore } from '@/stores/token'
import { useUserStore } from '@/stores/user'
import logo from '@/assets/logo.jpg'
import AuthShell from '@/components/auth/AuthShell.vue'
import AuthHeroPanel from '@/components/auth/AuthHeroPanel.vue'
import AuthFormPanel from '@/components/auth/AuthFormPanel.vue'
import './styles/auth-page.css'

import {
  sendCodeService,
  userRegisterService,
  userLoginService,
  userLoginByEmailService
} from '@/api/user'

const router = useRouter()
const tokenStore = useTokenStore()
const userStore = useUserStore()

const isRegister = ref(false)
const loginType = ref('account')
const timer = ref(0)
const sendingCode = ref(false)
const submitting = ref(false)
const showPassword = ref(false)
const isTyping = ref(false)
const turnstileWidgetId = ref(null)
const turnstileToken = ref('')
const formPanelRef = ref()
const turnstileContainerId = 'turnstile-container'

const form = reactive({
  username: '',
  password: '',
  confirmPassword: '',
  email: '',
  code: ''
})

const currentMode = computed(() => (isRegister.value ? 'register' : 'login'))
const footerLinks = [
  { text: '隐私政策', href: '#' },
  { text: '服务条款', href: '#' }
]

const rules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' }
  ],
  confirmPassword: [
    {
      validator: (_, v, cb) => v === form.password ? cb() : cb(new Error('两次密码不一致')),
      trigger: 'blur'
    }
  ],
  email: [{ required: true, type: 'email', message: '邮箱格式错误', trigger: 'blur' }],
  code: [{ required: true, message: '请输入邮箱验证码', trigger: 'blur' }]
}

let codeInterval = null

const setTypingState = () => {
  isTyping.value = Boolean(form.username || form.email || form.code || form.password)
}

const clearCodeInterval = () => {
  if (codeInterval) {
    clearInterval(codeInterval)
    codeInterval = null
  }
}

const loadTurnstileScript = () => {
  return new Promise((resolve, reject) => {
    if (window.turnstile) {
      resolve()
      return
    }

    const script = document.createElement('script')
    script.src = 'https://challenges.cloudflare.com/turnstile/v0/api.js'
    script.async = true
    script.defer = true
    script.onload = resolve
    script.onerror = reject
    document.head.appendChild(script)
  })
}

const renderTurnstile = () => {
  if (!window.turnstile || turnstileWidgetId.value || isRegister.value) return

  const container = document.getElementById(turnstileContainerId)
  if (!container) return

  container.innerHTML = ''
  turnstileWidgetId.value = window.turnstile.render(`#${turnstileContainerId}`, {
    sitekey: import.meta.env.VITE_TURNSTILE_SITE_KEY || '',
    theme: 'light',
    callback: (token) => {
      turnstileToken.value = token
    },
    'error-callback': () => {
      ElMessage.error('人机验证失败，请刷新重试')
      turnstileToken.value = ''
    },
    'expired-callback': () => {
      turnstileToken.value = ''
      ElMessage.warning('验证已过期，请重新验证')
    }
  })
}

const resetTurnstile = () => {
  if (turnstileWidgetId.value !== null && window.turnstile) {
    window.turnstile.reset(turnstileWidgetId.value)
  }
  turnstileToken.value = ''
  turnstileWidgetId.value = null
}

const sendEmailCode = async () => {
  try {
    await formPanelRef.value?.validateField?.('email')
  } catch {
    return
  }

  sendingCode.value = true
  try {
    await sendCodeService(form.email)
    ElMessage.success('验证码已发送')
    timer.value = 60
    clearCodeInterval()
    codeInterval = setInterval(() => {
      timer.value--
      if (timer.value <= 0) {
        timer.value = 0
        sendingCode.value = false
        clearCodeInterval()
      }
    }, 1000)
  } catch (error) {
    ElMessage.error('发送验证码失败，请稍后重试')
    sendingCode.value = false
  }
}

const handleSubmit = async () => {
  await formPanelRef.value?.validate?.()

  submitting.value = true
  try {
    let token = ''

    if (isRegister.value) {
      await userRegisterService({ ...form })
      ElMessage.success('注册成功')
      isRegister.value = false
      loginType.value = 'account'
      formPanelRef.value?.resetFields?.()
      await nextTick()
      renderTurnstile()
      return
    }

    if (!turnstileToken.value) {
      ElMessage.warning('请先完成人机验证')
      submitting.value = false
      return
    }

    if (loginType.value === 'account') {
      const res = await userLoginService({
        username: form.username,
        password: form.password,
        turnstileToken: turnstileToken.value
      })
      token = res.data
    } else {
      const res = await userLoginByEmailService({
        email: form.email,
        code: form.code,
        turnstileToken: turnstileToken.value
      })
      token = res.data
    }

    tokenStore.setToken(token)
    await userStore.getUser()
    ElMessage.success('登录成功')
    router.push('/')
  } finally {
    submitting.value = false
    resetTurnstile()
    await nextTick()
    renderTurnstile()
  }
}

const toggleMode = () => {
  isRegister.value = !isRegister.value
  if (!isRegister.value) {
    loginType.value = 'account'
  }
  showPassword.value = false
  formPanelRef.value?.resetFields?.()
  clearCodeInterval()
  timer.value = 0
  sendingCode.value = false
}

const handleForgotPassword = () => {
  router.push('/reset-password')
}

watch(() => [form.username, form.email, form.password, form.code].join('|'), setTypingState)

watch(loginType, async (type) => {
  if (!formPanelRef.value) return
  showPassword.value = false

  if (type === 'email') {
    form.username = ''
    form.password = ''
    formPanelRef.value.clearValidate?.(['username', 'password'])
  } else {
    form.email = ''
    form.code = ''
    timer.value = 0
    sendingCode.value = false
    clearCodeInterval()
    formPanelRef.value.clearValidate?.(['email', 'code'])
  }

  setTypingState()
  await nextTick()
})

watch(isRegister, async () => {
  resetTurnstile()
  await nextTick()
  if (!isRegister.value) {
    renderTurnstile()
  }
})

onMounted(async () => {
  try {
    await loadTurnstileScript()
    await nextTick()
    renderTurnstile()
  } catch (error) {
    console.error('Failed to load Turnstile:', error)
    ElMessage.error('人机验证组件加载失败')
  }
})

onBeforeUnmount(() => {
  clearCodeInterval()
})
</script>

<template>
  <AuthShell>
    <template #hero>
      <AuthHeroPanel
        :mode="currentMode"
        :logo-src="logo"
        brand-name="船舶管理系统"
        :is-typing="isTyping"
        :show-password="showPassword"
        :password-length="form.password.length"
        :footer-links="footerLinks"
      />
    </template>

    <template #form>
      <AuthFormPanel
        ref="formPanelRef"
        class="auth-form-panel"
        :mode="currentMode"
        :login-type="loginType"
        :form="form"
        :rules="rules"
        :timer="timer"
        :sending-code="sendingCode"
        :submitting="submitting"
        :show-password="showPassword"
        :turnstile-container-id="turnstileContainerId"
        @update:login-type="loginType = $event"
        @update:show-password="showPassword = $event"
        @submit="handleSubmit"
        @send-code="sendEmailCode"
        @toggle-mode="toggleMode"
        @forgot-password="handleForgotPassword"
      />
    </template>
  </AuthShell>
</template>
