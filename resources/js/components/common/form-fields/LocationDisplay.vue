<template>
    <div class="row">
      <div class="location-row col-12 mb-3" v-if="country">
        <span class="location-label">País:</span>
        <span class="location-value">{{ country.country_name || country.name }}</span>
      </div>
      <div class="location-row col-12 mb-3" v-if="state">
        <span class="location-label">Provincia:</span>
        <span class="location-value">{{ state.name }}</span>
      </div>
      <div class="location-row col-12 mb-3" v-if="city">
        <span class="location-label">Ciudad:</span>
        <span class="location-value">{{ city.name }}</span>
      </div>
      <div class="location-row col-12 mb-3" v-if="neighborhood">
        <span class="location-label">Barrio:</span>
        <span class="location-value">{{ neighborhood.name }}</span>
      </div>
    </div>
</template>

<script setup>
const props = defineProps({
  country: { type: Object, default: null },
  state: { type: Object, default: null },
  city: { type: Object, default: null },
  neighborhood: { type: Object, default: null },
})
</script>

<style lang="scss" scoped>

.location-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 0.5rem 0;
  border-bottom: 1px solid #e9ecef;
}

</style>