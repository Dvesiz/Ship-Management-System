<script setup>
/**
 * 交互式航海角色动画组件
 * 船舶管理系统原创设计 — 四种独特几何形状
 *  ① 大蓝 Blob — 不对称波浪顶高个 (border-radius: 80px 35px 0 0)
 *  ② 红屋 Pentagon — 五边形/房子 (clip-path house)
 *  ③ 青丸 Circle — 正圆球 + 腮红
 *  ④ 金方 Square — 圆角矩形 + 嘴巴
 * 所有角色都会跟踪鼠标、眨眼、对输入做出反应
 */
import { ref, reactive, onMounted, onBeforeUnmount, computed, watch } from 'vue'

const props = defineProps({
  isTyping: { type: Boolean, default: false },
  showPassword: { type: Boolean, default: false },
  passwordLength: { type: Number, default: 0 }
})

/* ==================== 鼠标追踪 ==================== */
const mouse = reactive({ x: 0, y: 0 })
const onMouseMove = (e) => { mouse.x = e.clientX; mouse.y = e.clientY }
onMounted(() => window.addEventListener('mousemove', onMouseMove))
onBeforeUnmount(() => window.removeEventListener('mousemove', onMouseMove))

/* ==================== 角色引用 ==================== */
const blobRef = ref(null)
const pentRef = ref(null)
const circRef = ref(null)
const sqRef = ref(null)

/* ==================== 眨眼 ==================== */
const blobBlink = ref(false)
const sqBlink = ref(false)
let blobBlinkT = null
let sqBlinkT = null

const setBlobBlink = (v) => { blobBlink.value = v }
const setSqBlink = (v) => { sqBlink.value = v }

const scheduleBlink = (setter, key) => {
  const delay = Math.random() * 4000 + 2500
  return setTimeout(() => {
    setter(true)
    setTimeout(() => {
      setter(false)
      if (key === 'blob') blobBlinkT = scheduleBlink(setter, key)
      else sqBlinkT = scheduleBlink(setter, key)
    }, 150)
  }, delay)
}

onMounted(() => {
  blobBlinkT = scheduleBlink(setBlobBlink, 'blob')
  sqBlinkT = scheduleBlink(setSqBlink, 'sq')
})
onBeforeUnmount(() => {
  clearTimeout(blobBlinkT)
  clearTimeout(sqBlinkT)
})

/* ==================== 互看动画 ==================== */
const lookingAtEachOther = ref(false)
let lookT = null
watch(() => props.isTyping, (v) => {
  clearTimeout(lookT)
  if (v) {
    lookingAtEachOther.value = true
    lookT = setTimeout(() => { lookingAtEachOther.value = false }, 800)
  } else {
    lookingAtEachOther.value = false
  }
})

/* ==================== 偷看动画 ==================== */
const peeking = ref(false)
let peekT = null
watch([() => props.passwordLength, () => props.showPassword], ([len, show]) => {
  clearTimeout(peekT)
  if (len > 0 && show) {
    peekT = setTimeout(() => {
      peeking.value = true
      setTimeout(() => { peeking.value = false }, 800)
    }, Math.random() * 3000 + 2000)
  } else {
    peeking.value = false
  }
})

/* ==================== 工具函数 ==================== */
const calcPos = (el) => {
  if (!el) return { faceX: 0, faceY: 0, skew: 0 }
  const r = el.getBoundingClientRect()
  const cx = r.left + r.width / 2
  const cy = r.top + r.height / 3
  const dx = mouse.x - cx
  const dy = mouse.y - cy
  return {
    faceX: Math.max(-15, Math.min(15, dx / 20)),
    faceY: Math.max(-10, Math.min(10, dy / 30)),
    skew: Math.max(-6, Math.min(6, -dx / 120))
  }
}

const calcPupil = (el, max = 5) => {
  if (!el) return { x: 0, y: 0 }
  const r = el.getBoundingClientRect()
  const cx = r.left + r.width / 2
  const cy = r.top + r.height / 2
  const dx = mouse.x - cx
  const dy = mouse.y - cy
  const dist = Math.min(Math.sqrt(dx * dx + dy * dy), max * 30)
  const angle = Math.atan2(dy, dx)
  return {
    x: Math.cos(angle) * Math.min(dist / 30 * max, max),
    y: Math.sin(angle) * Math.min(dist / 30 * max, max)
  }
}

const isHiding = computed(() => props.passwordLength > 0 && !props.showPassword)
const isPwShow = computed(() => props.passwordLength > 0 && props.showPassword)

/* ============ ① 大蓝 Blob (后方高个) ============ */
const blobStyle = computed(() => {
  const p = calcPos(blobRef.value)
  const h = (props.isTyping || isHiding.value) ? 380 : 350
  let tx = ''
  if (isPwShow.value) tx = 'skewX(0deg)'
  else if (props.isTyping || isHiding.value) tx = `skewX(${(p.skew || 0) - 10}deg) translateX(30px)`
  else tx = `skewX(${p.skew || 0}deg)`
  return { height: h + 'px', transform: tx }
})
const blobEyes = computed(() => {
  const p = calcPos(blobRef.value)
  if (isPwShow.value) return { left: '25px', top: '50px' }
  if (lookingAtEachOther.value) return { left: '58px', top: '72px' }
  return { left: (48 + p.faceX) + 'px', top: (55 + p.faceY) + 'px' }
})
const blobPupil = computed(() => {
  if (isPwShow.value) return { x: peeking.value ? 4 : -4, y: peeking.value ? 5 : -4 }
  if (lookingAtEachOther.value) return { x: 3, y: 4 }
  return calcPupil(blobRef.value, 5)
})

/* ============ ② 红屋 Pentagon (中间) ============ */
const pentStyle = computed(() => {
  const p = calcPos(pentRef.value)
  let tx = ''
  if (isPwShow.value) tx = 'none'
  else if (lookingAtEachOther.value) tx = `skewX(${(p.skew || 0) + 8}deg)`
  else tx = `skewX(${(p.skew || 0) * 1.3}deg)`
  return { transform: tx }
})
const pentEyes = computed(() => {
  const p = calcPos(pentRef.value)
  if (isPwShow.value) return { left: '36px', top: '120px' }
  if (lookingAtEachOther.value) return { left: '30px', top: '110px' }
  return { left: (42 + p.faceX) + 'px', top: (125 + p.faceY) + 'px' }
})
const pentPupil = computed(() => {
  if (isPwShow.value) return { x: -3, y: -3 }
  if (lookingAtEachOther.value) return { x: -3, y: -2 }
  return calcPupil(pentRef.value, 4)
})

/* ============ ③ 青丸 Circle (前左大圆) ============ */
const circSkew = computed(() => {
  const p = calcPos(circRef.value)
  return isPwShow.value ? 'none' : `skewX(${p.skew || 0}deg)`
})
const circFacePos = computed(() => {
  const p = calcPos(circRef.value)
  if (isPwShow.value) return { left: '58px', top: '58px' }
  return { left: (72 + (p.faceX || 0)) + 'px', top: (60 + (p.faceY || 0)) + 'px' }
})
const circPupil = computed(() => {
  if (isPwShow.value) return { x: -4, y: -3 }
  return calcPupil(circRef.value, 4)
})

/* ============ ④ 金方 Square (前右) ============ */
const sqSkew = computed(() => {
  const p = calcPos(sqRef.value)
  return isPwShow.value ? 'none' : `skewX(${p.skew || 0}deg)`
})
const sqEyePos = computed(() => {
  const p = calcPos(sqRef.value)
  if (isPwShow.value) return { left: '20px', top: '45px' }
  return { left: (32 + (p.faceX || 0)) + 'px', top: (52 + (p.faceY || 0)) + 'px' }
})
const sqMouthPos = computed(() => {
  const p = calcPos(sqRef.value)
  if (isPwShow.value) return { left: '22px', top: '105px' }
  return { left: (28 + (p.faceX || 0)) + 'px', top: (105 + (p.faceY || 0)) + 'px' }
})
const sqPupil = computed(() => {
  if (isPwShow.value) return { x: -4, y: -4 }
  return calcPupil(sqRef.value, 5)
})
</script>

<template>
  <div class="ac-stage">
    <!-- ① 大蓝 Blob (后层 z:1) — 不对称波浪顶 -->
    <div ref="blobRef" class="ac-char ac-blob" :style="blobStyle">
      <div class="ac-eyes ac-eyes--lg" :style="blobEyes">
        <span class="ac-eye ac-eye--lg" :class="{ 'ac-eye--blink': blobBlink }">
          <span class="ac-pupil" :style="{ transform: `translate(${blobPupil.x}px, ${blobPupil.y}px)` }" />
        </span>
        <span class="ac-eye ac-eye--lg" :class="{ 'ac-eye--blink': blobBlink }">
          <span class="ac-pupil" :style="{ transform: `translate(${blobPupil.x}px, ${blobPupil.y}px)` }" />
        </span>
      </div>
    </div>

    <!-- ② 红屋 Pentagon (中间 z:2) — 五边形房子 -->
    <div ref="pentRef" class="ac-char ac-pent" :style="pentStyle">
      <div class="ac-eyes ac-eyes--md" :style="pentEyes">
        <span class="ac-eye ac-eye--rect">
          <span class="ac-pupil ac-pupil--sm" :style="{ transform: `translate(${pentPupil.x}px, ${pentPupil.y}px)` }" />
        </span>
        <span class="ac-eye ac-eye--rect">
          <span class="ac-pupil ac-pupil--sm" :style="{ transform: `translate(${pentPupil.x}px, ${pentPupil.y}px)` }" />
        </span>
      </div>
    </div>

    <!-- ③ 青丸 Circle (前左 z:3) — 正圆 + 腮红 -->
    <div ref="circRef" class="ac-char ac-circ" :style="{ transform: circSkew }">
      <div class="ac-face" :style="circFacePos">
        <div class="ac-dot-eyes">
          <span class="ac-dot" :style="{ transform: `translate(${circPupil.x}px, ${circPupil.y}px)` }" />
          <span class="ac-dot" :style="{ transform: `translate(${circPupil.x}px, ${circPupil.y}px)` }" />
        </div>
        <div class="ac-cheeks">
          <span class="ac-cheek" />
          <span class="ac-cheek" />
        </div>
      </div>
    </div>

    <!-- ④ 金方 Square (前右 z:4) — 圆角矩形 + 嘴 -->
    <div ref="sqRef" class="ac-char ac-sq" :style="{ transform: sqSkew }">
      <div class="ac-eyes ac-eyes--sm" :style="sqEyePos">
        <span class="ac-eye ac-eye--md" :class="{ 'ac-eye--blink': sqBlink }">
          <span class="ac-pupil ac-pupil--sm" :style="{ transform: `translate(${sqPupil.x}px, ${sqPupil.y}px)` }" />
        </span>
        <span class="ac-eye ac-eye--md" :class="{ 'ac-eye--blink': sqBlink }">
          <span class="ac-pupil ac-pupil--sm" :style="{ transform: `translate(${sqPupil.x}px, ${sqPupil.y}px)` }" />
        </span>
      </div>
      <div class="ac-mouth" :style="sqMouthPos" />
    </div>
  </div>
</template>

<style scoped>
.ac-stage {
  position: relative;
  width: 520px;
  height: 400px;
}

/* ---- 角色基础 ---- */
.ac-char {
  position: absolute;
  bottom: 0;
  transition: all 0.7s cubic-bezier(0.4, 0, 0.2, 1);
  transform-origin: bottom center;
}

/* ---- ① 大蓝 Blob — 不对称波浪顶高个 ---- */
.ac-blob {
  left: 55px;
  width: 165px;
  height: 350px;
  background: #2563eb;
  border-radius: 80px 35px 0 0;
  z-index: 1;
  box-shadow: 0 8px 30px rgba(37, 99, 235, 0.25);
}

/* ---- ② 红屋 Pentagon — 五边形房子 ---- */
.ac-pent {
  left: 200px;
  width: 140px;
  height: 260px;
  background: #e11d48;
  clip-path: polygon(50% 0%, 100% 38%, 100% 100%, 0% 100%, 0% 38%);
  z-index: 2;
  filter: drop-shadow(0 8px 20px rgba(225, 29, 72, 0.25));
}

/* ---- ③ 青丸 Circle — 正圆球 ---- */
.ac-circ {
  left: -5px;
  width: 200px;
  height: 200px;
  background: #0891b2;
  border-radius: 50%;
  z-index: 3;
  box-shadow: 0 8px 30px rgba(8, 145, 178, 0.25);
}

/* ---- ④ 金方 Square — 圆角矩形 ---- */
.ac-sq {
  left: 350px;
  width: 130px;
  height: 200px;
  background: #d97706;
  border-radius: 24px 24px 6px 6px;
  z-index: 4;
  box-shadow: 0 8px 30px rgba(217, 119, 6, 0.25);
}

/* ==================== 眼睛容器 ==================== */
.ac-eyes {
  position: absolute;
  display: flex;
  transition: all 0.7s cubic-bezier(0.4, 0, 0.2, 1);
}
.ac-eyes--lg { gap: 28px; }
.ac-eyes--md { gap: 22px; }
.ac-eyes--sm { gap: 20px; }

/* ==================== 白底眼睛 ==================== */
.ac-eye {
  border-radius: 50%;
  background: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  overflow: hidden;
  transition: height 0.15s ease;
}
.ac-eye--lg { width: 22px; height: 22px; }
.ac-eye--md { width: 16px; height: 16px; }
/* 方形小眼 (红屋用) */
.ac-eye--rect {
  width: 16px;
  height: 13px;
  border-radius: 4px;
}
.ac-eye--blink {
  height: 2px !important;
}

/* ==================== 瞳孔 ==================== */
.ac-pupil {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #1e293b;
  transition: transform 0.1s ease-out;
}
.ac-pupil--sm {
  width: 6px;
  height: 6px;
}

/* ==================== 青丸面部 ==================== */
.ac-face {
  position: absolute;
  transition: all 0.2s ease-out;
}
.ac-dot-eyes {
  display: flex;
  gap: 28px;
}
.ac-dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  background: #1e293b;
  transition: transform 0.1s ease-out;
}

/* 腮红 */
.ac-cheeks {
  display: flex;
  gap: 48px;
  margin-top: 8px;
  margin-left: -15px;
  pointer-events: none;
}
.ac-cheek {
  width: 20px;
  height: 10px;
  border-radius: 50%;
  background: rgba(244, 114, 182, 0.4);
}

/* ==================== 嘴巴 (金方) ==================== */
.ac-mouth {
  position: absolute;
  width: 65px;
  height: 4px;
  background: #1e293b;
  border-radius: 999px;
  transition: all 0.2s ease-out;
}
</style>
