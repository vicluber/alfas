<template>
  <div>
    <h5>Datos de Factura</h5>
    <div class="row align-items-end align-items-center">
      <FormField v-slot="$field" name="invoiceNumber" initialValue="" class="col-md-12 mb-3">
        <FloatLabel variant="in">
          <InputText v-bind="$field" inputId="in_label_factura" class="w-100" />
          <label for="in_label_factura">Numero de factura</label>
        </FloatLabel>
        <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ $field?.error?.message }}
        </Message>
      </FormField>
    </div>
  </div>
</template>

<script setup>

import { FormField } from '@primevue/forms';
import { Message, FloatLabel, InputText } from 'primevue';

</script>