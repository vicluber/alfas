<template>
  <div class="external-dashboard">
    <!-- Hero Section with Plan Card -->
    <div class="hero-section">
      <div class="hero-content">
        <div class="hero-text">
          <h1 class="hero-title">
            <i class="pi pi-star hero-icon"></i>
            Descubre el Mundo con Alfas
          </h1>
          <p class="hero-subtitle">
            Accede a descuentos exclusivos y vive experiencias únicas en tus destinos favoritos
          </p>
        </div>
        <div class="plan-section">
          <AlfasPlanCard @purchase="handlePlanPurchase" />
        </div>
      </div>
    </div>

    <!-- Global Marketplace Section -->
    <div class="marketplace-section">
      <div class="marketplace-container">
        <div class="section-header">
          <div class="section-header-content">
            <h2 class="section-title">
              <i class="pi pi-shopping-bag section-icon"></i>
              Marketplace Global de Descuentos
            </h2>
            <p class="section-subtitle">
              Descubre ofertas exclusivas de otros usuarios o encuentra el descuento perfecto para tu próximo viaje
            </p>
          </div>
        </div>

        <!-- Marketplace Filters -->
        <div class="marketplace-filters">
          <div class="filters-header">
            <h3 class="filters-title">
              <i class="pi pi-filter filters-icon"></i>
              Encuentra tu oferta perfecta
            </h3>
          </div>
          <div class="filters-grid">
            <div class="filter-item">
              <label class="filter-label">Buscar</label>
              <InputText 
                v-model="searchQuery" 
                placeholder="Buscar productos..." 
                class="filter-input"
              />
            </div>
            <div class="filter-item">
              <label class="filter-label">Categoría</label>
              <Dropdown 
                v-model="selectedCategory" 
                :options="categories" 
                placeholder="Todas las categorías"
                class="filter-input"
              />
            </div>
            <div class="filter-item">
              <label class="filter-label">Ciudad</label>
              <Dropdown 
                v-model="selectedCity" 
                :options="cities" 
                placeholder="Todas las ciudades"
                class="filter-input"
              />
            </div>
            <div class="filter-item">
              <label class="filter-label">Ordenar</label>
              <Dropdown 
                v-model="sortBy" 
                :options="sortOptions" 
                placeholder="Ordenar por"
                class="filter-input"
              />
            </div>
          </div>
        </div>

        <!-- Marketplace Products Grid -->
        <div class="marketplace-grid">
          <div class="products-container">
            <div class="row g-4">
              <div class="col-lg-4 col-md-6" v-for="product in filteredProducts" :key="product.id">
                <div class="product-wrapper">
                  <ProductItem :product="product" />
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Load More Button -->
        <div class="load-more-section" v-if="hasMoreProducts">
          <Button 
            label="Descubrir Más Ofertas" 
            icon="pi pi-plus-circle" 
            class="load-more-btn"
            @click="loadMoreProducts"
          />
        </div>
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

<style lang="scss" scoped>
/* Main Container */
.external-dashboard {
  min-height: 100vh;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
}

/* Hero Section */
.hero-section {
  padding: 2rem 2rem 3rem;
  position: relative;
  overflow: hidden;
}

.hero-section::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="grid" width="10" height="10" patternUnits="userSpaceOnUse"><path d="M 10 0 L 0 0 0 10" fill="none" stroke="rgba(255,255,255,0.1)" stroke-width="0.5"/></pattern></defs><rect width="100" height="100" fill="url(%23grid)"/></svg>');
  opacity: 0.3;
}

.hero-content {
  max-width: 1200px;
  margin: 0 auto;
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 4rem;
  align-items: center;
  position: relative;
  z-index: 1;
}

.hero-text {
  color: white;
  animation: slideInLeft 0.8s ease-out;
}

.hero-title {
  font-size: 3.5rem;
  font-weight: 800;
  margin-bottom: 1.5rem;
  line-height: 1.2;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
}

.hero-icon {
  color: $highlight-primary;
  margin-right: 1rem;
  text-shadow: 0 2px 10px rgba(255, 215, 0, 0.5);
}

.hero-subtitle {
  font-size: 1.3rem;
  opacity: 0.95;
  line-height: 1.6;
  margin: 0;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

.plan-section {
  animation: slideInRight 0.8s ease-out;
}

/* Marketplace Section */
.marketplace-section {
  background: #f8f9fa;
  min-height: 60vh;
  position: relative;
}

.marketplace-section::before {
  content: '';
  position: absolute;
  top: -50px;
  left: 0;
  right: 0;
  height: 100px;
  background: linear-gradient(135deg, #3291a1 0%, #f8f9fa 100%);
  clip-path: polygon(0 50px, 100% 0, 100% 100%, 0 100%);
}

.marketplace-container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 3rem 2rem 2rem;
  position: relative;
  z-index: 1;
}

/* Section Header */
.section-header {
  text-align: center;
  margin-bottom: 4rem;
}

.section-header-content {
  max-width: 600px;
  margin: 0 auto;
}

.section-title {
  font-size: 2.5rem;
  color: #2c3e50;
  font-weight: 700;
  margin-bottom: 1rem;
  position: relative;
}

.section-icon {
  color: #3291a1;
  margin-right: 1rem;
}

.section-subtitle {
  font-size: 1.1rem;
  color: #6c757d;
  line-height: 1.6;
  margin: 0;
}

/* Filters Section */
.marketplace-filters {
  background: white;
  border-radius: 20px;
  padding: 2.5rem;
  margin-bottom: 3rem;
  box-shadow: 0 10px 40px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
  animation: fadeInUp 0.6s ease-out;
}

.filters-header {
  text-align: center;
  margin-bottom: 2rem;
}

.filters-title {
  font-size: 1.5rem;
  color: #2c3e50;
  font-weight: 600;
  margin: 0;
}

.filters-icon {
  color: #3291a1;
  margin-right: 0.75rem;
}

.filters-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 1.5rem;
}

.filter-item {
  display: flex;
  flex-direction: column;
}

.filter-label {
  font-weight: 600;
  color: #495057;
  margin-bottom: 0.5rem;
  font-size: 0.9rem;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.filter-input {
  width: 100%;
  border-radius: 12px;
  border: 2px solid #e9ecef;
  transition: all 0.3s ease;
}

.filter-input:focus {
  border-color: #3291a1;
  box-shadow: 0 0 0 3px rgba(50, 145, 161, 0.1);
}

/* Products Grid */
.marketplace-grid {
  animation: fadeInUp 0.8s ease-out;
}

.products-container {
  margin-bottom: 3rem;
}

.product-wrapper {
  height: 100%;
  animation: fadeInUp 0.6s ease-out;
  transition: transform 0.3s ease;
}

.product-wrapper:hover {
  transform: translateY(-5px);
}

/* Load More Section */
.load-more-section {
  text-align: center;
  padding: 2rem;
}

.load-more-btn {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  border: none;
  border-radius: 50px;
  padding: 1rem 2.5rem;
  font-size: 1.1rem;
  font-weight: 600;
  color: white;
  box-shadow: 0 8px 25px rgba(50, 145, 161, 0.3);
  transition: all 0.3s ease;
}

.load-more-btn:hover {
  transform: translateY(-3px);
  box-shadow: 0 12px 35px rgba(50, 145, 161, 0.4);
  background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
}

/* Animations */
@keyframes slideInLeft {
  from {
    opacity: 0;
    transform: translateX(-50px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

@keyframes slideInRight {
  from {
    opacity: 0;
    transform: translateX(50px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* Grid Layout for smaller screens */
@media (max-width: 1024px) {
  .hero-content {
    grid-template-columns: 1fr;
    gap: 3rem;
    text-align: center;
  }
  
  .hero-title {
    font-size: 2.8rem;
  }
}

@media (max-width: 768px) {
  .hero-section {
    padding: 1.5rem 1rem 2rem;
  }
  
  .hero-title {
    font-size: 2.2rem;
  }
  
  .hero-subtitle {
    font-size: 1.1rem;
  }
  
  .marketplace-container {
    padding: 2rem 1rem 1rem;
  }
  
  .section-title {
    font-size: 2rem;
  }
  
  .marketplace-filters {
    padding: 2rem 1.5rem;
  }
  
  .filters-grid {
    grid-template-columns: 1fr;
    gap: 1rem;
  }
}
</style>

