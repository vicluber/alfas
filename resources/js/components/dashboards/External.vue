<template>
  <div class="external-dashboard-wrapper">
    <!-- Show marketplace when user has active plan -->
    <ExternalWithActivePlan v-if="planStatus.is_currently_active" />
    
    <!-- Show no plan message when user doesn't have active plan -->
    <ExternalWithoutActivePlan v-else />
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useUserStore } from '@/js/stores/user'
import { storeToRefs } from 'pinia'
import api from '@/js/services/api'
import ExternalWithActivePlan from './external-components/ExternalWithActivePlan.vue'
import ExternalWithoutActivePlan from './external-components/ExternalWithoutActivePlan.vue'

const userStore = useUserStore()
const { email } = storeToRefs(userStore)

const planStatus = ref({ has_plan: false, is_currently_active: false })
const planStatusLoading = ref(false)

const fetchPlanStatus = async () => {
  if (!email.value) return
  
  planStatusLoading.value = true
  try {
    const response = await api.checkPlanStatus(email.value)
    planStatus.value = response.data
  } catch (error) {
    console.error('Error fetching plan status:', error)
    planStatus.value = { has_plan: false, is_currently_active: false }
  } finally {
    planStatusLoading.value = false
  }
}

onMounted(() => {
  fetchPlanStatus()
})
</script>
