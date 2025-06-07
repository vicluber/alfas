<template>
  <div class="p-3 component-main">
    <BaseForm @submit="onSubmit">
      <div class="row">
        <EmailField className="col-12" />
      </div>
      <DateRangeField />
      <div class="row">
        <Button type="submit" severity="secondary" label="Enviar" class="mt-4 col-12" />
      </div>
    </BaseForm>
  </div>
</template>

<script setup>
import BaseForm from '@/js/components/common/BaseForm.vue'
import { EmailField, DateRangeField } from '@/js/components/common/form-fields'
import { Button } from 'primevue'

const onSubmit = (values) => {
  console.log('Invitacion enviada:', values)
}
</script>
