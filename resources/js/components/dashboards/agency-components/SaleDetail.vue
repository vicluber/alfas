<template>

  <div> </div>

</template>


<script setup>

import { useRoute } from 'vue-router';
import { onMounted } from 'vue';

const route = useRoute();
const saleID = route.params.id;

onMounted(() => {
  // const resposne = api.getSale(saleID)
  console.log('El ID desde Composition API es:', idDeLaRuta);
});
</script>