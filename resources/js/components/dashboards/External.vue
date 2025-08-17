<template>
  <div class="external-dashboard p-4">
    <!-- Alfas Plan Purchase Card -->
    <div class="plan-section mb-5">
      <AlfasPlanCard @purchase="handlePlanPurchase" />
    </div>

    <!-- Global Marketplace Section -->
    <div class="marketplace-section">
      <div class="section-header mb-4">
        <h3 class="section-title">
          <i class="pi pi-shopping-bag me-2"></i>
          Marketplace Global de Descuentos
        </h3>
        <p class="section-subtitle text-muted">
          Descubre ofertas exclusivas de otros usuarios o encuentra el descuento perfecto para tu próximo viaje
        </p>
      </div>

      <!-- Marketplace Filters -->
      <div class="marketplace-filters mb-4">
        <div class="row g-3">
          <div class="col-md-3">
            <InputText 
              v-model="searchQuery" 
              placeholder="Buscar productos..." 
              class="w-100"
            />
          </div>
          <div class="col-md-3">
            <Dropdown 
              v-model="selectedCategory" 
              :options="categories" 
              placeholder="Todas las categorías"
              class="w-100"
            />
          </div>
          <div class="col-md-3">
            <Dropdown 
              v-model="selectedCity" 
              :options="cities" 
              placeholder="Todas las ciudades"
              class="w-100"
            />
          </div>
          <div class="col-md-3">
            <Dropdown 
              v-model="sortBy" 
              :options="sortOptions" 
              placeholder="Ordenar por"
              class="w-100"
            />
          </div>
        </div>
      </div>

      <!-- Marketplace Products Grid -->
      <div class="marketplace-grid">
        <div class="row g-4">
          <div class="col-lg-4 col-md-6" v-for="product in filteredProducts" :key="product.id">
            <ProductItem :product="product" />
          </div>
        </div>
      </div>

      <!-- Load More Button -->
      <div class="text-center mt-4" v-if="hasMoreProducts">
        <Button 
          label="Cargar Más Productos" 
          icon="pi pi-refresh" 
          class="p-button-outlined"
          @click="loadMoreProducts"
        />
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { Card, Button, InputText, Dropdown } from 'primevue'
import { useToast } from 'primevue/usetoast'
import { useCityStore } from '@/js/stores/city'
import AlfasPlanCard from '@/js/components/common/AlfasPlanCard.vue'
import ProductItem from '@/js/components/common/ProductItem.vue'

const toast = useToast()
const cityStore = useCityStore()

// Search and filter states
const searchQuery = ref('')
const selectedCategory = ref(null)
const selectedCity = ref(null)
const sortBy = ref(null)
const hasMoreProducts = ref(true)

// Filter options
const categories = ref([
  { label: 'Restaurantes', value: 'restaurants' },
  { label: 'Entretenimiento', value: 'entertainment' },
  { label: 'Compras', value: 'shopping' },
  { label: 'Transporte', value: 'transport' },
  { label: 'Actividades', value: 'activities' }
])

const cities = computed(() => 
  cityStore.cities.map(city => ({ 
    label: city.name, 
    value: city.id 
  }))
)

const sortOptions = ref([
  { label: 'Precio: Menor a Mayor', value: 'price_asc' },
  { label: 'Precio: Mayor a Menor', value: 'price_desc' },
  { label: 'Descuento: Mayor a Menor', value: 'discount_desc' },
  { label: 'Más Recientes', value: 'newest' }
])

// Mock marketplace products data
const marketplaceProducts = ref([
  {
    id: 1,
    name: 'Cena para 2 en Restaurante Gourmet',
    description: 'Experiencia gastronómica única con menú degustación de 5 tiempos',
    price: 120,
    discount: 38,
    category: 'restaurants',
    seller: 'María González',
    file: null,
    business: {
      name: 'Restaurante Gourmet',
      city: { name: 'Buenos Aires' },
      state: { name: 'Argentina' }
    }
  },
  {
    id: 2,
    name: 'Tour Guiado por el Centro Histórico',
    description: 'Recorrido de 3 horas por los sitios más emblemáticos de la ciudad',
    price: 45,
    discount: 33,
    category: 'activities',
    seller: 'Carlos Rivera',
    file: null,
    business: {
      name: 'Tours Madrid',
      city: { name: 'Madrid' },
      state: { name: 'España' }
    }
  },
  {
    id: 3,
    name: 'Spa Day Completo',
    description: 'Día de relajación con masajes, sauna y tratamientos faciales',
    price: 180,
    discount: 45,
    category: 'entertainment',
    seller: 'Ana López',
    file: null,
    business: {
      name: 'Spa Barcelona',
      city: { name: 'Barcelona' },
      state: { name: 'España' }
    }
  },
  {
    id: 4,
    name: 'Shopping en Centro Comercial Premium',
    description: 'Voucher de $100 para usar en cualquier tienda del centro comercial',
    price: 100,
    discount: 30,
    category: 'shopping',
    seller: 'Roberto Sánchez',
    file: null,
    business: {
      name: 'Mall Premium',
      city: { name: 'México DF' },
      state: { name: 'México' }
    }
  },
  {
    id: 5,
    name: 'Transporte Privado Aeropuerto',
    description: 'Traslado privado desde/hacia el aeropuerto en vehículo premium',
    price: 60,
    discount: 33,
    category: 'transport',
    seller: 'Luis Fernández',
    file: null,
    business: {
      name: 'Lima Transport',
      city: { name: 'Lima' },
      state: { name: 'Perú' }
    }
  },
  {
    id: 6,
    name: 'Clase de Cocina Local',
    description: 'Aprende a cocinar platos tradicionales con chef profesional',
    price: 80,
    discount: 31,
    category: 'activities',
    seller: 'Carmen Valdez',
    file: null,
    business: {
      name: 'Cocina Cusco',
      city: { name: 'Cusco' },
      state: { name: 'Perú' }
    }
  }
])

// Computed filtered products
const filteredProducts = computed(() => {
  let filtered = marketplaceProducts.value

  // Filter by search query
  if (searchQuery.value) {
    filtered = filtered.filter(product => 
      product.name.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
      product.description.toLowerCase().includes(searchQuery.value.toLowerCase())
    )
  }

  // Filter by category
  if (selectedCategory.value) {
    filtered = filtered.filter(product => product.category === selectedCategory.value)
  }

  // Filter by city (simplified, in real app would match city IDs)
  if (selectedCity.value) {
    const selectedCityName = cities.value.find(c => c.value === selectedCity.value)?.label
    if (selectedCityName) {
      filtered = filtered.filter(product => product.business?.city?.name === selectedCityName)
    }
  }

  // Sort products
  if (sortBy.value) {
    switch (sortBy.value) {
      case 'price_asc':
        filtered.sort((a, b) => {
          const priceA = a.price - (a.price * a.discount / 100)
          const priceB = b.price - (b.price * b.discount / 100)
          return priceA - priceB
        })
        break
      case 'price_desc':
        filtered.sort((a, b) => {
          const priceA = a.price - (a.price * a.discount / 100)
          const priceB = b.price - (b.price * b.discount / 100)
          return priceB - priceA
        })
        break
      case 'discount_desc':
        filtered.sort((a, b) => b.discount - a.discount)
        break
      case 'newest':
        filtered.sort((a, b) => b.id - a.id)
        break
    }
  }

  return filtered
})

// Actions
const handlePlanPurchase = (planData) => {
  toast.add({
    severity: 'info',
    summary: 'Plan de Compra',
    detail: `Procesando compra del plan: $${planData.price}/${planData.period}`,
    life: 3000
  })
}

// Note: buyDiscount is now handled by ProductItem component

const loadMoreProducts = () => {
  toast.add({
    severity: 'info',
    summary: 'Cargando',
    detail: 'Cargando más productos...',
    life: 3000
  })
  // In real app, would load more products from API
  hasMoreProducts.value = false
}

onMounted(async () => {
  await cityStore.loadCities()
})
</script>

<style scoped>
.external-dashboard {
  max-width: 1200px;
  margin: 0 auto;
}

/* Marketplace Styles */
.section-header {
  text-align: center;
}

.section-title {
  color: var(--primary-color);
  font-weight: 600;
}

.marketplace-filters {
  background: #f8f9fa;
  padding: 1.5rem;
  border-radius: 12px;
}

/* Product grid specific styles */

/* Responsive Design */
@media (max-width: 768px) {
  .external-dashboard {
    padding: 1rem;
  }
  
  .marketplace-filters .row > div {
    margin-bottom: 0.75rem;
  }
}
</style>

