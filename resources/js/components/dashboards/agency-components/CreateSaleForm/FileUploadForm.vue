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
import { button } from '@primeuix/themes/aura/inputnumber';


const fileInput = ref(null);
const selectedFile = ref(null);

const onFileSelected = () => {
  const files = fileInput.value.files;
  if (files && files.length > 0) {
    selectedFile.value = files[0];
    console.log('File selected:', selectedFile.value);
  }
};

const uploadFile = async () => {
  if (!selectedFile.value) {
    alert('Please select a file first.');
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

    console.log('Upload successful:', response.data);
    alert('File uploaded successfully!');
  } catch (error) {
    console.error('Upload failed:', error.response || error);
    alert('File upload failed.');
  }
};
</script>