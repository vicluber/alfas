<template>
  <div class="form-section">
    <div class="section-header">
      <i class="pi pi-wallet section-icon"></i>
      <h3 class="section-title">Alias de MercadoPago</h3>
    </div>
    <div class="section-body">
      <div class="mp-alias-section">
        <div class="mp-alias-info">
          <p class="mp-alias-description">
            Tu alias de MercadoPago es utilizado para procesar pagos y transferencias.
          </p>
        </div>
        <div class="mp-alias-form">
          <div class="input-group">
            <label for="mpAlias" class="input-label">
              <i class="pi pi-wallet"></i>
              Alias
            </label>
            <InputText
              id="mpAlias"
              v-model="localMpAlias"
              placeholder="ejemplo.alias.mp"
              :disabled="!isEditing || isSaving"
              class="mp-alias-input"
              @keyup.enter="saveMpAlias"
            />
          </div>
          <div class="button-group">
            <button
              v-if="!isEditing"
              class="edit-btn"
              type="button"
              @click="enableEditing"
            >
              <i class="pi pi-pencil"></i>
              <span>Actualizar Alias</span>
            </button>
            <template v-else>
              <button
                class="cancel-btn"
                type="button"
                @click="cancelEditing"
                :disabled="isSaving"
              >
                <i class="pi pi-times"></i>
                <span>Cancelar</span>
              </button>
              <button
                class="save-btn"
                type="button"
                @click="saveMpAlias"
                :disabled="isSaving || !hasChanged"
              >
                <i class="pi pi-spinner pi-spin" v-if="isSaving"></i>
                <i class="pi pi-check" v-else></i>
                <span>{{ isSaving ? 'Guardando...' : 'Guardar Alias' }}</span>
              </button>
            </template>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, watch } from 'vue'
import InputText from 'primevue/inputtext'
import { usePeopleStore } from '@/js/stores/people'
import { storeToRefs } from 'pinia'
import { useToast } from 'primevue/usetoast'
import api from '@/js/services/api'

const peopleStore = usePeopleStore()
const { mpAlias } = storeToRefs(peopleStore)
const toast = useToast()

const localMpAlias = ref(mpAlias.value || '')
const isSaving = ref(false)
const isEditing = ref(false)

const hasChanged = computed(() => {
  return localMpAlias.value !== (mpAlias.value || '')
})

// Watch for changes in the store to update local value
watch(mpAlias, (newValue) => {
  localMpAlias.value = newValue || ''
})

const enableEditing = () => {
  isEditing.value = true
}

const cancelEditing = () => {
  localMpAlias.value = mpAlias.value || ''
  isEditing.value = false
}

const saveMpAlias = async () => {
  if (!hasChanged.value) {
    return
  }

  isSaving.value = true
  try {
    await api.updatePersonMpAlias({
      mp_alias: localMpAlias.value
    })

    // Update the store
    mpAlias.value = localMpAlias.value

    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Alias de MercadoPago actualizado correctamente.',
      life: 3000,
    })

    // Disable editing after successful save
    isEditing.value = false
  } catch (error) {
    const message = error.response?.data?.message || 'Error al actualizar el alias. Por favor, inténtalo de nuevo.'
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: message,
      life: 3000,
    })
  } finally {
    isSaving.value = false
  }
}
</script>

<style lang="scss" scoped>
.mp-alias-section {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.mp-alias-info {
  padding: 1rem;
  background: #f8f9fa;
  border-radius: 8px;
  border-left: 4px solid #3291a1;
}

.mp-alias-description {
  margin: 0;
  color: #6b7280;
  font-size: 0.9rem;
  line-height: 1.5;
}

.mp-alias-form {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.input-group {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.input-label {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  font-weight: 600;
  color: #374151;
  font-size: 0.9rem;
}

.input-label i {
  color: #3291a1;
}

.mp-alias-input {
  width: 100%;
  padding: 0.75rem;
  border: 2px solid #e5e7eb;
  border-radius: 8px;
  font-size: 1rem;
  transition: all 0.3s ease;
}

.mp-alias-input:focus {
  border-color: #3291a1;
  box-shadow: 0 0 0 3px rgba(50, 145, 161, 0.1);
  outline: none;
}

.mp-alias-input:disabled {
  background-color: #f3f4f6;
  cursor: not-allowed;
  opacity: 0.7;
}

.button-group {
  display: flex;
  gap: 1rem;
  align-items: stretch;
}

.edit-btn,
.save-btn,
.cancel-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  padding: 0.75rem 1.5rem;
  font-size: 0.95rem;
  line-height: 1.5;
  transition: all 0.3s ease;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  font-weight: 600;
  height: 44px;
  box-sizing: border-box;
}

.edit-btn {
  background: linear-gradient(135deg, #6b7280 0%, #4b5563 100%);
  color: white;
}

.edit-btn:hover {
  background: linear-gradient(135deg, #4b5563 0%, #374151 100%);
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(107, 114, 128, 0.3);
}

.cancel-btn {
  background: #e5e7eb;
  color: #374151;
}

.cancel-btn:hover {
  background: #d1d5db;
}

.save-btn {
  background: linear-gradient(135deg, #3291a1 0%, #2a7a87 100%);
  color: white;
}

.save-btn:hover:not(:disabled) {
  background: linear-gradient(135deg, #2a7a87 0%, #236570 100%);
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
}

.save-btn:disabled,
.cancel-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

@media (max-width: 768px) {
  .button-group {
    flex-direction: column;
    width: 100%;
  }

  .edit-btn,
  .save-btn,
  .cancel-btn {
    width: 100%;
    justify-content: center;
  }
}
</style>
