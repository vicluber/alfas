<template>
  <div class="external-dashboard">
    <!-- Tab Navigation -->
    <div class="tab-navigation">
      <ul class="nav nav-tabs">
        <li class="nav-item">
          <button 
            class="nav-link" 
            :class="{ active: activeTab === 'products' }"
            @click="activeTab = 'products'"
          >
            Productos
          </button>
        </li>
        <li class="nav-item">
          <button 
            class="nav-link" 
            :class="{ active: activeTab === 'plan' }"
            @click="activeTab = 'plan'"
          >
            Obtener Plan
          </button>
        </li>
      </ul>
    </div>

    <!-- Tab Content -->
    <div class="tab-content">
      <div v-show="activeTab === 'products'" class="tab-pane">
        <MarketProducts />
      </div>
      <div v-show="activeTab === 'plan'" class="tab-pane">
        <GetPlan />
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import MarketProducts from '@/js/components/common/MarketProducts.vue'
import GetPlan from '@/js/components/common/GetPlan.vue'

const activeTab = ref('products')
</script>

