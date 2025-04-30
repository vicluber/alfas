<template>
  <div>
    <div class="row">
      <StartDateField className="col-6"/>
      <FinishDateField className="col-6"/>
    </div>
  </div>
</template>

<script setup>
  import StartDateField from '@/js/components/common//form-fields/StartDateField.vue';
  import FinishDateField from '@/js/components/common//form-fields/FinishDateField.vue';
</script>