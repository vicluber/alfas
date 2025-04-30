<template>
  <DateField
    name="finishDate"
    label="Fecha final"
    initialValue=""
    :className="className"
    :minDate="today"
  />
</template>

<script setup>
import DateField from '@/js/components/common//form-fields/DateField.vue';

const today = new Date();

defineProps({
  className: String
});
</script>