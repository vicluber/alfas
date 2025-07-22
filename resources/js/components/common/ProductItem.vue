<template>
  <Card class="product-card h-100">
    <template #header>
      <img v-if="product.file" :src="`/storage/${product.file.file_path}`" :alt="product.name" class="product-image" />
    </template>
    <template #title>
      <div class="d-flex justify-content-between align-items-center">
        <h5 class="mb-0">{{ product.name }}</h5>
        <div class="d-flex flex-column align-items-end">
          <span class="original-price">${{ Number(product.price).toFixed(2) }}</span>
          <span class="discounted-price">${{ discountedPrice }}</span>
        </div>
      </div>
    </template>
    <template #content>
      <p class="mb-2">{{ product.description }}</p>
    </template>
    <template #footer>
      <div class="d-flex justify-content-between">
        <Button label="Comprar" icon="pi pi-shopping-cart" size="small" @click="buyProduct" />
        <Button label="MercadoPago" icon="pi pi-credit-card" size="small" severity="success" @click="buyWithMercadoPago" />
        <Button v-if="isTourist" label="Vender" icon="pi pi-dollar" size="small" severity="secondary" @click="sellProduct" />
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
const isTourist = computed(() => userStore.role === 'tourist');
const discountedPrice = computed(() => {
  const price = Number(props.product.price);
  const discountPercent = Number(props.product.discount) || 0;
  const finalPrice = price - price * discountPercent / 100;
  return finalPrice.toFixed(2);
});
const toast = useToast();

const buyProduct = async () => {
  try {
    await api.createPurchase({
      product_id: props.product.id,
      quantity: 1,
      total_price: props.product.price,
    });
    toast.add({
      severity: 'success',
      summary: 'Compra exitosa',
      detail: 'La compra ha sido registrada.',
      life: 3000,
    });
  } catch (err) {
    console.error('Failed to create purchase', err);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudo registrar la compra.',
      life: 3000,
    });
  }
};

const buyWithMercadoPago = async () => {
  try {
    const response = await api.createMercadoPagoPurchase({
      product_id: props.product.id,
      quantity: 1,
      total_price: props.product.price,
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
.product-image {
  width: 100%;
  height: 180px;
  object-fit: cover;
}
.original-price {
  font-size: 0.9rem;
  text-decoration: line-through;
  color: #6c757d;
}

.discounted-price {
  font-weight: bold;
  font-size: 1.2rem;
  color: #30455B;
}
.product-card {
  position: relative;
  transition: transform 0.2s, box-shadow 0.2s;
}
.product-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 5px 15px rgba(0,0,0,0.1);
}
</style>
