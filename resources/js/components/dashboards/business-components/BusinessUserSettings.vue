<template>
  <UserSettings />
  
  <!-- Business Logo Section -->
  <div class="user-settings-container">
    <div class="settings-background">
      <div class="settings-content">
        <div class="settings-body">
          <div class="form-section">
            <div class="section-header">
              <i class="pi pi-image section-icon"></i>
              <h3 class="section-title">Logo del Negocio</h3>
            </div>
            <div class="section-body">
              <BaseForm @submit="onSave">
                <div class="logo-upload-section">
                  <p class="logo-description">
                    Sube el logo de tu negocio para personalizar tu perfil y hacerlo más reconocible para los clientes.
                  </p>
                  <div class="upload-field-container">
                    <FileUploadField @upload-success="onFileUpload" folder="busineses-logos" />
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
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import { ref, provide } from 'vue';
import { useToast } from 'primevue/usetoast';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { FileUploadField } from '@/js/components/common/form-fields';
import api from '@/js/services/api';
import UserSettings from '@/js/components/views/UserSettings.vue'
const toast = useToast();
const uploadedFileData = ref(null);
const fileUploadedSuccessfully = ref(false);
provide('fileUploadedSuccessfully', fileUploadedSuccessfully);

const onFileUpload = (data) => {
  uploadedFileData.value = data;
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
@import '/resources/css/user-settings.scss';

.logo-upload-section {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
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

// Ensure proper spacing between UserSettings and logo section
.user-settings-container:last-child {
  margin-top: 2rem;
}
</style>
