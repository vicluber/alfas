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
        <div class="product-text">
          <h5 class="product-title">{{ product.name }}</h5>
          <div class="product-pricing">
            <span v-if="discountPercent > 0" class="original-price">
              ${{ Number(product.price).toFixed(2) }}
            </span>
            <span class="discounted-price">
              ${{ discountedPrice }}
            </span>
          </div>
        </div>
        <p class="product-description" v-if="product.description">{{ product.description }}</p>
        <div class="product-location" v-if="businessInfo">
          <i class="pi pi-map-marker"></i>
          <small>{{ businessInfo }}</small>
        </div>
        <div class="product-actions">
          <Button 
            label="Comprar"
            icon="pi pi-shopping-cart" 
            class="buy-button"
            @click="buyProduct" 
          />
          <Button 
            v-if="isExternalUser" 
            label="Vender"
            icon="pi pi-dollar" 
            class="sell-button"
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
/* Enhanced Product Card Styles */
.product-card {
  height: 100%;
  border-radius: 20px;
  overflow: hidden;
  background: white;
  border: 1px solid rgba(50, 145, 161, 0.1);
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.1);
  transition: all 0.4s ease;
  
  &:hover {
    transform: translateY(-8px);
    box-shadow: 0 20px 50px rgba(50, 145, 161, 0.2);
    border-color: rgba(50, 145, 161, 0.2);
    
    .product-image img {
      transform: scale(1.05);
    }
    
    .buy-button {
      background: linear-gradient(135deg, #28a745 0%, #1e7e34 100%);
      transform: translateY(-2px);
      box-shadow: 0 6px 20px rgba(40, 167, 69, 0.3);
    }
    
    .sell-button {
      background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
      color: white;
      transform: translateY(-2px);
      box-shadow: 0 6px 20px rgba(50, 145, 161, 0.3);
    }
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
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border: none;
  padding: 0.75rem 1rem;
  border-radius: 10px;
  font-size: 0.85rem;
  font-weight: 600;
  transition: all 0.3s ease;
  box-shadow: 0 4px 15px rgba(50, 145, 161, 0.2);
  flex: 1;
  
  i {
    margin-right: 0.5rem;
    font-size: 0.9rem;
  }
  
  &:hover {
    background: linear-gradient(135deg, #28a745 0%, #1e7e34 100%);
    transform: translateY(-2px);
    box-shadow: 0 6px 20px rgba(40, 167, 69, 0.3);
  }
}

.sell-button {
  background: rgba(50, 145, 161, 0.1);
  color: #3291a1;
  border: 1px solid rgba(50, 145, 161, 0.2);
  padding: 0.75rem 1rem;
  border-radius: 10px;
  font-size: 0.85rem;
  font-weight: 600;
  transition: all 0.3s ease;
  flex: 1;
  
  i {
    margin-right: 0.5rem;
    font-size: 0.9rem;
  }
  
  &:hover {
    background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
    color: white;
    transform: translateY(-2px);
    box-shadow: 0 6px 20px rgba(50, 145, 161, 0.3);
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
  
  .buy-button, .sell-button {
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
