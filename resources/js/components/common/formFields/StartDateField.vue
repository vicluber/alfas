<template>
  <DateField
    name="startDate"
    label="Fecha de inicio"
    initialValue=""
    :className="className"
    :minDate="today"
  />
</template>

<script setup>
import DateField from '@/js/components/common/formFields/DateField.vue';

const today = new Date();

defineProps({
  className: String
});
</script>