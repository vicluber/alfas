<template>
  <Card class="modern-card h-100" :class="{ 'product-used': isUsed }">
    <template #header>
      <div class="product-image" :class="{ 'purchased': isPurchased, 'fully-used': isUsed }">
        <img
          v-if="product.file"
          :src="product.file.full_url"
          :alt="product.name"
          class="w-100"
        />
        <div v-else class="no-image-placeholder">
          <i class="pi pi-image" style="font-size: 2rem; color: #ccc;"></i>
        </div>
        <div v-if="isUsed" class="used-badge">
          <i class="pi pi-times-circle"></i>
          <span>USADO</span>
        </div>
        <div v-else-if="isPurchased && !isUsed" class="paid-badge">
          <i class="pi pi-check-circle"></i>
          <span>PAGADO</span>
        </div>
        <div v-else-if="discountPercent > 0" class="discount-badge">
          <span>-{{ discountPercent }}%</span>
        </div>
      </div>
    </template>
    <template #content>
      <div class="product-info">
        <div class="product-text">
          <h5 class="product-title">{{ product.name }}</h5>
          <div v-if="isPurchased" class="product-purchased-info">
            <div v-if="isUsed" class="purchased-label consumed">
              <i class="pi pi-times-circle"></i>
              <span>Ya utilizado</span>
            </div>
            <div v-if="!isUsed" class="reference-code-display">
              <small>Código de referencia:</small>
              <strong>{{ product.reference_code }}</strong>
            </div>
            <CountdownTimer
              v-if="!isUsed && product.purchase_expires_at"
              :target-date="product.purchase_expires_at"
              label=""
              expired-text="Voucher expirado"
              class="product-countdown"
            />
          </div>
          <div v-else class="product-pricing">
            <span v-if="discountPercent > 0" class="original-price">
              ${{ Number(product.price).toFixed(2) }}
            </span>
            <span class="discounted-price">
              ${{ discountedPrice }}
            </span>
          </div>
        </div>
        <p class="product-description" v-if="product.description">{{ product.description }}</p>
        <div class="product-categories" v-if="product.categories && product.categories.length > 0">
          <div class="category-tags">
            <span 
              v-for="category in product.categories" 
              :key="category.id" 
              class="category-tag"
            >
              {{ category.name }}
            </span>
          </div>
        </div>
        <div class="product-location" v-if="businessInfo">
          <i class="pi pi-map-marker"></i>
          <small>{{ businessInfo }}</small>
        </div>
        <div class="product-actions">
          <Button
            v-if="isPurchased"
            :label="isUsed ? 'Consumido' : isExpired ? 'Expirado' : 'Usar'"
            :icon="isUsed ? 'pi pi-times-circle' : isExpired ? 'pi pi-clock' : 'pi pi-check-circle'"
            :class="isUsed || isExpired ? 'consumed-button action-btn' : 'use-button action-btn'"
            :disabled="isUsed || isExpired"
            @click="useProduct"
          />
          <Button
            v-else
            label="Comprar"
            icon="pi pi-shopping-cart"
            class="buy-button action-btn"
            @click="buyProduct"
          />
        </div>
      </div>
    </template>
  </Card>
</template>

<script setup>
import { Card, Button } from 'primevue';
import { computed, ref } from 'vue';
import CountdownTimer from '@/js/components/common/CountdownTimer.vue';
import { useToast } from 'primevue/usetoast';
import { useConfirm } from 'primevue/useconfirm';
import api from '@/js/services/api';
import { useUserStore } from '@/js/stores/user';

const props = defineProps({
  product: {
    type: Object,
    required: true,
  }
});

const userStore = useUserStore();
const toast = useToast();
const confirm = useConfirm();

// Computed properties based on purchase_status from backend
// purchase_status values:
//   'available' - No purchase exists (computed by backend, NOT in database)
//   'paid'      - Purchase exists, not yet used (database status)
//   'used'      - Purchase exists, already consumed (database status)
const isPurchased = computed(() => props.product.purchase_status === 'paid' || props.product.purchase_status === 'used');
const isUsed = computed(() => props.product.purchase_status === 'used');
const isExpired = computed(() => {
  if (props.product.purchase_status !== 'paid') return false
  if (!props.product.purchase_expires_at) return false
  return new Date(props.product.purchase_expires_at) <= new Date()
})

const discountPercent = computed(() => Number(props.product.discount) || 0);

const discountedPrice = computed(() => {
  const price = Number(props.product.price);
  const discount = discountPercent.value;
  const finalPrice = price - price * discount / 100;
  return finalPrice.toFixed(2);
});

const businessName = computed(() => {
  return props.product.business?.name || null;
});

const businessInfo = computed(() => {
  const business = props.product.business;
  if (!business) return null;
  
  const cityName = business.city?.name;
  const stateName = business.state?.name;
  
  if (cityName && stateName) {
    return `${cityName}, ${stateName}`;
  } else if (cityName) {
    return cityName;
  } else if (stateName) {
    return stateName;
  }
  
  return null;
});

const buyProduct = async () => {
  try {
    const response = await api.createMercadoPagoPurchase({
      product_id: props.product.id,
      quantity: 1,
      purchase_context: 'local'
    });
    const url = response.data.payment_url;
    if (url) {
      window.location.href = url;
    } else {
      throw new Error('URL de pago no recibida');
    }
  } catch (err) {
    console.error('Failed to start MercadoPago checkout', err);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudo iniciar el pago.',
      life: 3000,
    });
  }
};

const emit = defineEmits(['product-used']);

const useProduct = () => {
  confirm.require({
    message: `¿Confirmás que querés usar "${props.product.name}"? Lo mas práctico es hacer esto una vez te encuentres en el negocio.`,
    header: 'Usar producto',
    icon: 'pi pi-check-circle',
    acceptLabel: 'Sí, usar',
    rejectLabel: 'Cancelar',
    accept: async () => {
      try {
        await api.markPurchaseAsUsed(props.product.id);
        toast.add({
          severity: 'success',
          summary: 'Producto Usado',
          detail: `Código ${props.product.reference_code} presentado correctamente.`,
          life: 3000,
        });
        emit('product-used');
      } catch (err) {
        console.error('Failed to mark purchase as used', err);
        toast.add({
          severity: 'error',
          summary: 'Error',
          detail: err.response?.data?.message || 'No se pudo marcar el producto como usado.',
          life: 3000,
        });
      }
    },
  });
};
</script>

<style scoped>
/* Product-specific card enhancements */
:deep(.modern-card) {
  display: flex;
  flex-direction: column;

  .p-card-body {
    flex: 1;
    display: flex;
    flex-direction: column;
  }

  .p-card-content {
    flex: 1;
    display: flex;
    flex-direction: column;
    padding: 0;
  }
}

:deep(.modern-card.product-used) {
  opacity: 0.6;
  pointer-events: auto;

  .product-info {
    opacity: 0.8;
  }
}

:deep(.modern-card:hover) {
  .product-image img {
    transform: scale(1.05);
  }

  .buy-button {
    background: linear-gradient(135deg, #28a745 0%, #1e7e34 100%);
    transform: translateY(-2px);
    box-shadow: 0 6px 20px rgba(40, 167, 69, 0.3);
  }

  .use-button {
    background: linear-gradient(135deg, #ffb300 0%, #ffa000 100%) !important;
    transform: translateY(-2px);
    box-shadow: 0 6px 20px rgba(255, 193, 7, 0.4);
  }
}

:deep(.modern-card.product-used:hover) {
  transform: none;

  .product-image img {
    transform: none;
  }
}

.product-image {
  position: relative;
  height: 140px;
  overflow: hidden;
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  display: flex;
  align-items: center;
  justify-content: center;
}

.product-image img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.4s ease;
}

.no-image-placeholder {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  
  i {
    font-size: 3rem;
    color: #dee2e6;
  }
}

.discount-badge {
  position: absolute;
  top: 15px;
  right: 15px;
  background: linear-gradient(135deg, #ff6b6b 0%, #ee5a24 100%);
  color: white;
  padding: 8px 16px;
  border-radius: 25px;
  font-weight: bold;
  font-size: 0.9rem;
  box-shadow: 0 4px 15px rgba(255, 107, 107, 0.3);
  animation: pulse 2s infinite;
}

.paid-badge {
  position: absolute;
  top: 15px;
  right: 15px;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  padding: 8px 16px;
  border-radius: 25px;
  font-weight: bold;
  font-size: 0.85rem;
  box-shadow: 0 4px 15px rgba(50, 145, 161, 0.3);
  display: flex;
  align-items: center;
  gap: 0.5rem;

  i {
    font-size: 1rem;
  }
}

.used-badge {
  position: absolute;
  top: 15px;
  right: 15px;
  background: linear-gradient(135deg, #6c757d 0%, #5a6268 100%);
  color: white;
  padding: 8px 16px;
  border-radius: 25px;
  font-weight: bold;
  font-size: 0.85rem;
  box-shadow: 0 4px 15px rgba(108, 117, 125, 0.3);
  display: flex;
  align-items: center;
  gap: 0.5rem;

  i {
    font-size: 1rem;
  }
}

.product-image.purchased {
  opacity: 0.7;
  filter: grayscale(20%);
}

.product-image.fully-used {
  opacity: 0.4;
  filter: grayscale(80%);
}

@keyframes pulse {
  0%, 100% { transform: scale(1); }
  50% { transform: scale(1.05); }
}

/* Compact Product Info Styling */
.product-info {
  padding: 1rem;
}

.product-text {
  margin-bottom: 0.75rem;
}

.product-title {
  font-weight: 700;
  color: #2c3e50;
  margin-bottom: 0.5rem;
  font-size: 1rem;
  line-height: 1.3;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.product-pricing {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  flex-wrap: wrap;
}

.original-price {
  font-size: 0.8rem;
  color: #6c757d;
  text-decoration: line-through;
}

.discounted-price {
  font-size: 1.2rem;
  font-weight: 800;
  color: #3291a1;
}

.product-purchased-info {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.product-countdown {
  margin-top: 0.25rem;
}

.purchased-label {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  color: #6c757d;
  font-size: 0.85rem;
  font-weight: 600;

  i {
    font-size: 1rem;
  }

  i:not(.consumed) {
    color: #28a745;
  }

  &.consumed {
    color: #adb5bd;

    i {
      color: #adb5bd;
    }
  }
}

.reference-code-display {
  background: #f8f9fa;
  border: 2px dashed #dee2e6;
  border-radius: 8px;
  padding: 0.75rem;
  display: flex;
  flex-direction: column;
  gap: 0.25rem;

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
    letter-spacing: 1px;
    font-family: monospace;
  }
}

.product-description {
  font-size: 0.85rem;
  line-height: 1.4;
  color: #6c757d;
  margin-bottom: 0.75rem;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.product-categories {
  margin-bottom: 0.75rem;
}

.category-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 0.25rem;
}

.category-tag {
  display: inline-block;
  background: #f8f9fa;
  color: #6c757d;
  font-size: 0.7rem;
  padding: 0.25rem 0.5rem;
  border-radius: 4px;
  border: 1px solid #e9ecef;
  font-weight: 500;
}

.product-location {
  display: flex;
  align-items: center;
  gap: 0.25rem;
  
  i {
    color: #3291a1;
    font-size: 0.8rem;
  }
  
  small {
    color: #495057;
    font-weight: 500;
    font-size: 0.75rem;
  }
}

/* Compact Action Buttons */
.product-actions {
  display: flex;
  gap: 0.5rem;
  margin-top: 0.75rem;
}

.buy-button {
  flex: 1;
  padding: 0.75rem 1rem;
  font-size: 0.85rem;

  i {
    margin-right: 0.5rem;
    font-size: 0.9rem;
  }
}

.use-button {
  flex: 1;
  padding: 0.75rem 1rem;
  font-size: 0.85rem;
  background: linear-gradient(135deg, #ffc107 0%, #ffb300 100%) !important;
  color: #000 !important;
  border: none !important;
  font-weight: 600;
  box-shadow: 0 4px 15px rgba(255, 193, 7, 0.3);
  transition: all 0.3s ease;

  i {
    margin-right: 0.5rem;
    font-size: 0.9rem;
  }

  &:hover {
    background: linear-gradient(135deg, #ffb300 0%, #ffa000 100%) !important;
    transform: translateY(-2px);
    box-shadow: 0 6px 20px rgba(255, 193, 7, 0.4);
  }

  &:active {
    transform: translateY(0);
  }
}

.consumed-button {
  flex: 1;
  padding: 0.75rem 1rem;
  font-size: 0.85rem;
  background: #e9ecef !important;
  color: #6c757d !important;
  border: 1px solid #dee2e6 !important;
  cursor: not-allowed !important;
  opacity: 0.6;

  i {
    margin-right: 0.5rem;
    font-size: 0.9rem;
  }

  &:hover {
    background: #e9ecef !important;
    transform: none !important;
  }
}

/* Mobile-First Responsive Design */
@media (max-width: 768px) {
  .product-image {
    height: 120px;
  }
  
  .discount-badge,
  .paid-badge,
  .used-badge {
    font-size: 0.75rem;
    padding: 4px 8px;
    top: 8px;
    right: 8px;
  }

  .paid-badge i,
  .used-badge i {
    font-size: 0.85rem;
  }
  
  .product-info {
    padding: 0.875rem;
  }
  
  .product-actions {
    margin-top: 0.5rem;
  }
  
  .product-title {
    font-size: 0.95rem;
  }
  
  .discounted-price {
    font-size: 1.1rem;
  }

  .buy-button {
    padding: 0.625rem 0.875rem;
    font-size: 0.8rem;

    i {
      font-size: 0.8rem;
      margin-right: 0.375rem;
    }
  }
  
  .product-description {
    font-size: 0.8rem;
    -webkit-line-clamp: 1;
  }

  .reference-code-display {
    padding: 0.5rem;

    small {
      font-size: 0.65rem;
    }

    strong {
      font-size: 0.95rem;
    }
  }
}
</style>
