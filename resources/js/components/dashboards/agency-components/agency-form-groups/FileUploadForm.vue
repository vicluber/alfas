<template>
  <div class="row">
    <div class="col-8">
      <input type="file" ref="fileInput" @change="onFileSelected" accept="image/*" class="form-control" />
    </div>
    <div class="col-4">
      <button @click="uploadFile" class="btn btn-secondary w-100" type="button">Upload</button>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue';
import axios from 'axios';
import { useToast } from 'primevue/usetoast';

const fileInput = ref(null);
const selectedFile = ref(null);
const toast = useToast();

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
      summary: 'Warning',
      detail: 'Please select a file first.',
      life: 3000,
    });
    return;
  }

  const formData = new FormData();
  formData.append('file', selectedFile.value);

  try {
    const response = await axios.post('/api/upload', formData, {
      headers: {
        'Content-Type': 'multipart/form-data',
      },
    });

    toast.add({
      severity: 'success',
      summary: 'Success',
      detail: 'File uploaded successfully!',
      life: 3000,
    });
  } catch (error) {

    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'File upload failed.',
      life: 3000,
    });
  }
};
</script>