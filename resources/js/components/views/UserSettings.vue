<template>
  <div class="user-settings-container space-y-4">



    <!-- Personal Information -->

    <form class="grid grid-cols-1 md:grid-cols-2 gap-4 mb-8" @submit.prevent="onSave">
      <FirstNameField name="first_name" label="First Name" :initialValue="firstName" />
      <EmailField name="email" label="Email" :initialValue="user.email" />
    </form>


    <!-- New password input -->
    <FormInputField name="newPassword" label="New Password" initialValue="" :className="className">
      <template #input="{ field }">
        <InputText v-bind="field" inputId="newPassword" type="password" class="w-100" />
      </template>
    </FormInputField>

    <!-- Confirm password input -->
    <FormInputField name="confirmPassword" label="Confirm Password" initialValue="" :className="className">
      <template #input="{ field }">
        <InputText v-bind="field" inputId="confirmPassword" type="password" class="w-100" />
      </template>
    </FormInputField>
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
