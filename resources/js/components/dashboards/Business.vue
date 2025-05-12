<template>
  <div class="p-3 component-main">
    <!-- Actions Row -->
    <div class="row mb-4">
      <div class="col-12">
        <div class="text-center">
          <router-link to="/business/create-product" custom v-slot="{ navigate }">
            <Button label="Create Product" severity="secondary" @click="navigate" icon="pi pi-plus"
              class="p-button-primary" />
          </router-link>
        </div>
      </div>
    </div>

    <!-- Search and Filter -->
    <!--<div class="row mb-4">
      <div class="col-md-6 mb-2 mb-md-0">
        <span class="p-input-icon-left w-100">
          <i class="pi pi-search" />
          <InputText placeholder="Search products" class="w-100" />
        </span>
      </div>
      <div class="col-md-6">
        <div class="d-flex gap-2">
          <Dropdown 
            placeholder="Status" 
            :options="['All', 'Active', 'Out of Stock', 'On Sale']"
            class="flex-grow-1"
          />
          <Dropdown 
            placeholder="Sort by" 
            :options="['Newest', 'Price: Low to High', 'Price: High to Low', 'Best Selling']"
            class="flex-grow-1"
          />
        </div>
      </div>
    </div>-->

    <!-- Products Grid -->
    <div class="row">
      <!-- Product Card -->
      <div class="col-md-6 col-lg-4 mb-4" v-for="product in mockProducts" :key="product.id">
        <Card class="product-card h-100">
          <template #header>
            <img :src="product.image" :alt="product.title" class="product-image" />
            <Badge :value="product.status" :severity="getStatusSeverity(product.status)" class="status-badge" />
          </template>
          
          <template #title>
            <div class="d-flex justify-content-between align-items-center">
              <h5 class="mb-0">{{ product.title }}</h5>
              <span class="product-price">${{ product.price.toFixed(2) }}</span>
            </div>
          </template>
          
          <template #content>
            <p class="mb-2">{{ product.description }}</p>
            <small class="text-muted">Added: {{ product.dateAdded }}</small>
            <div class="product-stats d-flex gap-3 mt-2">
              <small><i class="pi pi-eye"></i> {{ product.views }}</small>
              <small><i class="pi pi-shopping-cart"></i> {{ product.sales }}</small>
              <small><i class="pi pi-star"></i> {{ product.rating }}</small>
            </div>
          </template>
          
          <template #footer>
            <div class="d-flex justify-content-between">
              <Button icon="pi pi-pencil" class="p-button-text p-button-sm" />
              <Button icon="pi pi-eye" class="p-button-text p-button-sm" />
              <Button icon="pi pi-trash" class="p-button-text p-button-danger p-button-sm" />
              <Button label="Quick Sale" icon="pi pi-shopping-cart" class="p-button-sm" />
            </div>
          </template>
        </Card>
      </div>
    </div>

  </div>
</template>
  
<script setup>
import { Button, Card, Badge } from 'primevue';
import { ref } from 'vue';

// Mock data
const mockProducts = ref([
  {
    id: 1,
    title: 'Premium Hotel Room',
    price: 129.99,
    description: 'Luxury accommodation with breakfast included',
    image: 'https://via.placeholder.com/300x200',
    dateAdded: '2025-04-12',
    status: 'Active',
    views: 245,
    sales: 18,
    rating: 4.7
  },
  {
    id: 2,
    title: 'City Tour Package',
    price: 49.99,
    description: 'Full day city tour with professional guide',
    image: 'https://via.placeholder.com/300x200',
    dateAdded: '2025-04-10',
    status: 'On Sale',
    views: 187,
    sales: 32,
    rating: 4.2
  },
  {
    id: 3,
    title: 'Airport Transfer',
    price: 25.00,
    description: 'Comfortable transportation to/from airport',
    image: 'https://via.placeholder.com/300x200',
    dateAdded: '2025-04-08',
    status: 'Low Stock',
    views: 98,
    sales: 14,
    rating: 4.5
  },
  {
    id: 4,
    title: 'Museum Pass',
    price: 19.99,
    description: 'Access to all major museums in the city',
    image: 'https://via.placeholder.com/300x200',
    dateAdded: '2025-04-05',
    status: 'Out of Stock',
    views: 156,
    sales: 27,
    rating: 4.8
  },
  {
    id: 5,
    title: 'Dinner Cruise',
    price: 89.99,
    description: 'Romantic dinner cruise with live music',
    image: 'https://via.placeholder.com/300x200',
    dateAdded: '2025-04-03',
    status: 'Active',
    views: 210,
    sales: 22,
    rating: 4.9
  },
  {
    id: 6,
    title: 'Adventure Day Trip',
    price: 139.99,
    description: 'Exciting outdoor activities and nature exploration',
    image: 'https://via.placeholder.com/300x200',
    dateAdded: '2025-04-01',
    status: 'Featured',
    views: 275,
    sales: 41,
    rating: 4.6
  }
]);

// Helper function to determine badge color based on status
const getStatusSeverity = (status) => {
  switch (status) {
    case 'Active': return 'success';
    case 'On Sale': return 'info';
    case 'Featured': return 'warning';
    case 'Low Stock': return 'warning';
    case 'Out of Stock': return 'danger';
    default: return 'secondary';
  }
};
</script>

<style scoped>
.product-image {
  width: 100%;
  height: 180px;
  object-fit: cover;
}

.status-badge {
  position: absolute;
  top: 10px;
  right: 10px;
}

.product-price {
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

.product-stats {
  color: #606060;
}
</style>
