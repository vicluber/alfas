<template>
  <div class="row">
    <DateField
      name="startDate"
      label="Fecha de inicio"
      :initialValue="initialStartDate"
      :className="className ? `col-6 ${className}` : 'col-6'"
      :minDate="today"
      :disabled="disabled"
    />

    <DateField
      name="finishDate"
      label="Fecha final"
      :initialValue="initialFinishDate"
      :className="className ? `col-6 ${className}` : 'col-6'"
      :minDate="today"
      :disabled="disabled"
    />
  </div>
</template>

<script setup>
import DateField from '@/js/components/common/form-fields/DateField.vue';

const props = defineProps({
  initialStartDate: { type: [String, Date], default: '' },
  initialFinishDate: { type: [String, Date], default: '' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});

const today = new Date();
</script>