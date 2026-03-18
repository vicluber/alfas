<template>
  <div class="countdown-timer" :class="urgencyClass">
    <i class="pi pi-clock countdown-icon"></i>
    <span v-if="!isExpired" class="countdown-label">{{ label }}</span>
    <span v-if="isExpired" class="countdown-expired">{{ expiredText }}</span>
    <div v-else class="countdown-segments">
      <div v-if="days > 0" class="segment">
        <span class="segment-value">{{ days }}</span>
        <span class="segment-unit">{{ days === 1 ? 'día' : 'días' }}</span>
      </div>
      <div v-if="days > 0 || hours > 0" class="segment">
        <span class="segment-value">{{ pad(hours) }}</span>
        <span class="segment-unit">hs</span>
      </div>
      <div class="segment">
        <span class="segment-value">{{ pad(minutes) }}</span>
        <span class="segment-unit">min</span>
      </div>
      <div class="segment">
        <span class="segment-value">{{ pad(seconds) }}</span>
        <span class="segment-unit">seg</span>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'

const props = defineProps({
  // The target date/datetime string or Date object to count down to
  targetDate: { type: [String, Date], required: true },
  // Label shown before the countdown (e.g. "Expira en")
  label: { type: String, default: 'Expira en' },
  // Text shown when the countdown reaches zero
  expiredText: { type: String, default: 'Expirado' },
})

const emit = defineEmits(['expired'])

const remaining = ref(0)
let interval = null

const computeRemaining = () => {
  const target = new Date(props.targetDate).getTime()
  const diff = target - Date.now()
  remaining.value = diff > 0 ? diff : 0
  if (diff <= 0) {
    clearInterval(interval)
    emit('expired')
  }
}

const days    = computed(() => Math.floor(remaining.value / 86400000))
const hours   = computed(() => Math.floor((remaining.value % 86400000) / 3600000))
const minutes = computed(() => Math.floor((remaining.value % 3600000) / 60000))
const seconds = computed(() => Math.floor((remaining.value % 60000) / 1000))
const isExpired = computed(() => remaining.value === 0)

// urgent = less than 6 hours left
const urgencyClass = computed(() => {
  if (isExpired.value) return 'is-expired'
  if (remaining.value < 6 * 3600000) return 'is-urgent'
  if (remaining.value < 24 * 3600000) return 'is-warning'
  return 'is-normal'
})

const pad = (n) => String(n).padStart(2, '0')

onMounted(() => {
  computeRemaining()
  interval = setInterval(computeRemaining, 1000)
})

onUnmounted(() => clearInterval(interval))
</script>

<style lang="scss" scoped>
.countdown-timer {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.4rem 0.85rem;
  border-radius: 10px;
  font-size: 0.875rem;
  font-weight: 600;
  transition: background 0.3s, color 0.3s;

  &.is-normal {
    background: rgba(50, 145, 161, 0.1);
    color: #3291a1;
    .countdown-icon { color: #3291a1; }
  }

  &.is-warning {
    background: rgba(230, 126, 34, 0.1);
    color: #e67e22;
    .countdown-icon { color: #e67e22; }
  }

  &.is-urgent {
    background: rgba(231, 76, 60, 0.1);
    color: #e74c3c;
    .countdown-icon { color: #e74c3c; }
    animation: pulse 1.5s ease-in-out infinite;
  }

  &.is-expired {
    background: rgba(149, 165, 166, 0.15);
    color: #95a5a6;
    .countdown-icon { color: #95a5a6; }
  }
}

.countdown-icon {
  font-size: 1rem;
  flex-shrink: 0;
}

.countdown-label {
  opacity: 0.85;
  white-space: nowrap;
}

.countdown-expired {
  font-style: italic;
}

.countdown-segments {
  display: flex;
  align-items: baseline;
  gap: 0.25rem;
}

.segment {
  display: flex;
  align-items: baseline;
  gap: 0.15rem;
}

.segment-value {
  font-size: 1rem;
  font-weight: 700;
  font-variant-numeric: tabular-nums;
  line-height: 1;
}

.segment-unit {
  font-size: 0.7rem;
  font-weight: 500;
  opacity: 0.75;
}

.segment + .segment::before {
  content: ':';
  font-weight: 700;
  opacity: 0.5;
  margin-right: 0.1rem;
}

@keyframes pulse {
  0%, 100% { opacity: 1; }
  50%       { opacity: 0.6; }
}
</style>
