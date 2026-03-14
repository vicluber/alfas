<template>
  <div class="voucher-wrapper">
    <!-- Left: message -->
    <div class="voucher-text">
      <div class="voucher-icon-wrapper">
        <i class="pi pi-ticket voucher-hero-icon"></i>
      </div>
      <h1 class="voucher-title">¡Listo, canjea tu voucher!</h1>
      <p class="voucher-subtitle">
        Presentate en el negocio y tocá <strong>Usar</strong> cuando te lo pidan.
      </p>
    </div>

    <!-- Right: voucher card with carousel -->
    <div class="voucher-card-wrapper">

      <!-- Navigation -->
      <div class="carousel-nav">
        <button
          class="carousel-arrow"
          :disabled="currentIndex === 0"
          @click="prev"
        >
          <i class="pi pi-chevron-left"></i>
        </button>
        <span class="carousel-counter">{{ currentIndex + 1 }} de {{ purchases.length }}</span>
        <button
          class="carousel-arrow"
          :disabled="currentIndex === purchases.length - 1"
          @click="next"
        >
          <i class="pi pi-chevron-right"></i>
        </button>
      </div>

      <div class="voucher-card">

        <!-- Serrated top edge -->
        <div class="voucher-perforation top"></div>

        <!-- Product image -->
        <div class="voucher-image">
          <img
            v-if="current.product?.file"
            :src="current.product.file.full_url"
            :alt="current.product.name"
          />
          <div v-else class="voucher-image-placeholder">
            <i class="pi pi-image"></i>
          </div>
          <div class="voucher-discount-badge" v-if="discountPercent > 0">
            -{{ discountPercent }}%
          </div>
        </div>

        <!-- Product info -->
        <div class="voucher-body">
          <h3 class="voucher-product-name">{{ current.product?.name }}</h3>
          <p class="voucher-business-name">
            <i class="pi pi-shop"></i>
            {{ current.product?.business?.name }}
          </p>
          <div class="voucher-pricing">
            <span class="voucher-original-price">${{ Number(current.product?.price).toFixed(2) }}</span>
            <span class="voucher-final-price">${{ discountedPrice }}</span>
          </div>

          <!-- Reference code -->
          <div class="voucher-reference">
            <small>Código de referencia</small>
            <strong>{{ current.reference_code }}</strong>
          </div>
        </div>

        <!-- Serrated bottom edge -->
        <div class="voucher-perforation bottom"></div>

        <!-- Usar button -->
        <div class="voucher-action">
          <Button
            label="Usar"
            icon="pi pi-check-circle"
            class="usar-btn"
            @click="confirmUse"
          />
        </div>

      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, ref } from 'vue'
import { Button } from 'primevue'
import { useConfirm } from 'primevue/useconfirm'

const props = defineProps({
  purchases: { type: Array, required: true }
})

const emit = defineEmits(['use'])

const confirm = useConfirm()
const currentIndex = ref(0)
const current = computed(() => props.purchases[currentIndex.value])
const prev = () => { if (currentIndex.value > 0) currentIndex.value-- }
const next = () => { if (currentIndex.value < props.purchases.length - 1) currentIndex.value++ }

const confirmUse = () => {
  confirm.require({
    message: `¿Confirmás que querés usar "${current.value?.product?.name}"? Lo mas práctico es hacer esto una vez te encuentres en el negocio.`,
    header: 'Canjear voucher',
    icon: 'pi pi-ticket',
    acceptLabel: 'Sí, canjear',
    rejectLabel: 'Cancelar',
    accept: () => emit('use', current.value),
  })
}

const discountPercent = computed(() => Number(current.value?.product?.discount) || 0)
const discountedPrice = computed(() => {
  const price = Number(current.value?.product?.price)
  const discount = discountPercent.value
  return (price - price * discount / 100).toFixed(2)
})
</script>

<style scoped>
.voucher-wrapper {
  max-width: 1200px;
  margin: 0 auto;
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 4rem;
  align-items: center;
  position: relative;
  z-index: 1;
}

/* Left text */
.voucher-text {
  color: white;
  animation: slideInLeft 0.8s ease-out;
}

.voucher-icon-wrapper {
  margin-bottom: 1.5rem;
}

.voucher-hero-icon {
  font-size: 4rem;
  color: #ffd700;
  text-shadow: 0 2px 20px rgba(255, 215, 0, 0.5);
}

.voucher-title {
  font-size: 2.8rem;
  font-weight: 800;
  margin-bottom: 1.5rem;
  line-height: 1.2;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
}

.voucher-subtitle {
  font-size: 1.2rem;
  opacity: 0.95;
  line-height: 1.6;
  margin: 0;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Voucher card */
.voucher-card-wrapper {
  animation: slideInRight 0.8s ease-out;
}

.voucher-card {
  background: white;
  border-radius: 20px;
  overflow: hidden;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
  max-width: 360px;
  margin: 0 auto;
  position: relative;
}

/* Serrated / perforation edges */
.voucher-perforation {
  height: 16px;
  background: radial-gradient(circle at 50% 0%, transparent 8px, white 8px) repeat-x;
  background-size: 20px 16px;
}

.voucher-perforation.top {
  background: radial-gradient(circle at 50% 0%, #3291a1 8px, white 8px) repeat-x;
  background-size: 20px 16px;
  height: 12px;
}

.voucher-perforation.bottom {
  background: radial-gradient(circle at 50% 100%, #3291a1 8px, white 8px) repeat-x;
  background-size: 20px 16px;
  background-position: 0 100%;
  height: 12px;
  border-top: 1px dashed #dee2e6;
  margin-top: 0;
}

/* Image */
.voucher-image {
  position: relative;
  height: 180px;
  overflow: hidden;
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  display: flex;
  align-items: center;
  justify-content: center;
}

.voucher-image img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.voucher-image-placeholder {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 100%;
  height: 100%;

  i {
    font-size: 3rem;
    color: #dee2e6;
  }
}

.voucher-discount-badge {
  position: absolute;
  top: 12px;
  right: 12px;
  background: linear-gradient(135deg, #ff6b6b 0%, #ee5a24 100%);
  color: white;
  padding: 6px 14px;
  border-radius: 20px;
  font-weight: 800;
  font-size: 0.9rem;
  box-shadow: 0 4px 15px rgba(255, 107, 107, 0.4);
}

/* Body */
.voucher-body {
  padding: 1.25rem 1.5rem;
}

.voucher-product-name {
  font-size: 1.25rem;
  font-weight: 700;
  color: #2c3e50;
  margin-bottom: 0.5rem;
  line-height: 1.3;
}

.voucher-business-name {
  display: flex;
  align-items: center;
  gap: 0.4rem;
  color: #6c757d;
  font-size: 0.9rem;
  margin-bottom: 1rem;

  i {
    color: #3291a1;
    font-size: 0.85rem;
  }
}

.voucher-pricing {
  display: flex;
  align-items: baseline;
  gap: 0.75rem;
  margin-bottom: 1rem;
}

.voucher-original-price {
  color: #adb5bd;
  font-size: 0.9rem;
  text-decoration: line-through;
}

.voucher-final-price {
  color: #3291a1;
  font-size: 1.6rem;
  font-weight: 800;
}

/* Reference code */
.voucher-reference {
  background: #f8f9fa;
  border: 2px dashed #dee2e6;
  border-radius: 10px;
  padding: 0.75rem 1rem;
  display: flex;
  flex-direction: column;
  gap: 0.2rem;

  small {
    color: #6c757d;
    font-size: 0.7rem;
    text-transform: uppercase;
    letter-spacing: 0.5px;
  }

  strong {
    color: #2c3e50;
    font-size: 1.1rem;
    font-weight: 700;
    font-family: monospace;
    letter-spacing: 1px;
  }
}

/* Action */
.voucher-action {
  padding: 1.25rem 1.5rem;
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
}

.usar-btn {
  width: 100%;
  padding: 1rem;
  font-size: 1.1rem;
  font-weight: 700;
  background: linear-gradient(135deg, #ffc107 0%, #ffb300 100%) !important;
  color: #1a1a1a !important;
  border: none !important;
  border-radius: 12px !important;
  box-shadow: 0 6px 20px rgba(255, 193, 7, 0.4);
  transition: all 0.3s ease;

  &:hover {
    background: linear-gradient(135deg, #ffb300 0%, #ffa000 100%) !important;
    transform: translateY(-2px);
    box-shadow: 0 8px 25px rgba(255, 193, 7, 0.5);
  }

  &:active {
    transform: translateY(0);
  }
}

/* Carousel navigation */
.carousel-nav {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 1rem;
  margin-bottom: 1rem;
}

.carousel-arrow {
  background: rgba(255, 255, 255, 0.2);
  border: 2px solid rgba(255, 255, 255, 0.5);
  color: white;
  border-radius: 50%;
  width: 38px;
  height: 38px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.2s ease;

  &:hover:not(:disabled) {
    background: rgba(255, 255, 255, 0.35);
    border-color: white;
  }

  &:disabled {
    opacity: 0.3;
    cursor: default;
  }
}

.carousel-counter {
  color: white;
  font-size: 0.95rem;
  font-weight: 600;
  min-width: 60px;
  text-align: center;
}

/* Responsive */
@media (max-width: 1024px) {
  .voucher-wrapper {
    grid-template-columns: 1fr;
    gap: 2.5rem;
    text-align: center;
  }

  .voucher-title {
    font-size: 2.2rem;
  }
}

@media (max-width: 768px) {
  .voucher-title {
    font-size: 1.8rem;
  }

  .voucher-subtitle {
    font-size: 1rem;
  }
}

@keyframes slideInLeft {
  from { opacity: 0; transform: translateX(-50px); }
  to   { opacity: 1; transform: translateX(0); }
}

@keyframes slideInRight {
  from { opacity: 0; transform: translateX(50px); }
  to   { opacity: 1; transform: translateX(0); }
}
</style>
