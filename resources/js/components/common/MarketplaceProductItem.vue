<template>
  <Card class="modern-card h-100">
    <template #header>
      <div class="product-image">
        <img
          v-if="product.file"
          :src="product.file.full_url"
          :alt="product.name"
          class="w-100"
        />
        <div v-else class="no-image-placeholder">
          <i class="pi pi-image" style="font-size: 2rem; color: #ccc;"></i>
        </div>
        <div v-if="effectiveDiscountPercent > 0" class="discount-badge">
          <span>-{{ effectiveDiscountPercent.toFixed(0) }}%</span>
        </div>
        <div class="marketplace-badge">
          <i class="pi pi-shopping-bag"></i>
          <span>Rincón de Descuentos</span>
        </div>
      </div>
    </template>
    <template #content>
      <div class="product-info">
        <div class="product-text">
          <h5 class="product-title">{{ product.name }}</h5>
          <div v-if="businessName" class="product-business">
            <i class="pi pi-briefcase"></i>
            <small>{{ businessName }}</small>
          </div>
          <div class="product-pricing">
            <span class="original-price">
              ${{ Number(product.price).toFixed(2) }}
            </span>
            <span class="marketplace-price">
              ${{ Number(marketProduct.marketplace_price).toFixed(2) }}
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
import { computed } from 'vue';
import { useToast } from 'primevue/usetoast';
import api from '@/js/services/api';

const props = defineProps({
  marketProduct: {
    type: Object,
    required: true,
  }
});

const toast = useToast();

// Product is nested inside marketProduct
const product = computed(() => props.marketProduct.product);

// Calculate the effective discount percentage being shown to customer
// (for display purposes only - actual price comes from backend)
const effectiveDiscountPercent = computed(() => {
  const originalPrice = Number(product.value.price);
  const marketplacePrice = Number(props.marketProduct.marketplace_price);

  if (originalPrice <= 0) return 0;

  return ((originalPrice - marketplacePrice) / originalPrice) * 100;
});

const businessInfo = computed(() => {
  const business = product.value.business;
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

const businessName = computed(() => product.value.business?.name || null);

const buyProduct = async () => {
  try {
    // SECURITY: Only send product_id and quantity - server calculates price
    const response = await api.createMercadoPagoPurchase({
      product_id: product.value.id,
      quantity: 1,
      purchase_context: 'marketplace',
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
</script>

<style scoped>
/* Product-specific card enhancements */
:deep(.modern-card:hover) {
  .product-image img {
    transform: scale(1.05);
  }

  .buy-button {
    background: linear-gradient(135deg, #28a745 0%, #1e7e34 100%);
    transform: translateY(-2px);
    box-shadow: 0 6px 20px rgba(40, 167, 69, 0.3);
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
  z-index: 2;
}

.marketplace-badge {
  position: absolute;
  top: 15px;
  left: 15px;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  padding: 6px 12px;
  border-radius: 20px;
  font-weight: 600;
  font-size: 0.75rem;
  box-shadow: 0 4px 15px rgba(50, 145, 161, 0.3);
  display: flex;
  align-items: center;
  gap: 0.375rem;
  z-index: 2;

  i {
    font-size: 0.85rem;
  }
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

.marketplace-price {
  font-size: 1.2rem;
  font-weight: 800;
  color: #3291a1;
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

.product-business {
  display: flex;
  align-items: center;
  gap: 0.25rem;
  margin-bottom: 0.5rem;

  i {
    color: #3291a1;
    font-size: 0.75rem;
  }

  small {
    color: #495057;
    font-weight: 600;
    font-size: 0.75rem;
  }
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
  margin-bottom: 0.75rem;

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

/* Mobile-First Responsive Design */
@media (max-width: 768px) {
  .product-image {
    height: 120px;
  }

  .discount-badge {
    font-size: 0.75rem;
    padding: 4px 8px;
    top: 8px;
    right: 8px;
  }

  .marketplace-badge {
    font-size: 0.65rem;
    padding: 4px 8px;
    top: 8px;
    left: 8px;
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

  .marketplace-price {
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
}
</style>
