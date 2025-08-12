<template>
<div class="d-flex justify-content-center align-items-center" style="min-height: 100vh; padding: 2rem 0;">
    <div class="w-100" style="max-width: 600px;">
      <h2 class="mb-4">Configuración de Perfil</h2>
      
      <!-- User Information Section -->
      <div class="card mb-4">
        <div class="card-header">
          <h5 class="mb-0">Información Personal</h5>
        </div>
        <div class="card-body">
          <div class="row mb-3">
            <div class="col-md-6">
              <label class="form-label fw-bold">Nombre:</label>
              <p class="mb-0">{{ firstName || 'No especificado' }}</p>
            </div>
            <div class="col-md-6">
              <label class="form-label fw-bold">Apellido:</label>
              <p class="mb-0">{{ lastName || 'No especificado' }}</p>
            </div>
          </div>
          
          <div class="row mb-3">
            <div class="col-12">
              <label class="form-label fw-bold">Correo electrónico:</label>
              <p class="mb-0">{{ email || 'No especificado' }}</p>
            </div>
          </div>
          
          <div class="row mb-3">
            <div class="col-md-8">
              <label class="form-label fw-bold">Dirección:</label>
              <p class="mb-0">{{ address || 'No especificada' }}</p>
            </div>
            <div class="col-md-4">
              <label class="form-label fw-bold">Código Postal:</label>
              <p class="mb-0">{{ postalCode || 'No especificado' }}</p>
            </div>
          </div>
          
          <div class="row mb-3">
            <div class="col-md-6">
              <label class="form-label fw-bold">Provincia:</label>
              <p class="mb-0">{{ stateName || 'No especificada' }}</p>
            </div>
            <div class="col-md-6">
              <label class="form-label fw-bold">Ciudad:</label>
              <p class="mb-0">{{ cityName || 'No especificada' }}</p>
            </div>
          </div>
        </div>
      </div>

      <!-- Password Change Section -->
      <div class="card">
        <div class="card-header">
          <h5 class="mb-0">Cambiar Contraseña</h5>
        </div>
        <div class="card-body">
          <FormInputField name="newPassword" label="Nueva Contraseña" initialValue="" :className="className">
            <template #input="{ field }">
              <InputText v-bind="field" inputId="newPassword" type="password" class="w-100" />
            </template>
          </FormInputField>

          <FormInputField name="confirmPassword" label="Confirmar Contraseña" initialValue="" :className="className">
            <template #input="{ field }">
              <InputText v-bind="field" inputId="confirmPassword" type="password" class="w-100" />
            </template>
          </FormInputField>
        </div>
      </div>
    </div>
</div>
</template>
<script setup>
import FormInputField from '../../../js/components/common/form-fields/FormInputField.vue'
import InputText from 'primevue/inputtext'
import { useUserStore } from '../../stores/user'
import { useStateStore } from '../../stores/state'
import { useCityStore } from '../../stores/city'
import { storeToRefs } from 'pinia'
import { computed } from 'vue'

const userStore = useUserStore();
const stateStore = useStateStore();
const cityStore = useCityStore();

const { firstName, lastName, email, address, postalCode, cityId, stateId, user } = storeToRefs(userStore);

const stateName = computed(() => {
  if (!stateId.value) return null;
  const state = stateStore.getStateById(stateId.value);
  return state?.name || null;
});

const cityName = computed(() => {
  if (!cityId.value) return null;
  const city = cityStore.getCityById(cityId.value);
  return city?.name || null;
});


// Optional className if passed as a prop or fixed default
const className = 'w-full'
</script>
