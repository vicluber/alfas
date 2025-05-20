<template>
  <div class="user-settings-container space-y-4">


    <!-- <div v-if="user && user.email" class="mb-4">
      <p><strong>Nombre de usuario:</strong> {{ user.username }}</p>
      <p><strong>Email:</strong> {{ user.email }}</p>
    </div> -->
    
    <!-- Personal Information -->
    <form class="grid grid-cols-1 md:grid-cols-2 gap-4 mb-8" @submit.prevent="onSave">
      <FirstNameField name="first_name" label="First Name" :initialValue="user.name" />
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
import { ref, onMounted } from 'vue'
import api from '../../services/api'
import EmailField from '../../../js/components/common/form-fields/EmailField.vue'
import FormInputField from '../../../js/components/common/form-fields/FormInputField.vue'
import FirstNameField from '../../../js/components/common/form-fields/FirstNameField.vue'
import LastNameField from '../../../js/components/common/form-fields/LastNameField.vue'
import InputText from 'primevue/inputtext'

const user = ref({ username: '', email: '' })

const getUser = async () => {
  try {
    const response = await api.getUser()
    console.log('RESPONSE:', response)
    user.value = response.data.data;
  } catch (error) {
    console.error('Failed to fetch user info:', error)
  }
}

onMounted(() => {
  getUser()
})

// Optional className if passed as a prop or fixed default
const className = 'w-full'
</script>
