<template>
  <div class="file-upload-container">
    <label class="form-label">
      Adjuntar Archivo <span class="required-asterisk">*</span>
    </label>
    <FileUpload 
      name="file" 
      @select="onFileSelect($event)"
      @uploader="onManualUpload($event)"
      :multiple="false" 
      accept="application/pdf,image/*" 
      :maxFileSize="2000000"
      :auto="false"
      :customUpload="true"
    >
    </FileUpload>
    <small class="upload-hint">PDF, JPG, PNG. Tamaño máximo: 2 MB.</small>
  </div>
</template>

<script setup>
import { ref, inject } from 'vue';
import { FileUpload } from 'primevue';
import axios from 'axios';
import { useToast } from 'primevue/usetoast';

const emit = defineEmits(['upload-success']);

const props = defineProps({
  folder: { type: String, default: 'invoices' },
});

const selectedFile = ref(null);
const toast = useToast();

// Get access to the parent's shared ref
const fileUploadedSuccessfully = inject('fileUploadedSuccessfully');

const onFileSelect = (event) => {
  const file = event.files[0];
  if (file) {
    selectedFile.value = file;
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
  }
};

</script>
