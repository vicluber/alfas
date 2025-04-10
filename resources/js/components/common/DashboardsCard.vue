<template>

  <Card style="width: 25rem; overflow: hidden">
    <template #title>{{ title }}</template>
    <template #subtitle>{{ subtitle }}</template>
    <template #content>
      <p class="m-0"> {{ description }}</p>
    </template>
    <template #footer>
      <div class="flex gap-4 mt-1">
        <Button :label="buttonLabel" @click="visible = true" />
      </div>
    </template>
  </Card>

  <Dialog v-model:visible="visible" modal :header="popUpTitle" :draggable="false" class="col-11 col-sm-11 col-md-10 col-lg-10 col-xl-8 ">
    <slot />
  </Dialog>


</template>

<script setup>
import { Button, Card, Dialog } from 'primevue';
import { ref } from 'vue';

const titleprops = defineProps({
  title: String,
  subtitle: String,
  description: String,
  dialogTitle: String,
  buttonLabel: {
    type: String,
    default: 'Abrir'
  },
  popUpTitle: {
    type: String,
    default: 'Popup'
  }
})

const visible = ref(false);


</script>