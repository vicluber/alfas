<template>
  <div class="file-upload-container">
    <label class="form-label">
      Adjuntar Archivo <span class="required-asterisk">*</span>
    </label>
    
    <!-- Loading State -->
    <div v-if="isUploading" class="upload-loading-section">
      <div class="loading-card">
        <i class="pi pi-spinner pi-spin loading-icon"></i>
        <span class="loading-text">Subiendo archivo...</span>
      </div>
    </div>

    <!-- Upload State -->
    <div v-else-if="!isUploaded" class="upload-section" :class="{ 'file-selected': isFileSelected }">
      <FileUpload
        name="file"
        @select="onFileSelect($event)"
        @uploader="onManualUpload($event)"
        :multiple="false"
        :fileLimit="1"
        accept="application/pdf,image/*"
        :maxFileSize="2000000"
        :auto="false"
        :customUpload="true"
        chooseLabel="Elegir"
        uploadLabel="Subir"
        cancelLabel="Cancelar"
      >
      </FileUpload>

      <!-- Warning message when file is selected but not uploaded -->
      <div v-if="isFileSelected" class="upload-warning">
        <div class="warning-content">
          <i class="pi pi-exclamation-triangle warning-icon"></i>
          <span class="warning-text">¡Archivo seleccionado! Haz clic en "Subir" para completar la carga.</span>
        </div>
      </div>

      <small class="upload-hint">PDF, JPG, PNG. Tamaño máximo: 2 MB.</small>
    </div>

    <!-- Success State -->
    <div v-else class="upload-success-section">
      <div class="success-card">
        <div class="success-content">
          <div class="success-icon">
            <i class="pi pi-check-circle" style="color: #28a745; font-size: 2rem;"></i>
          </div>
          <div class="success-info">
            <h4 class="success-title">¡Listo!</h4>
            <p class="success-subtitle">Archivo subido exitosamente</p>
            <div class="file-info">
              <i class="pi pi-file"></i>
              <span class="file-name">{{ uploadedFile?.original_file_name || 'archivo.pdf' }}</span>
            </div>
          </div>
        </div>
        <div class="success-actions">
          <Button 
            @click="removeFile" 
            severity="secondary" 
            size="small" 
            outlined
            icon="pi pi-trash"
            label="Quitar"
          />
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, inject } from 'vue';
import { FileUpload, Button } from 'primevue';
import axios from 'axios';
import { useToast } from 'primevue/usetoast';

const emit = defineEmits(['upload-success', 'file-removed']);

const props = defineProps({
  folder: { type: String, default: 'invoices' },
});

const selectedFile = ref(null);
const isUploaded = ref(false);
const isUploading = ref(false);
const uploadedFile = ref(null);
const isFileSelected = ref(false);
const toast = useToast();

// Get access to the parent's shared ref
const fileUploadedSuccessfully = inject('fileUploadedSuccessfully');

const onFileSelect = (event) => {
  const file = event.files[0];
  if (file) {
    selectedFile.value = file;
    isFileSelected.value = true;
  }
};

const onManualUpload = async (event) => {
  if (!selectedFile.value) {
    toast.add({
      severity: 'warn',
      summary: 'Advertencia',
      detail: 'Por favor selecciona un archivo primero.',
      life: 3000,
    });
    return;
  }

  const formData = new FormData();
  formData.append('file', selectedFile.value);
  formData.append('folder', props.folder);

  isUploading.value = true;

  try {
    const { data } = await axios.post('/api/upload', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    });

    // Update state to show success
    isUploaded.value = true;
    uploadedFile.value = data;
    isFileSelected.value = false;

    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: '¡Archivo subido exitosamente!',
      life: 3000,
    });

    // Let parent component know the upload succeeded and pass file data
    emit('upload-success', data);

    // Tell parent the upload succeeded
    if (fileUploadedSuccessfully) {
      fileUploadedSuccessfully.value = true;
    }

  } catch (error) {
    const message =
      error.response?.data?.errors?.file?.[0] ||
      error.response?.data?.message ||
      'Error al subir el archivo.';
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: message,
      life: 3000,
    });
  } finally {
    isUploading.value = false;
  }
};

const removeFile = () => {
  isUploaded.value = false;
  uploadedFile.value = null;
  selectedFile.value = null;
  isFileSelected.value = false;
  
  // Tell parent the file was removed
  if (fileUploadedSuccessfully) {
    fileUploadedSuccessfully.value = false;
  }
  
  emit('file-removed');
  
  toast.add({
    severity: 'info',
    summary: 'Archivo eliminado',
    detail: 'Puedes subir un nuevo archivo.',
    life: 2000,
  });
};

</script>

<style lang="scss" scoped>
.file-upload-container {
  .form-label {
    font-weight: 600;
    color: #2c3e50;
    margin-bottom: 0.75rem;
    display: block;
  }

  .required-asterisk {
    color: #ef4444;
  }

  .upload-hint {
    color: #6c757d;
    font-size: 0.875rem;
    margin-top: 0.5rem;
    display: block;
  }

  .upload-loading-section {
    .loading-card {
      background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
      border: 2px solid #3291a1;
      border-radius: 12px;
      padding: 2rem;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      gap: 1rem;

      .loading-icon {
        font-size: 2.5rem;
        color: #3291a1;
      }

      .loading-text {
        color: #495057;
        font-weight: 600;
        font-size: 1rem;
      }
    }
  }

  // Warning state when file is selected but not uploaded
  .upload-section.file-selected {
    position: relative;
    
    :deep(.p-fileupload) {
      border-color: #ffc107;
      box-shadow: 0 0 0 2px rgba(255, 193, 7, 0.25);
    }
    
    :deep(.p-fileupload .p-fileupload-buttonbar) {
      background: linear-gradient(135deg, #ffc107 0%, #e0a800 100%);
      border-color: #ffc107;
      
      .p-button {
        background: transparent;
        border-color: rgba(255, 255, 255, 0.3);
        color: #212529;
        font-weight: 600;
        
        &:hover {
          background: rgba(255, 255, 255, 0.15);
          border-color: rgba(255, 255, 255, 0.5);
        }
      }
    }
  }

  .upload-warning {
    margin: 1rem 0;
    padding: 0.75rem 1rem;
    background: linear-gradient(135deg, #fff3cd 0%, #ffeaa7 100%);
    border: 1px solid #ffc107;
    border-radius: 8px;
    animation: warningPulse 2s ease-in-out infinite;

    .warning-content {
      display: flex;
      align-items: center;
      gap: 0.75rem;

      .warning-icon {
        color: #856404;
        font-size: 1.25rem;
        animation: warningBounce 1.5s ease-in-out infinite;
      }

      .warning-text {
        color: #856404;
        font-weight: 600;
        font-size: 0.9rem;
      }
    }
  }

  @keyframes warningPulse {
    0%, 100% { 
      box-shadow: 0 0 0 0 rgba(255, 193, 7, 0.4);
    }
    50% { 
      box-shadow: 0 0 0 8px rgba(255, 193, 7, 0);
    }
  }

  @keyframes warningBounce {
    0%, 100% { 
      transform: translateY(0);
    }
    50% { 
      transform: translateY(-3px);
    }
  }

  .upload-success-section {
    .success-card {
      background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
      border: 2px solid #28a745;
      border-radius: 12px;
      padding: 1.5rem;
      display: flex;
      justify-content: space-between;
      align-items: center;
      transition: all 0.3s ease;

      &:hover {
        transform: translateY(-2px);
        box-shadow: 0 8px 25px rgba(40, 167, 69, 0.15);
      }

      .success-content {
        display: flex;
        align-items: center;
        gap: 1rem;

        .success-icon {
          display: flex;
          align-items: center;
          justify-content: center;
        }

        .success-info {
          .success-title {
            color: #28a745;
            font-size: 1.25rem;
            font-weight: 700;
            margin: 0 0 0.25rem 0;
          }

          .success-subtitle {
            color: #6c757d;
            font-size: 0.875rem;
            margin: 0 0 0.5rem 0;
          }

          .file-info {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            color: #495057;
            font-size: 0.875rem;

            i {
              color: #6c757d;
            }

            .file-name {
              font-weight: 500;
              max-width: 200px;
              overflow: hidden;
              text-overflow: ellipsis;
              white-space: nowrap;
            }
          }
        }
      }

      .success-actions {
        display: flex;
        align-items: center;
      }
    }
  }
}

@media (max-width: 768px) {
  .file-upload-container {
    .upload-success-section {
      .success-card {
        flex-direction: column;
        gap: 1rem;
        text-align: center;

        .success-content {
          flex-direction: column;
          text-align: center;
        }
      }
    }
  }
}
</style>
