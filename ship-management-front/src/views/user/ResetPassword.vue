<script setup>
/**
 * @file 重置密码页面组件
 * @description 提供用户通过邮箱验证码重置密码的功能，无需登录即可访问
 * 使用 AuthShell + AuthHeroPanel 统一布局
 */

import { ref, reactive, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { useRouter } from 'vue-router'
import { sendCodeService, resetPasswordByEmailService } from '@/api/user'
import logo from '@/assets/logo.jpg'
import AuthShell from '@/components/auth/AuthShell.vue'
import AuthHeroPanel from '@/components/auth/AuthHeroPanel.vue'
import '@/styles/auth-page.css'

const router = useRouter()

/* ---- 表单状态 ---- */
const form = reactive({
  email: '',
  code: '',
  newPassword: '',
  confirmPassword: ''
})

const timer = ref(0)
const sendingCode = ref(false)
const submitting = ref(false)
const showPassword = ref(false)
const isTyping = ref(false)
const formRef = ref()

/* ---- 输入状态检测 (驱动角色动画) ---- */
let typingTimeout = null
watch(
  [() => form.email, () => form.code, () => form.newPassword, () => form.confirmPassword],
  () => {
    isTyping.value = true
    clearTimeout(typingTimeout)
    typingTimeout = setTimeout(() => { isTyping.value = false }, 500)
  }
)

/* ---- 底部链接 ---- */
const footerLinks = [
  { text: '隐私协议', href: '#' },
  { text: '使用条款', href: '#' }
]

/* ---- 表单校验规则 ---- */
const rules = {
  email: [
    { required: true, type: 'email', message: '请输入正确的邮箱地址', trigger: 'blur' }
  ],
  code: [
    { required: true, message: '请输入邮箱验证码', trigger: 'blur' }
  ],
  newPassword: [
    { required: true, message: '请输入新密码', trigger: 'blur' },
    { min: 6, message: '密码长度至少6位', trigger: 'blur' }
  ],
  confirmPassword: [
    {
      validator: (_, value, callback) => {
        if (value !== form.newPassword) {
          callback(new Error('两次输入的密码不一致'))
        } else {
          callback()
        }
      },
      trigger: 'blur'
    }
  ]
}

/**
 * 发送邮箱验证码
 */
const sendEmailCode = async () => {
  await formRef.value.validateField('email')
  sendingCode.value = true
  try {
    await sendCodeService(form.email)
    ElMessage.success('验证码已发送至您的邮箱')
    timer.value = 60
    const interval = setInterval(() => {
      timer.value--
      if (timer.value <= 0) {
        clearInterval(interval)
        sendingCode.value = false
      }
    }, 1000)
  } catch (error) {
    console.error('发送验证码失败:', error)
    ElMessage.error('发送验证码失败，请稍后重试')
    sendingCode.value = false
  }
}

/**
 * 提交重置密码
 */
const handleSubmit = async () => {
  await formRef.value.validate()
  submitting.value = true
  try {
    await resetPasswordByEmailService({
      email: form.email,
      code: form.code,
      newPassword: form.newPassword
    })
    ElMessage.success('密码重置成功，请重新登录')
    router.push('/login')
  } catch (error) {
    console.error('重置密码失败:', error)
    if (error.response?.data?.message) {
      ElMessage.error(error.response.data.message)
    } else if (error.response?.status === 400) {
      ElMessage.error('请求参数错误，请检查邮箱和验证码')
    } else if (error.response?.status === 404) {
      ElMessage.error('用户不存在或验证码已过期')
    } else {
      ElMessage.error('密码重置失败，请稍后重试')
    }
  } finally {
    submitting.value = false
  }
}

const handleBackToLogin = () => {
  router.push('/login')
}
</script>

<template>
  <AuthShell>
    <template #hero>
      <AuthHeroPanel
        mode="reset"
        :logo-src="logo"
        brand-name="船舶管理系统"
        :is-typing="isTyping"
        :show-password="showPassword"
        :password-length="form.newPassword.length"
        :footer-links="footerLinks"
      />
    </template>

    <template #form>
      <div class="auth-form-panel">
        <div class="auth-form-panel__inner">
          <!-- 标题 -->
          <div class="auth-form-panel__header">
            <h2>重置密码</h2>
            <p>通过邮箱验证找回您的账户密码</p>
          </div>

          <!-- 表单 -->
          <el-form
            ref="formRef"
            :model="form"
            :rules="rules"
            size="large"
            class="auth-form-panel__form"
          >
            <!-- 邮箱 -->
            <el-form-item prop="email" label="邮箱地址">
              <el-input
                v-model="form.email"
                type="email"
                placeholder="请输入您的邮箱地址"
                class="auth-field__input"
              />
            </el-form-item>

            <!-- 验证码 -->
            <el-form-item prop="code" label="验证码">
              <el-input
                v-model="form.code"
                placeholder="请输入邮箱验证码"
                class="auth-field__input auth-field__input--code"
              >
                <template #append>
                  <button
                    type="button"
                    class="auth-field__code-btn"
                    :disabled="timer > 0 || !form.email || sendingCode"
                    @click="sendEmailCode"
                  >
                    {{ timer > 0 ? `${timer}s 后重试` : '获取验证码' }}
                  </button>
                </template>
              </el-input>
            </el-form-item>

            <!-- 新密码 -->
            <el-form-item prop="newPassword" label="新密码">
              <el-input
                v-model="form.newPassword"
                :type="showPassword ? 'text' : 'password'"
                placeholder="请输入新密码（至少6位）"
                class="auth-field__input"
              >
                <template #suffix>
                  <button
                    type="button"
                    class="auth-field__toggle"
                    @click="showPassword = !showPassword"
                  >
                    <svg v-if="showPassword" xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                    <svg v-else xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"/><line x1="1" y1="1" x2="23" y2="23"/></svg>
                  </button>
                </template>
              </el-input>
            </el-form-item>

            <!-- 确认密码 -->
            <el-form-item prop="confirmPassword" label="确认密码">
              <el-input
                v-model="form.confirmPassword"
                :type="showPassword ? 'text' : 'password'"
                placeholder="请再次输入新密码"
                class="auth-field__input"
              />
            </el-form-item>

            <!-- 提交按钮 -->
            <el-button
              class="auth-form-panel__submit"
              :loading="submitting"
              :disabled="submitting"
              @click="handleSubmit"
            >
              重置密码
            </el-button>

            <!-- 分隔线 -->
            <div class="auth-form-panel__divider"><span>或者</span></div>

            <!-- 返回登录 -->
            <button type="button" class="auth-mode-toggle" @click="handleBackToLogin">
              ← 返回登录
            </button>
          </el-form>
        </div>
      </div>
    </template>
  </AuthShell>
</template>
