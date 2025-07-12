<template>
<div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
    <div>
    <form @submit.prevent="onSave">
      <FirstNameField name="first_name" label="Nombre" :initialValue="firstName" />
      <EmailField name="email" label="Correo electrónico" :initialValue="user.email" />
    </form>


    <!-- New password input -->
    <FormInputField name="newPassword" label="Nueva Contraseña" initialValue="" :className="className">
      <template #input="{ field }">
        <InputText v-bind="field" inputId="newPassword" type="password" class="w-100" />
      </template>
    </FormInputField>

    <!-- Confirm password input -->
    <FormInputField name="confirmPassword" label="Confirmar Contraseña" initialValue="" :className="className">
      <template #input="{ field }">
        <InputText v-bind="field" inputId="confirmPassword" type="password" class="w-100" />
      </template>
    </FormInputField>
  </div>
</div>
</template>
<script setup>
import EmailField from '../../../js/components/common/form-fields/EmailField.vue'
import FormInputField from '../../../js/components/common/form-fields/FormInputField.vue'
import FirstNameField from '../../../js/components/common/form-fields/FirstNameField.vue'
import InputText from 'primevue/inputtext'
import { useUserStore } from '../../stores/user'
import { storeToRefs } from 'pinia'

const userStore = useUserStore();
const { firstName, email, user } = storeToRefs(userStore);


// Optional className if passed as a prop or fixed default
const className = 'w-full'
</script>
