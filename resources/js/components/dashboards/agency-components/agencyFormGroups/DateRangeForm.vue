<template>
  <div>
    <div class="row">
      <StartDateField className="col-6"/>
      <FinishDateField className="col-6"/>
    </div>
  </div>
</template>

<script setup>
  import StartDateField from '@/js/components/common/formFields/StartDateField.vue';
  import FinishDateField from '@/js/components/common/formFields/FinishDateField.vue';
</script>