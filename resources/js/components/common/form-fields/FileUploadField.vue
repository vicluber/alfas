<template>
  <div class="row">
    <div class="col-12 col-lg-8">
      <input
        type="file"
        ref="fileInput"
        @change="onFileSelected"
        accept="application/pdf,image/jpeg,image/png"
        class="form-control"
      />
      <small class="text-muted">PDF, JPG, PNG. Tamaño máximo: 2&nbsp;MB.</small>
    </div>
    <div class="col-12 col-lg-4">
      <button @click="uploadFile" class="btn btn-primary w-100" type="button">Subir</button>
    </div>
  </div>
</template>

<script setup>
import { ref, inject } from 'vue';
import axios from 'axios';
import { useToast } from 'primevue/usetoast';

const emit = defineEmits(['upload-success']);

const props = defineProps({
  folder: { type: String, default: 'invoices' },
});

const fileInput = ref(null);
const selectedFile = ref(null);
const toast = useToast();

// 👇 Get access to the parent's shared ref
const fileUploadedSuccessfully = inject('fileUploadedSuccessfully');

const onFileSelected = () => {
  const files = fileInput.value.files;
  if (files && files.length > 0) {
    selectedFile.value = files[0];
  }
};

const uploadFile = async () => {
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

    // ✅ Tell parent the upload succeeded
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
