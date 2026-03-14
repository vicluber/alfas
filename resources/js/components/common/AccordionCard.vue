<template>
  <div class="accordion-card">
    <div class="accordion-header" @click="open = !open">
      <div class="accordion-header-content">
        <i :class="['pi', icon, 'accordion-icon']"></i>
        <h3 class="accordion-title">{{ title }}</h3>
      </div>
      <i :class="['pi', open ? 'pi-chevron-up' : 'pi-chevron-down', 'chevron']"></i>
    </div>
    <Transition name="slide">
      <div class="accordion-body" v-show="open">
        <slot />
      </div>
    </Transition>
  </div>
</template>

<script setup>
import { ref } from 'vue'

defineProps({
  icon: { type: String, required: true },
  title: { type: String, required: true },
})

const open = ref(false)
</script>

<style lang="scss" scoped>
.accordion-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.15);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
}

.accordion-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  padding: 2rem;
  position: relative;
  overflow: hidden;
  cursor: pointer;
  user-select: none;
  display: flex;
  align-items: center;
  justify-content: space-between;

  &::before {
    content: '';
    position: absolute;
    top: 0; left: 0; right: 0; bottom: 0;
    background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="accordion-pattern" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="10" cy="10" r="1.5" fill="rgba(255,255,255,0.1)"/></pattern></defs><rect width="100" height="100" fill="url(%23accordion-pattern)"/></svg>');
    opacity: 0.3;
  }
}

.accordion-header-content {
  position: relative;
  z-index: 1;
  display: flex;
  align-items: center;
  gap: 1rem;
}

.accordion-icon {
  font-size: 1.5rem;
  color: #ffd700;
  text-shadow: 0 4px 20px rgba(255, 215, 0, 0.3);
}

.accordion-title {
  font-size: 1.5rem;
  font-weight: 700;
  margin: 0;
  color: white;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

.chevron {
  position: relative;
  z-index: 1;
  color: white;
  font-size: 1rem;
  transition: transform 0.2s ease;
}

.accordion-body {
  padding: 0;
}

/* Slide animation */
.slide-enter-active {
  transition: max-height 1s ease, opacity 0.5s ease;
  overflow: hidden;
  max-height: 800px;
}

.slide-leave-active {
  transition: max-height 0.8s ease, opacity 0.2s ease;;
  overflow: hidden;
  max-height: 800px;
}

.slide-enter-from,
.slide-leave-to {
  max-height: 0;
  opacity: 0;
}

@media (max-width: 768px) {
  .accordion-header {
    padding: 1.5rem;
  }

  .accordion-title {
    font-size: 1.25rem;
  }

  .accordion-icon {
    font-size: 1.25rem;
  }
}
</style>
