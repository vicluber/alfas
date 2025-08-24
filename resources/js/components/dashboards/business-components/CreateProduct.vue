<template>
  <div class="component-main">
    <div class="create-product-page">
      <div class="page-container">
        
        <div class="page-header">
          <div class="header-icon">
            <i class="pi pi-plus"></i>
          </div>
          <h2 class="page-title">Crear Nuevo Producto</h2>
          <p class="page-subtitle">Completa la información para agregar tu producto</p>
        </div>
        
        <div class="form-container">
          <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="product-form">
            
            <div class="form-content">
              
              <div class="form-group">
                <NameProductField/> 
              </div>

              <div class="form-group">
                <DescriptionField />
              </div>

              <div class="form-group form-row">
                <div class="form-col">
                  <PriceField />
                </div>
                <div class="form-col">
                  <DiscountPriceField />
                </div>
              </div>

              <div class="form-group" v-if="uploadedFileData">
                <div class="image-preview">
                  <h6>Vista previa</h6>
                  <img :src="`/storage/${uploadedFileData.stored_file_name}`" class="preview-img" alt="Imagen del producto">
                  <p class="file-info">{{ uploadedFileData.original_file_name }} - Imagen subida correctamente</p>
                </div>
              </div>

              <div class="form-group">
                <label class="form-label">
                  Imagen del Producto <span class="required-asterisk">*</span>
                </label>
                <FileUpload 
                  name="file" 
                  @select="onFileSelect($event)"
                  @uploader="onManualUpload($event)"
                  :multiple="false" 
                  accept="image/*" 
                  :maxFileSize="2000000"
                  :auto="false"
                  :customUpload="true"
                  class="custom-file-upload"
                >
                </FileUpload>
              </div>
              
            </div>
            
            <div class="form-actions">
              <router-link to="/business" custom v-slot="{ navigate }">
                <Button 
                  type="button" 
                  label="Cancelar" 
                  severity="secondary"
                  @click="navigate" 
                  class="cancel-btn"
                />
              </router-link>
              <Button type="submit" label="Crear Producto" class="submit-btn" />
            </div>
            
          </Form>
        </div>
        
      </div>
    </div>
  </div>
</template>

<script setup>
import api from '@/js/services/api';
import axios from 'axios';
import { Form } from '@primevue/forms';
import { Button, FileUpload } from 'primevue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { ref, reactive } from 'vue';
import { resolver } from '@/js/validations/formValidations.js';
import { useToast } from 'primevue/usetoast';
import { useUserStore } from '@/js/stores/user.js'
import { usePeopleStore } from '@/js/stores/people.js'
import { useProductStore } from '@/js/stores/product.js'
import { useRouter, useRoute } from 'vue-router';

import {
  NameProductField, DescriptionField, PriceField, DiscountPriceField
} from '@/js/components/common/form-fields';

const productStore = useProductStore()
const userStore = useUserStore()
const peopleStore = usePeopleStore()
const toast = useToast()
const formValues = reactive({});
const uploadedFileData = ref(null);
const selectedFile = ref(null);
const router = useRouter();

const onFileSelect = (event) => {
  // Just store the selected file, don't upload yet
  const file = event.files[0];
  if (file) {
    selectedFile.value = file;
    // Clear any previous upload data
    uploadedFileData.value = null;
  }
};

const onManualUpload = async (event) => {
  console.log('Upload button clicked:', event);
  // Use the exact same logic as FileUploadField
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
  formData.append('folder', 'products');

  try {
    const { data } = await axios.post('/api/upload', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    });

    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: '¡Archivo subido exitosamente!',
      life: 3000,
    });

    // Set the uploaded file data (same as FileUploadField)
    uploadedFileData.value = data;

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
  }
};

const onFormSubmit = async (form) => {
  if (!form.valid) {
    return;
  }

  // Check if file is required and uploaded
  if (!uploadedFileData.value) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'La imagen del producto es obligatoria. Por favor sube una imagen.',
      life: 4000,
    });
    return;
  }

  const keyMap = {
    nameProduct: 'name',
    priceDiscount: 'discount',
  };

  for (const [key, state] of Object.entries(form.states)) {
    const newKey = keyMap[key] || key;
    formValues[newKey] = state.value;
  }
  formValues['business_id'] = peopleStore.businessId
  formValues['file'] = uploadedFileData.value

  try {
    await api.createProduct(formValues);
    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: '¡Producto creado exitosamente!',
      life: 3000,
    });
    router.push('/business');

  } catch (err) {
    // Handle duplicate email error
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al crear el producto. Por favor, intenta de nuevo.',
      life: 3000,
    });
  }
};
</script>

<style lang="scss" scoped>
.create-product-page {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  min-height: 100vh;
  padding: 2rem 0;
}

.page-container {
  max-width: 800px;
  margin: 0 auto;
  padding: 0 1rem;
}

.page-header {
  text-align: center;
  margin-bottom: 2rem;
  color: white;
}

.header-icon {
  width: 80px;
  height: 80px;
  margin: 0 auto 1.5rem;
  background: rgba(255, 255, 255, 0.15);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  
  i {
    font-size: 2rem;
    color: white;
  }
}

.page-title {
  font-size: 2.5rem;
  font-weight: 700;
  color: white;
  margin-bottom: 0.5rem;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
}

.page-subtitle {
  color: rgba(255, 255, 255, 0.9);
  font-size: 1.1rem;
  margin: 0;
}

.form-container {
  background: white;
  border-radius: 16px;
  box-shadow: 0 4px 20px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
}

.form-content {
  padding: 2rem;
}

.form-group {
  margin-bottom: 1.5rem;
}

.form-row {
  display: flex;
  gap: 1rem;
  
  @media (max-width: 768px) {
    flex-direction: column;
    gap: 1.5rem;
  }
}

.form-col {
  flex: 1;
}

.form-label {
  display: block;
  font-weight: 600;
  color: #374151;
  margin-bottom: 0.5rem;
  font-size: 0.9rem;
}

.required-asterisk {
  color: #ef4444;
  font-weight: bold;
  margin-left: 2px;
}

.custom-file-upload {
  width: 100%;
  
  :deep(.p-fileupload) {
    border-radius: 8px;
    border: 2px dashed #d1d5db;
    background: #f9fafb;
    
    .p-fileupload-content {
      border: none;
      padding: 2rem;
      text-align: center;
      transition: all 0.3s ease;
      
      &:hover {
        border-color: #3291a1;
        background: #f0f9ff;
      }
    }
    
    .p-fileupload-empty {
      color: #6b7280;
      font-size: 1rem;
      padding: 2rem;
    }
    
    .p-button {
      background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
      border: none;
      padding: 0.75rem 1.5rem;
      border-radius: 8px;
      font-weight: 600;
      color: white;
      margin: 0.5rem;
      
      &:hover {
        background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
        transform: translateY(-1px);
      }
    }
    
    .p-fileupload-buttonbar {
      background: transparent;
      border: none;
      padding: 1rem;
    }
  }
}


.file-info {
  font-size: 0.85rem;
  color: #6b7280;
  margin: 0.5rem 0 0 0;
  font-style: italic;
}

.image-preview {
  text-align: center;
  padding: 1rem;
  background: #f8f9fa;
  border-radius: 8px;
  border: 2px dashed #dee2e6;
  
  h6 {
    margin-bottom: 1rem;
    color: #495057;
  }
}

.preview-img {
  max-width: 200px;
  max-height: 200px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  margin-bottom: 1rem;
}

.view-link {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  color: #3291a1;
  text-decoration: none;
  font-size: 0.9rem;
  
  &:hover {
    color: #267078;
  }
}

.form-actions {
  padding: 1.5rem 2rem;
  background: #f8f9fa;
  border-top: 1px solid #e9ecef;
  display: flex;
  justify-content: flex-end;
  gap: 1rem;
  
  @media (max-width: 480px) {
    flex-direction: column;
  }
}

.submit-btn {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border: none;
  padding: 0.75rem 2rem;
  border-radius: 8px;
  font-weight: 600;
  transition: all 0.3s ease;
  
  &:hover {
    background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
  }
}

.cancel-btn {
  background: white;
  color: #6c757d;
  border: 1px solid #dee2e6;
  padding: 0.75rem 2rem;
  border-radius: 8px;
  font-weight: 600;
  transition: all 0.3s ease;
  
  &:hover {
    background: #f8f9fa;
    border-color: #adb5bd;
    color: #495057;
  }
}
</style>
