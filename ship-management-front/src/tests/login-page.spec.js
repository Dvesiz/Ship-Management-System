import { mount } from '@vue/test-utils'
import ElementPlus from 'element-plus'
import { nextTick } from 'vue'
import { describe, it, expect, beforeEach, vi } from 'vitest'

import Login from '@/Login.vue'

const pushMock = vi.fn()
const setTokenMock = vi.fn()
const getUserMock = vi.fn()

vi.mock('vue-router', () => ({
  useRouter: () => ({
    push: pushMock
  })
}))

vi.mock('@/stores/token', () => ({
  useTokenStore: () => ({
    setToken: setTokenMock
  })
}))

vi.mock('@/stores/user', () => ({
  useUserStore: () => ({
    getUser: getUserMock
  })
}))

vi.mock('@/api/user', () => ({
  sendCodeService: vi.fn(() => Promise.resolve({ code: 0 })),
  userRegisterService: vi.fn(() => Promise.resolve({ code: 0 })),
  userLoginService: vi.fn(() => Promise.resolve({ code: 0, data: 'token' })),
  userLoginByEmailService: vi.fn(() => Promise.resolve({ code: 0, data: 'token' }))
}))

describe('Login page redesign', () => {
  beforeEach(() => {
    pushMock.mockReset()
    setTokenMock.mockReset()
    getUserMock.mockReset()
    window.turnstile = {
      render: vi.fn(() => 'widget-id'),
      reset: vi.fn()
    }
  })

  const mountPage = () => mount(Login, {
    global: {
      plugins: [ElementPlus]
    }
  })

  it('renders the redesigned auth shell layout with hero and form panels', async () => {
    const wrapper = mountPage()
    await nextTick()

    expect(wrapper.find('.auth-shell').exists()).toBe(true)
    expect(wrapper.find('.auth-hero').exists()).toBe(true)
    expect(wrapper.find('.auth-form-panel').exists()).toBe(true)
  })

  it('shows account login by default and provides a secondary verification login action', async () => {
    const wrapper = mountPage()
    await nextTick()

    expect(wrapper.text()).toContain('欢迎回来')
    expect(wrapper.text()).toContain('账号密码登录')
    expect(wrapper.text()).toContain('邮箱验证码登录')
    expect(wrapper.find('#turnstile-container').exists()).toBe(true)
  })

  it('switches to register mode with register heading and hides turnstile area', async () => {
    const wrapper = mountPage()
    await nextTick()

    const toggle = wrapper.find('.auth-mode-toggle')
    await toggle.trigger('click')
    await nextTick()

    expect(wrapper.text()).toContain('创建账号')
    expect(wrapper.find('#turnstile-container').exists()).toBe(false)
  })
})
