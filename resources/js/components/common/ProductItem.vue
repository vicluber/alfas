<template>
  <Card class="product-card h-100">
    <template #header>
      <div class="product-image">
        <img 
          v-if="product.file" 
          :src="`/storage/${product.file.file_path}`" 
          :alt="product.name" 
          class="w-100" 
        />
        <div v-else class="no-image-placeholder">
          <i class="pi pi-image" style="font-size: 2rem; color: #ccc;"></i>
        </div>
        <div v-if="discountPercent > 0" class="discount-badge">
          <span>-{{ discountPercent }}%</span>
        </div>
      </div>
    </template>
    <template #content>
      <div class="product-info">
        <h5 class="product-title">{{ product.name }}</h5>
        <p class="product-description text-muted">{{ product.description }}</p>
        <div class="product-location mb-2" v-if="businessInfo">
          <i class="pi pi-map-marker text-primary me-1"></i>
          <small>{{ businessInfo }}</small>
        </div>
        <div class="product-pricing">
          <span v-if="discountPercent > 0" class="original-price text-decoration-line-through text-muted">
            ${{ Number(product.price).toFixed(2) }}
          </span>
          <span class="discounted-price text-primary fw-bold" :class="{ 'ms-2': discountPercent > 0 }">
            ${{ discountedPrice }}
          </span>
        </div>
        <div v-if="businessName" class="product-business mt-2">
          <small class="text-muted">{{ businessName }}</small>
        </div>
      </div>
    </template>
    <template #footer>
      <div class="product-actions">
        <div class="d-flex gap-2">
          <Button 
            label="Comprar" 
            icon="pi pi-shopping-cart" 
            class="p-button-primary flex-grow-1"
            @click="buyProduct" 
          />
          <Button 
            v-if="isExternalUser" 
            label="Vender" 
            icon="pi pi-dollar" 
            class="p-button-secondary flex-grow-1"
            @click="sellProduct" 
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
import { useUserStore } from '@/js/stores/user';

const props = defineProps({
  product: {
    type: Object,
    required: true,
  },
});

const userStore = useUserStore();
const toast = useToast();

const isExternalUser = computed(() => userStore.role === 'external_user');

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
  
  return business.address || null;
});

const buyProduct = async () => {
  try {
    const response = await api.createMercadoPagoPurchase({
      product_id: props.product.id,
      quantity: 1,
      total_price: discountedPrice.value,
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

const sellProduct = async () => {
  try {
    await api.publishMarketProduct(props.product.id);
    toast.add({
      severity: 'success',
      summary: 'Producto publicado',
      detail: 'El producto se puso a la venta para usuarios externos.',
      life: 3000,
    });
  } catch (err) {
    console.error('Failed to publish product', err);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudo publicar el producto.',
      life: 3000,
    });
  }
};
</script>

<style scoped>
/* Product Card Styles */
.product-card {
  transition: transform 0.3s ease, box-shadow 0.3s ease;
  border-radius: 12px;
  overflow: hidden;
}

.product-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 24px rgba(0, 0, 0, 0.15);
}

.product-image {
  position: relative;
  height: 200px;
  overflow: hidden;
  background: #f8f9fa;
  display: flex;
  align-items: center;
  justify-content: center;
}

.product-image img {
  height: 100%;
  object-fit: cover;
}

.no-image-placeholder {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #f8f9fa;
}

.discount-badge {
  position: absolute;
  top: 12px;
  right: 12px;
  background: linear-gradient(135deg, #ff6b6b, #ee5a24);
  color: white;
  padding: 6px 12px;
  border-radius: 20px;
  font-weight: bold;
  font-size: 0.875rem;
}

.product-title {
  font-weight: 600;
  color: #2c3e50;
  margin-bottom: 0.5rem;
}

.product-description {
  font-size: 0.875rem;
  line-height: 1.4;
  margin-bottom: 1rem;
}

.product-location {
  display: flex;
  align-items: center;
}

.product-pricing {
  display: flex;
  align-items: center;
  margin-bottom: 0.5rem;
}

.original-price {
  font-size: 0.875rem;
}

.discounted-price {
  font-size: 1.25rem;
}

.product-business {
  font-style: italic;
}

.product-actions {
  margin-top: auto;
}

/* Responsive Design */
@media (max-width: 768px) {
  .product-image {
    height: 160px;
  }
  
  .discount-badge {
    font-size: 0.75rem;
    padding: 4px 8px;
  }
  
  .discounted-price {
    font-size: 1.1rem;
  }
}
</style>
