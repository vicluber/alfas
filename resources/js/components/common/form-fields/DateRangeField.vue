<template>
  <div class="row">
    <DateField
      name="startDate"
      label="Fecha de inicio"
      initialValue=""
      :className="['col-6',className]"
      :minDate="today"
    />

    <DateField
      name="finishDate"
      label="Fecha final"
      initialValue=""
      :className="['col-6',className]"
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