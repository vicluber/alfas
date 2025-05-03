<template>
  <div class="row">
    <DateField
      name="startDate"
      label="Fecha de inicio"
      initialValue=""
      :className="className ? `col-6 ${className}` : 'col-6'"
      :minDate="today"
    />

    <DateField
      name="finishDate"
      label="Fecha final"
      initialValue=""
      :className="className ? `col-6 ${className}` : 'col-6'"
      :minDate="today"
    />
  </div>
</template>

<script setup>
  import DateField from '@/js/components/common//form-fields/DateField.vue';

  defineProps({
    className: String
  });

  const today = new Date();
</script>