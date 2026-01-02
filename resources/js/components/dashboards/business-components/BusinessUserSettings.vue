<template>
  <!-- Business Logo Section -->
  <div class="form-section">
    <div class="section-header">
      <i class="pi pi-image section-icon"></i>
      <h3 class="section-title">Logo del Negocio</h3>
      <div class="section-subtitle" v-if="businessName">{{ businessName }}</div>
    </div>
    <div class="section-body">
      <BaseForm @submit="onSave" :validation-schema="validationSchema">
        <div class="logo-upload-section">
          <!-- Current Logo Display -->
          <div class="current-logo-section" v-if="businessLogoUrl">
            <div class="current-logo-label">Logo Actual:</div>
            <div class="current-logo-container">
              <img :src="businessLogoUrl" :alt="businessName" class="current-logo-image" />
            </div>
          </div>
          
          <p class="logo-description">
            {{ businessLogoUrl ? 'Actualiza el logo de tu negocio:' : 'Sube el logo de tu negocio para personalizar tu perfil y hacerlo más reconocible para los clientes.' }}
          </p>
          <div class="upload-field-container">
            <FileUploadField folder="logos" @upload-success="onFileUpload" class="logo-file-upload"/>
          </div>
          <div class="logo-actions">
            <Button 
              type="submit" 
              label="Guardar Logo" 
              class="btn-primary save-logo-btn" 
              :disabled="!fileUploadedSuccessfully"
            >
              <i class="pi pi-save"></i>
              <span>Guardar Logo</span>
            </Button>
          </div>
        </div>
      </BaseForm>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import { ref, provide } from 'vue';
import { useToast } from 'primevue/usetoast';
import * as yup from 'yup';
import BaseForm from '@/js/components/common/BaseForm.vue';
import api from '@/js/services/api';
import { useBusinessStore } from '@/js/stores/business';
import { storeToRefs } from 'pinia';

// Minimal validation schema - form only has file upload, no fields to validate
const validationSchema = yup.object({});
import { FileUploadField } from '@/js/components/common/form-fields';

const toast = useToast();
const businessStore = useBusinessStore();
const { businessName, businessLogoUrl } = storeToRefs(businessStore);
const uploadedFileData = ref(null);
const fileUploadedSuccessfully = ref(false);
provide('fileUploadedSuccessfully', fileUploadedSuccessfully);

const onFileUpload = (data) => {
  uploadedFileData.value = data;
  fileUploadedSuccessfully.value = true;
  
  // Update the business store with new logo data to refresh preview
  if (businessStore.currentBusiness) {
    businessStore.currentBusiness.logo = {
      file_path: data.stored_file_name
    };
  }
};


const onSave = async () => {
  try {
    await api.updateBusinessLogo({ file: uploadedFileData.value });
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Logo actualizado correctamente', life: 3000 });
  } catch (error) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo actualizar el logo', life: 3000 });
  }
};
</script>

<style lang="scss" scoped>
.logo-upload-section {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.current-logo-section {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
  padding: 1.5rem;
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  border-radius: 16px;
  border: 1px solid rgba(50, 145, 161, 0.1);
}

.current-logo-label {
  font-size: 0.9rem;
  font-weight: 600;
  color: #495057;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.current-logo-container {
  display: flex;
  justify-content: center;
  align-items: center;
  width: 120px;
  height: 120px;
  border-radius: 12px;
  background: white;
  box-shadow: 0 4px 12px rgba(50, 145, 161, 0.15);
  overflow: hidden;
  border: 2px solid rgba(50, 145, 161, 0.1);
}

.current-logo-image {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.3s ease;
}

.current-logo-image:hover {
  transform: scale(1.05);
}

.logo-description {
  color: #6c757d;
  font-size: 0.9rem;
  line-height: 1.5;
  margin: 0;
  text-align: center;
  padding: 0 1rem;
}

.upload-field-container {
  display: flex;
  justify-content: center;
  padding: 1rem 0;
}

.logo-actions {
  display: flex;
  justify-content: center;
  padding-top: 1rem;
}

.save-logo-btn {
  min-width: 200px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  
  &:disabled {
    opacity: 0.6;
    cursor: not-allowed;
  }
}

.section-subtitle {
  font-size: 0.9rem;
  color: #6c757d;
  font-weight: 500;
  margin-top: 0.25rem;
  font-style: italic;
}
</style>
