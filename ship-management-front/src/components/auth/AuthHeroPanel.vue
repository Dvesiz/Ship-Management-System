<script setup>
import AnimatedCharacters from './AnimatedCharacters.vue'

defineProps({
  mode: { type: String, default: 'login' },
  logoSrc: { type: String, required: true },
  brandName: { type: String, default: '船舶管理系统' },
  isTyping: { type: Boolean, default: false },
  showPassword: { type: Boolean, default: false },
  passwordLength: { type: Number, default: 0 },
  footerLinks: { type: Array, default: () => [] }
})
</script>

<template>
  <section class="auth-hero">
    <!-- 顶部 Logo -->
    <div class="auth-hero__top">
      <div class="auth-hero__brand">
        <img :src="logoSrc" :alt="brandName" class="auth-hero__brand-logo" />
        <span class="auth-hero__brand-name">{{ brandName }}</span>
      </div>
    </div>

    <!-- 中间 动画角色 -->
    <div class="auth-hero__center">
      <AnimatedCharacters
        :is-typing="isTyping"
        :show-password="showPassword"
        :password-length="passwordLength"
      />
    </div>

    <!-- 底部 链接 -->
    <div class="auth-hero__footer">
      <a
        v-for="link in footerLinks"
        :key="link.text"
        :href="link.href"
        class="auth-hero__footer-link"
      >
        {{ link.text }}
      </a>
    </div>

    <!-- 装饰元素 -->
    <div class="auth-hero__grid-overlay" />
    <div class="auth-hero__blob auth-hero__blob--1" />
    <div class="auth-hero__blob auth-hero__blob--2" />
  </section>
</template>
