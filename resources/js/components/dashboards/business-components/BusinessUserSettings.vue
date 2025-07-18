<template>
  <div class="p-3 component-main">
    <BaseForm @submit="onSave">
      <div class="row">
        <h5 class="col-12">Logo del negocio</h5>
      </div>
      <div class="row">
        <FileUploadField @upload-success="onFileUpload" folder="busineses-logos" />
      </div>
      <div class="row">
        <Button type="submit" label="Guardar" class="mt-4 col-12" :disabled="!fileUploadedSuccessfully" />
      </div>
    </BaseForm>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import { ref, provide } from 'vue';
import { useToast } from 'primevue/usetoast';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { FileUploadField } from '@/js/components/common/form-fields';
import api from '@/js/services/api';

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
