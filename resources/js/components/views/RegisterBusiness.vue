<template>
    <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
      <div>
        <div class="text-center py-5">
          <img :src="logo" alt="Logo" class="logo"/>
        </div>

        <div>
          <BaseForm @submit="onFormSubmit" :initialValues="formInitialValues">'
            <div class="row">
              
              <EmailField className="col-12"/>
              <TextField label='Nombre del negocio' name='businessName' />
              <FileUploadField className="col-12"/>
              <Location className="col-12"/>
              <Button type="submit" label="Registrar Negocio" class="mt-4 col-12" />
            </div>
          </BaseForm>
        </div>
      </div>
    </div>
</template>

<script setup>
import { useToast } from 'primevue/usetoast';
import { useRouter, useRoute } from 'vue-router';
import api from '@/js/services/api';
import { ref, onMounted } from 'vue';
import { EmailField, FileUploadField, TextField} from '@/js/components/common/form-fields';
import BaseForm from '../common/BaseForm.vue';
import { Button } from 'primevue';
import { Location } from '@/js/components/common/form-fields';
import logo from '@/assets/logo.png';

const toast = useToast();
const router = useRouter();
const route = useRoute();

const invitation_token = ref('');
const isEmailFromInvitation = ref(false);
const formInitialValues = ref(null);

onMounted(() => {
  if (route.query.invitation_token && route.query.email) {
    invitation_token.value = route.query.invitation_token;
    formInitialValues.value = { email: route.query.email }
    console.log(formInitialValues.value.email)
    isEmailFromInvitation.value = true;
  }
});

const onFormSubmit = async (formValues) => {
  try {
    const requestValues = {
      name: formValues.businessName,
      fileId: formValues.businessLogo, // Assuming this is a file object or base64 string
      state_id: formValues.state ? formValues.state.id : null,
      city_id: formValues.city ? formValues.city.id : null,
      address: formValues.address,
      postal_code: formValues.postal_code,
    }

    const response = await api.registerBusiness(requestValues); // Assuming an API call to register business

    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Negocio registrado exitosamente.',
      life: 3000,
    });
    setTimeout(() => router.push({ path: '/dashboard' }), 1500); // Redirect to dashboard or appropriate page
  }
  catch(err) {
    console.log(err)
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al registrar negocio: ' + err,
      life: 3000,
    });
  }
}
</script>
