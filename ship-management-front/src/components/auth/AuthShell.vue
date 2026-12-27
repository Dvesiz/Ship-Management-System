<template>
  <div class="auth-shell">
    <aside class="auth-shell__hero">
      <slot name="hero" />
    </aside>
    <main class="auth-shell__form">
      <slot name="form" />
    </main>
  </div>
</template>

<style scoped>
.auth-shell {
  min-height: 100vh;
  max-height: 100vh;
  overflow: hidden;
  display: grid;
  grid-template-columns: 1fr 1fr;
}

.auth-shell__hero {
  display: none;
}

.auth-shell__form {
  min-width: 0;
}

@media (min-width: 1024px) {
  .auth-shell__hero {
    display: flex;
  }
}
</style>
